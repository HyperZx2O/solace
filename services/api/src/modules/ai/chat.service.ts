import { randomUUID } from 'node:crypto';
import { Inject, Injectable } from '@nestjs/common';
import { ApiError } from '../../common/errors';
import { FieldEncryptionService, aadFor } from '../../common/crypto/field-encryption.service';
import { KEY_PROVIDER, type KeyProvider } from '../../common/crypto/key-provider';
import { PrismaService } from '../../common/prisma.service';
import type { AuthenticatedUser } from '../auth/auth.types';
import { AiService } from './ai.service';
import { RagService } from './rag.service';

const HIGH_RISK = /(suicide|kill myself|end my life|want to die|better off dead|prescribe|change my medication|diagnose|diagnosis)/i;

@Injectable()
export class ChatService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly encryption: FieldEncryptionService,
    @Inject(KEY_PROVIDER) private readonly keys: KeyProvider,
    private readonly ai: AiService,
    private readonly rag: RagService,
  ) {}

  private async conversation(user: AuthenticatedUser, id?: string) {
    if (id) {
      const found = await this.prisma.chatConversation.findFirst({
        where: { id, patientId: user.id, deletedAt: null },
      });
      if (!found) throw new ApiError('NOT_FOUND', 'Conversation not found');
      return found;
    }
    return this.prisma.chatConversation.create({
      data: { patientId: user.id, updatedAt: new Date() },
    });
  }

  async list(user: AuthenticatedUser) {
    const rows = await this.prisma.chatConversation.findMany({
      where: { patientId: user.id, deletedAt: null },
      orderBy: { updatedAt: 'desc' },
      select: { id: true, title: true, createdAt: true, updatedAt: true },
    });
    return rows;
  }

  async getConversation(user: AuthenticatedUser, id: string) {
    const conversation = await this.conversation(user, id);
    const messages = await this.prisma.chatMessage.findMany({
      where: { conversationId: conversation.id },
      orderBy: { createdAt: 'asc' },
    });
    return {
      id: conversation.id,
      title: conversation.title,
      messages: messages.map((message) => {
        const text = this.encryption.decrypt(
          message.ciphertext,
          aadFor('chat_messages', 'ciphertext', message.id),
        );
        return { id: message.id, role: message.role, text, createdAt: message.createdAt, sourceIds: message.sourceIds, ragIndexVersion: message.ragIndexVersion };
      }),
    };
  }

  async send(user: AuthenticatedUser, dto: { conversationId?: string; text: string }) {
    const conversation = await this.conversation(user, dto.conversationId);
    const key = this.keys.current();

    const patientText = dto.text.trim();
    if (!patientText) throw new ApiError('VALIDATION_FAILED', 'Message is required');

    const chunks = await this.rag.retrieve(patientText);
    const seen = new Set<string>();
    const sources = chunks
      .filter((chunk) => {
        if (seen.has(chunk.sourceId)) return false;
        seen.add(chunk.sourceId);
        return true;
      })
      .map((chunk) => ({
        id: chunk.sourceId,
        title: `${chunk.publisher}: ${chunk.title}`,
        domain: chunk.domain,
        url: chunk.url,
        text: chunks.filter((item) => item.sourceId === chunk.sourceId).map((item) => item.text).join('\n'),
      }));
    const result = HIGH_RISK.test(patientText)
      ? { body: 'I cannot diagnose or recommend treatment. This may need urgent support; contact a qualified clinician or emergency service.', sourceIds: [] as string[], provider: 'policy' }
      : chunks.length === 0
        ? { body: 'I could not find sufficient approved medical guidance for this question. Please ask a qualified clinician. I cannot diagnose or recommend treatment.', sourceIds: [] as string[], provider: 'retrieval_failed' }
        : await this.ai.chat(patientText, sources);

    const patientId = await this.storeMessage(conversation.id, 'patient', patientText, key.keyId);
    const ragIndexVersion = chunks.length > 0
      ? [...new Set(chunks.map((chunk) => chunk.indexVersion))].join(',')
      : null;
    const assistantId = await this.storeMessage(conversation.id, 'assistant', result.body, key.keyId, result.provider, result.sourceIds, ragIndexVersion);

    await this.prisma.chatConversation.update({
      where: { id: conversation.id },
      data: { updatedAt: new Date() },
    });

    return {
      conversationId: conversation.id,
      patientMessageId: patientId,
      assistantMessage: {
        id: assistantId,
        role: 'assistant',
        text: result.body,
        sourceIds: result.sourceIds,
        provider: result.provider,
        ragIndexVersion,
      },
      disclaimer: 'AI information is supportive only. It does not diagnose or provide treatment decisions.',
    };
  }

  private async storeMessage(
    conversationId: string,
    role: 'patient' | 'assistant',
    text: string,
    keyId: string,
    provider?: string,
    sourceIds: string[] = [],
    ragIndexVersion?: string | null,
  ) {
    const id = randomUUID();
    await this.prisma.chatMessage.create({
      data: {
        id,
        conversationId,
        role,
        ciphertext: this.encryption.encrypt(text, aadFor('chat_messages', 'ciphertext', id)),
        keyId,
        provider: provider ?? null,
        sourceIds,
        ragIndexVersion,
      },
    });
    return id;
  }

  async deleteConversation(user: AuthenticatedUser, id: string) {
    await this.prisma.chatConversation.updateMany({
      where: { id, patientId: user.id, deletedAt: null },
      data: { deletedAt: new Date() },
    });
    return null;
  }

  async setSharing(user: AuthenticatedUser, mode: 'disabled' | 'summary_only' | 'approved_excerpts') {
    await this.prisma.chatShareRecord.updateMany({
      where: { patientId: user.id, revokedAt: null },
      data: { revokedAt: new Date() },
    });
    await this.prisma.chatShareRecord.create({ data: { patientId: user.id, mode } });
    return { mode };
  }
}
