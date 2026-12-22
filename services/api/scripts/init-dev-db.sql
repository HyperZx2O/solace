-- Development-only bootstrap, run once by the postgres container.
-- The owner role `Solace` is created by the image. This adds the restricted
-- runtime role used by DATABASE_URL so that append-only tables can be enforced
-- at the database level (Global Rule 5).
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'Solace_app') THEN
    CREATE ROLE "Solace_app" LOGIN PASSWORD 'Solace_app' NOSUPERUSER NOCREATEDB NOCREATEROLE;
  END IF;
END
$$;

GRANT CONNECT ON DATABASE Solace TO "Solace_app";
GRANT USAGE ON SCHEMA public TO "Solace_app";
