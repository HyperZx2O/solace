import { Injectable } from '@nestjs/common';
import { PrismaService } from '../../common/prisma.service';
import { RetentionService } from '../privacy/retention.service';
import { RestrictionService } from '../restriction/restriction.service';
import { JournalService } from '../journal/journal.service';

/**
 * Repeated maintenance jobs. Every method is safe to run twice.
 * Inactivity notifications stay outside this module until real push
 * credentials exist; sending a fake notification would be a safety bug.
 */
@Injectable()
export class JobsService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly restrictions: RestrictionService,
    private readonly retention: RetentionService,
    private readonly journal: JournalService,
  ) {}

  async restrictionTick(): Promise<number> {
    const states = await this.prisma.restrictionState.findMany({
      where: { timerStartedAt: { not: null } },
    });
    let changed = 0;
    for (const state of states) {
      const status = await this.restrictions.status(state.userId);
      if (status.level !== state.level) {
        await this.prisma.restrictionState.update({
          where: { userId: state.userId },
          data: {
            level: status.level as 'none' | 'level1' | 'level2' | 'level3',
          },
        });
        changed += 1;
      }
    }
    return changed;
  }

  async inactivityCheck(): Promise<number> {
    const cutoff = new Date(Date.now() - 3 * 24 * 60 * 60 * 1000);
    return this.prisma.user.count({
      where: {
        role: 'patient',
        status: 'active',
        checkIns: { none: { createdAt: { gte: cutoff } } },
      },
    });
  }

  async licenceCheck(): Promise<number> {
    const result = await this.prisma.therapistProfile.updateMany({
      where: {
        verificationStatus: { in: ['verified', 'expired_grace'] },
        OR: [{ expiresAt: { lt: new Date() } }, { graceEndsAt: { lt: new Date() } }],
      },
      data: { verificationStatus: 'suspended', suspendedAt: new Date() },
    });
    return result.count;
  }

  async aiQueueRetry(): Promise<number> {
    return this.journal.retryQueuedScans();
  }

  async retentionPurge() {
    return this.retention.purge();
  }
}
