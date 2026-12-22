ALTER TABLE "therapist_profiles" ADD COLUMN "connection_code" TEXT;
UPDATE "therapist_profiles"
SET "connection_code" = upper(substr(md5(id::text), 1, 16))
WHERE "connection_code" IS NULL;
ALTER TABLE "therapist_profiles" ALTER COLUMN "connection_code" SET NOT NULL;
CREATE UNIQUE INDEX "therapist_profiles_connection_code_key" ON "therapist_profiles"("connection_code");