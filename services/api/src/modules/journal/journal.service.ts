import { Inject, Injectable } from '@nestjs/common';
import type { Logger } from 'pino';
import { FieldEncryptionService, aadFor } from '../../common/crypto/field-encryption.service';
import { ApiError } from '../../common/errors';
import { KEY_PROVIDER, type KeyProvider } from '../../common/crypto/key-provider';
import { PrismaService } from '../../common/prisma.service';
import type { AuthenticatedUser } from '../auth/auth.types';
import { JournalPrivacy } from '../../common/enums';
import { LOGGER } from '../../common/logger.module';
import { AiService } from '../ai/ai.service';
import { CrisisService } from '../crisis/crisis.service';
import { detectTier3 } from '../crisis/detector';
import { journalPrivacyViolation, monitoringStateFrom } from '../consent/rules';

interface JournalEntryView {
  id: string;
  kind: string;
  clientId: string;
  clientCreatedAt: Date;
  serverReceivedAt: Date;
  analysisStatus: string;
  historical: boolean;
  duplicate: boolean;
}

@Injectable()
export class JournalService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly fieldEncryption: FieldEncryptionService,
    @Inject(KEY_PROVIDER) private readonly keyProvider: KeyProvider,
    private readonly ai: AiService,
    private readonly crisis: CrisisService,
    @Inject(LOGGER) private readonly logger: Logger,
  ) {}

  async createEntry(
    user: AuthenticatedUser,
    kind: 'recovery' | 'personal',
    input: { clientId: string; text: string; clientCreatedAt: string; analysisAllowed?: boolean },
  ) {
    const existing = await this.prisma.journalEntry.findUnique({
      where: { userId_clientId: { userId: user.id, clientId: input.clientId } },
    });
    if (existing) return { ...toView(existing), duplicate: true };
    const key = this.keyProvider.current();
    const ciphertext = this.fieldEncryption.encrypt(
      input.text,
      aadFor('journal_entries', 'ciphertext', input.clientId),
    );
    const created = await this.prisma.journalEntry.create({
      data: {
        userId: user.id,
        kind,
        clientId: input.clientId,
        ciphertext,
        keyId: key.keyId,
        clientCreatedAt: new Date(input.clientCreatedAt),
        analysisStatus: 'pending',
      },
    });

    let latest = created;
    const clientCreatedAt = new Date(input.clientCreatedAt);

    // Deterministic Tier 3 runs synchronously before any AI call (ADR-4).
    const explicitTier3 = detectTier3(input.text).tier === 'tier3';
    if (explicitTier3) {
      try {
        await this.crisis.check(user, input.text, clientCreatedAt, {
          entryId: created.id,
        });
      } catch (error) {
        this.logger.warn(
          { event: 'journal_crisis_signal_failed', entryId: created.id, err: (error as Error).name },
          'journal crisis signal failed',
        );
      }
    }

    const consent = await this.prisma.consentRecord.findFirst({
      where: { userId: user.id, item: 'journal_ai_analysis' },
      orderBy: [{ recordedAt: 'desc' }, { id: 'desc' }],
      select: { granted: true },
    });
    const allowed = (consent?.granted ?? false) && input.analysisAllowed !== false;
    if (!allowed) {
      return { ...toView(latest), duplicate: false };
    }

    try {
      const scan = await this.ai.scanJournal(input.text, kind);
      await this.prisma.aiScan.create({
        data: {
          entryId: created.id,
          provider: scan.provider,
          sentimentSignal: scan.sentiment,
          crisisDetected: scan.crisisDetected,
          durationMs: Math.max(0, Math.round(scan.durationMs)),
          status: scan.ok ? 'succeeded' : 'failed',
        },
      });
      latest = await this.prisma.journalEntry.update({
        where: { id: created.id },
        data: { analysisStatus: scan.ok ? 'succeeded' : 'queued' },
      });
      if (scan.crisisDetected && !explicitTier3) {
        await this.crisis.check(user, input.text, clientCreatedAt, {
          entryId: created.id,
          aiSignal: 'tier2',
        });
      }
    } catch (error) {
      // B02: the journal entry is already saved; queue the scan for retry.
      this.logger.warn(
        { event: 'journal_scan_failed', entryId: created.id, err: (error as Error).name },
        'journal scan failed; queued for retry',
      );
      try {
        latest = await this.prisma.journalEntry.update({
          where: { id: created.id },
          data: { analysisStatus: 'queued' },
        });
      } catch {
        // Keep the saved entry response even if the status update fails.
      }
    }

    return { ...toView(latest), duplicate: false };
  }

  /**
   * Retries entries whose AI scan could not complete. The entry text is
   * decrypted only inside this method and is never logged or persisted in
   * metadata. Runs as a maintenance job, one bounded batch at a time.
   */
  async retryQueuedScans(limit = 20): Promise<number> {
    const cutoff = new Date(Date.now() - 5 * 60 * 1000);
    const entries = await this.prisma.journalEntry.findMany({
      where: { analysisStatus: 'queued', updatedAt: { lt: cutoff } },
      orderBy: { updatedAt: 'asc' },
      take: limit,
    });
    let processed = 0;
    for (const entry of entries) {
      const consent = await this.prisma.consentRecord.findFirst({
        where: { userId: entry.userId, item: 'journal_ai_analysis' },
        orderBy: [{ recordedAt: 'desc' }, { id: 'desc' }],
        select: { granted: true },
      });
      if (!consent?.granted) {
        await this.prisma.journalEntry.update({
          where: { id: entry.id },
          data: { analysisStatus: 'failed' },
        });
        continue;
      }
      try {
        const text = this.fieldEncryption.decrypt(
          entry.ciphertext,
          aadFor('journal_entries', 'ciphertext', entry.clientId),
        );
        const scan = await this.ai.scanJournal(text, entry.kind);
        if (!scan.ok) {
          await this.prisma.journalEntry.update({
            where: { id: entry.id },
            data: { analysisStatus: 'queued' },
          });
          continue;
        }
        await this.prisma.aiScan.create({
          data: {
            entryId: entry.id,
            provider: scan.provider,
            sentimentSignal: scan.sentiment,
            crisisDetected: scan.crisisDetected,
            durationMs: Math.max(0, Math.round(scan.durationMs)),
            status: 'succeeded',
          },
        });
        await this.prisma.journalEntry.update({
          where: { id: entry.id },
          data: { analysisStatus: 'succeeded' },
        });
        processed += 1;
        if (scan.crisisDetected) {
          await this.crisis
            .check(
              { id: entry.userId } as AuthenticatedUser,
              text,
              entry.clientCreatedAt,
              { entryId: entry.id, aiSignal: 'tier2' },
            )
            .catch(() => undefined);
        }
      } catch (error) {
        this.logger.warn(
          { event: 'journal_scan_retry_failed', entryId: entry.id, err: (error as Error).name },
          'journal scan retry failed',
        );
        await this.prisma.journalEntry
          .update({ where: { id: entry.id }, data: { analysisStatus: 'queued' } })
          .catch(() => undefined);
      }
    }
    return processed;
  }

  async listEntries(user: AuthenticatedUser, kind: 'recovery' | 'personal') {
    const rows = await this.prisma.journalEntry.findMany({
      where: { userId: user.id, kind },
      orderBy: { clientCreatedAt: 'desc' },
      select: {
        id: true,
        kind: true,
        clientId: true,
        clientCreatedAt: true,
        serverReceivedAt: true,
        analysisStatus: true,
        historical: true,
      },
    });
    return rows;
  }

  async setPrivacy(user: AuthenticatedUser, privacy: JournalPrivacy): Promise<null> {
    const consent = await this.prisma.consentRecord.findFirst({
      where: { userId: user.id, item: 'crisis_detection' },
      orderBy: [{ recordedAt: 'desc' }, { id: 'desc' }],
      select: { granted: true },
    });
    const violation = journalPrivacyViolation({
      privacy,
      monitoring: monitoringStateFrom(consent?.granted ?? false),
    });
    if (violation) throw new ApiError(violation.code, violation.message);
    await this.prisma.user.update({ where: { id: user.id }, data: { journalPrivacy: privacy } });
    return null;
  }
}

function toView(row: {
  id: string;
  kind: string;
  clientId: string;
  clientCreatedAt: Date;
  serverReceivedAt: Date;
  analysisStatus: string;
  historical: boolean;
}): JournalEntryView {
  return {
    id: row.id,
    kind: row.kind,
    clientId: row.clientId,
    clientCreatedAt: row.clientCreatedAt,
    serverReceivedAt: row.serverReceivedAt,
    analysisStatus: row.analysisStatus,
    historical: row.historical,
    duplicate: false,
  };
}
