-- CP4: AI task rationale, weekly summaries and therapist acknowledgements.
ALTER TABLE "task_assignments" ADD COLUMN "rationale" TEXT;
ALTER TABLE "therapist_profiles" ADD COLUMN "dsa_accepted_at" TIMESTAMP(3),
ADD COLUMN "crisis_responsibilities_accepted_at" TIMESTAMP(3),
ADD COLUMN "emergency_statement_accepted_at" TIMESTAMP(3);

CREATE TABLE "weekly_summaries" (
    "id" UUID NOT NULL,
    "patient_id" UUID NOT NULL,
    "therapist_id" UUID NOT NULL,
    "body" TEXT NOT NULL,
    "disclaimer" TEXT NOT NULL,
    "generated_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "created_at" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMP(3) NOT NULL,
    CONSTRAINT "weekly_summaries_pkey" PRIMARY KEY ("id")
);
CREATE UNIQUE INDEX "weekly_summaries_patient_id_therapist_id_key" ON "weekly_summaries"("patient_id", "therapist_id");
CREATE INDEX "weekly_summaries_therapist_id_generated_at_idx" ON "weekly_summaries"("therapist_id", "generated_at");
ALTER TABLE "weekly_summaries" ADD CONSTRAINT "weekly_summaries_patient_id_fkey" FOREIGN KEY ("patient_id") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE "weekly_summaries" ADD CONSTRAINT "weekly_summaries_therapist_id_fkey" FOREIGN KEY ("therapist_id") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- Global Rule 5: AiScan is append-only metadata.
GRANT SELECT, INSERT ON TABLE "ai_scans" TO "Solace_app";
REVOKE UPDATE, DELETE, TRUNCATE ON TABLE "ai_scans" FROM "Solace_app";
