import { createHash, randomUUID } from 'node:crypto';
import { Inject, Injectable } from '@nestjs/common';
import { CONFIG } from '../../config/config';
import type { AppConfig } from '../../config/config';
import { ApiError } from '../../common/errors';
import { PrismaService } from '../../common/prisma.service';

interface RagSourceInput {
  title: string;
  publisher: string;
  url: string;
  domain: string;
  region?: string;
  publicationDate?: string;
  reviewedAt: string;
  license?: string;
}

@Injectable()
export class RagIngestionService {
  constructor(
    private readonly prisma: PrismaService,
    @Inject(CONFIG) private readonly config: AppConfig,
  ) {}

  async addApprovedSource(input: RagSourceInput, indexVersion: string, text: string) {
    if (!/^https:\/\//.test(input.url)) throw new ApiError('VALIDATION_FAILED', 'Source URL must use HTTPS');
    if (!Number.isFinite(Date.parse(input.reviewedAt))) {
      throw new ApiError('VALIDATION_FAILED', 'reviewedAt must be a valid ISO-8601 timestamp');
    }
    if (input.publicationDate && !Number.isFinite(Date.parse(input.publicationDate))) {
      throw new ApiError('VALIDATION_FAILED', 'publicationDate must be a valid ISO-8601 timestamp');
    }
    if (!this.config.aiEmbeddingUrl || !this.config.aiEmbeddingApiKey || !this.config.aiEmbeddingModel) {
      throw new ApiError('DEPENDENCY_UNAVAILABLE', 'Embedding provider is not configured');
    }

    const chunks = this.chunk(text);
    if (chunks.length === 0) throw new ApiError('VALIDATION_FAILED', 'Source text is required');

    const hash = createHash('sha256').update(text).digest('hex');
    const source = await this.prisma.ragSource.upsert({
      where: { url: input.url },
      create: {
        title: input.title,
        publisher: input.publisher,
        url: input.url,
        domain: input.domain,
        region: input.region ?? 'global',
        publicationDate: input.publicationDate ? new Date(input.publicationDate) : null,
        reviewedAt: new Date(input.reviewedAt),
        status: 'approved',
        license: input.license ?? null,
      },
      update: {
        title: input.title,
        publisher: input.publisher,
        domain: input.domain,
        region: input.region ?? 'global',
        publicationDate: input.publicationDate ? new Date(input.publicationDate) : null,
        reviewedAt: new Date(input.reviewedAt),
        status: 'approved',
        license: input.license ?? null,
      },
    });

    const existing = await this.prisma.ragDocument.findUnique({ where: { contentHash: hash } });
    if (existing) return { sourceId: source.id, documentId: existing.id, chunks: 0 };

    const documentId = randomUUID();
    await this.prisma.ragDocument.create({
      data: {
        id: documentId,
        sourceId: source.id,
        title: input.title,
        contentHash: hash,
        indexVersion,
        approvedAt: new Date(),
      },
    });

    for (let index = 0; index < chunks.length; index += 1) {
      const chunkId = randomUUID();
      const embedding = await this.embed(chunks[index]);
      if (!embedding) throw new ApiError('DEPENDENCY_UNAVAILABLE', 'Could not generate source embedding');
      await this.prisma.$executeRawUnsafe(`
        INSERT INTO rag_chunks (id, document_id, chunk_index, text, embedding_id, embedding, created_at)
        VALUES ($1::uuid, $2::uuid, $3, $4, $5, $6::vector, CURRENT_TIMESTAMP)
      `, chunkId, documentId, index, chunks[index], `${indexVersion}:${chunkId}`, `[${embedding.join(',')}]`);
    }

    return { sourceId: source.id, documentId, chunks: chunks.length };
  }

  async revokeSource(sourceId: string) {
    await this.prisma.ragSource.update({
      where: { id: sourceId },
      data: { status: 'revoked' },
    });
    await this.prisma.ragDocument.updateMany({
      where: { sourceId },
      data: { revokedAt: new Date() },
    });
    return null;
  }

  private chunk(text: string): string[] {
    const words = text.trim().split(/\s+/);
    const chunks: string[] = [];
    for (let index = 0; index < words.length; index += 500) {
      chunks.push(words.slice(index, index + 600).join(' '));
    }
    return chunks;
  }

  private async embed(text: string): Promise<number[] | null> {
    try {
      const response = await fetch(this.config.aiEmbeddingUrl!, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          Authorization: `Bearer ${this.config.aiEmbeddingApiKey}`,
        },
        body: JSON.stringify({ model: this.config.aiEmbeddingModel, input: text }),
        signal: AbortSignal.timeout(1900),
      });
      if (!response.ok) return null;
      const payload = await response.json() as { data?: Array<{ embedding?: number[] }> };
      const embedding = payload.data?.[0]?.embedding;
      return Array.isArray(embedding) && embedding.length === 1536 ? embedding : null;
    } catch {
      return null;
    }
  }
}
