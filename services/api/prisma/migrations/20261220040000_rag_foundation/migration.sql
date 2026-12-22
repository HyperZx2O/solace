CREATE EXTENSION IF NOT EXISTS vector;

CREATE TYPE "RagSourceStatus" AS ENUM ('draft', 'approved', 'superseded', 'revoked');

CREATE TABLE "rag_sources" (
  "id" UUID NOT NULL,
  "title" TEXT NOT NULL,
  "publisher" TEXT NOT NULL,
  "url" TEXT NOT NULL,
  "domain" TEXT NOT NULL,
  "region" TEXT NOT NULL DEFAULT 'global',
  "publication_date" TIMESTAMP(3),
  "reviewed_at" TIMESTAMP(3) NOT NULL,
  "status" "RagSourceStatus" NOT NULL DEFAULT 'draft',
  "supersedes_id" UUID,
  "license" TEXT,
  "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  "updated_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "rag_sources_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "rag_sources_url_key" UNIQUE ("url")
);

CREATE TABLE "rag_documents" (
  "id" UUID NOT NULL,
  "source_id" UUID NOT NULL,
  "title" TEXT NOT NULL,
  "content_hash" TEXT NOT NULL,
  "index_version" TEXT NOT NULL,
  "approved_at" TIMESTAMP(3),
  "revoked_at" TIMESTAMP(3),
  "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "rag_documents_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "rag_documents_content_hash_key" UNIQUE ("content_hash")
);

CREATE TABLE "rag_chunks" (
  "id" UUID NOT NULL,
  "document_id" UUID NOT NULL,
  "chunk_index" INTEGER NOT NULL,
  "text" TEXT NOT NULL,
  "embedding_id" TEXT,
  "embedding" vector(1536),
  "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "rag_chunks_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "rag_chunks_document_id_chunk_index_key" UNIQUE ("document_id", "chunk_index")
);

CREATE INDEX "rag_sources_status_domain_region_idx" ON "rag_sources"("status", "domain", "region");
CREATE INDEX "rag_documents_source_id_index_version_idx" ON "rag_documents"("source_id", "index_version");
CREATE INDEX "rag_chunks_embedding_idx" ON "rag_chunks" USING hnsw ("embedding" vector_cosine_ops);

ALTER TABLE "rag_documents" ADD CONSTRAINT "rag_documents_source_id_fkey" FOREIGN KEY ("source_id") REFERENCES "rag_sources"("id") ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE "rag_chunks" ADD CONSTRAINT "rag_chunks_document_id_fkey" FOREIGN KEY ("document_id") REFERENCES "rag_documents"("id") ON DELETE CASCADE ON UPDATE CASCADE;
