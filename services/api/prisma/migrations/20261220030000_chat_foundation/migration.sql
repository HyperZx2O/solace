CREATE TYPE "ChatShareMode" AS ENUM ('disabled', 'summary_only', 'approved_excerpts');
CREATE TYPE "ChatRole" AS ENUM ('patient', 'assistant');

CREATE TABLE "chat_conversations" (
    "id" UUID NOT NULL,
    "patient_id" UUID NOT NULL,
    "title" TEXT,
    "deleted_at" TIMESTAMP(3),
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(3) NOT NULL,
    CONSTRAINT "chat_conversations_pkey" PRIMARY KEY ("id")
);

CREATE TABLE "chat_messages" (
    "id" UUID NOT NULL,
    "conversation_id" UUID NOT NULL,
    "role" "ChatRole" NOT NULL,
    "ciphertext" TEXT NOT NULL,
    "key_id" TEXT NOT NULL,
    "provider" TEXT,
    "model" TEXT,
    "rag_index_version" TEXT,
    "source_ids" JSONB NOT NULL DEFAULT '[]',
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "chat_messages_pkey" PRIMARY KEY ("id")
);

CREATE TABLE "chat_share_records" (
    "id" UUID NOT NULL,
    "patient_id" UUID NOT NULL,
    "mode" "ChatShareMode" NOT NULL DEFAULT 'disabled',
    "granted_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "revoked_at" TIMESTAMP(3),
    CONSTRAINT "chat_share_records_pkey" PRIMARY KEY ("id")
);

CREATE INDEX "chat_conversations_patient_id_created_at_idx" ON "chat_conversations"("patient_id", "created_at");
CREATE INDEX "chat_messages_conversation_id_created_at_idx" ON "chat_messages"("conversation_id", "created_at");
CREATE INDEX "chat_share_records_patient_id_granted_at_idx" ON "chat_share_records"("patient_id", "granted_at");

ALTER TABLE "chat_conversations" ADD CONSTRAINT "chat_conversations_patient_id_fkey" FOREIGN KEY ("patient_id") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE "chat_messages" ADD CONSTRAINT "chat_messages_conversation_id_fkey" FOREIGN KEY ("conversation_id") REFERENCES "chat_conversations"("id") ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE "chat_share_records" ADD CONSTRAINT "chat_share_records_patient_id_fkey" FOREIGN KEY ("patient_id") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE CASCADE;
