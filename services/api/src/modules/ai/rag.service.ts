import { Inject, Injectable } from '@nestjs/common';
import { CONFIG } from '../../config/config';
import type { AppConfig } from '../../config/config';
import { PrismaService } from '../../common/prisma.service';

export interface RagSourceChunk {
  id: string;
  sourceId: string;
  title: string;
  publisher: string;
  url: string;
  domain: string;
  text: string;
  similarity: number;
  indexVersion: string;
}

@Injectable()
export class RagService {
  constructor(
    private readonly prisma: PrismaService,
    @Inject(CONFIG) private readonly config: AppConfig,
  ) {}

  async retrieve(query: string, limit = 6): Promise<RagSourceChunk[]> {
    if (!query.trim()) return [];
    if (!this.config.aiEmbeddingUrl || !this.config.aiEmbeddingApiKey || !this.config.aiEmbeddingModel) {
      return [];
    }

    const embedding = await this.embed(query);
    if (!embedding) return [];

    const vector = `[${embedding.join(',')}]`;
    const rows = await this.prisma.$queryRawUnsafe<Array<{
      id: string;
      source_id: string;
      title: string;
      publisher: string;
      url: string;
      domain: string;
      text: string;
      similarity: number;
      index_version: string;
    }>>(`
      SELECT c.id::text AS id,
             s.id::text AS source_id,
             s.title,
             s.publisher,
             s.url,
             s.domain,
             c.text,
             d.index_version,
             1 - (c.embedding <=> $1::vector) AS similarity
      FROM rag_chunks c
      JOIN rag_documents d ON d.id = c.document_id
      JOIN rag_sources s ON s.id = d.source_id
      WHERE s.status = 'approved'
        AND d.approved_at IS NOT NULL
        AND d.revoked_at IS NULL
      ORDER BY c.embedding <=> $1::vector
      LIMIT $2
    `, vector, limit);

    return rows
      .filter((row) => Number(row.similarity) >= 0.72)
      .map((row) => ({
        id: row.id,
        sourceId: row.source_id,
        title: row.title,
        publisher: row.publisher,
        url: row.url,
        domain: row.domain,
        text: row.text,
        similarity: Number(row.similarity),
        indexVersion: row.index_version,
      }));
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
      if (!Array.isArray(embedding) || embedding.length !== 1536) return null;
      return embedding;
    } catch {
      return null;
    }
  }
}
