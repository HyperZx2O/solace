-- Waitlist storage for the landing page.
-- Run once against the database in WAITLIST_DATABASE_URL:
--   psql "$WAITLIST_DATABASE_URL" -f db/waitlist.sql
create table if not exists waitlist (
  id bigserial primary key,
  email text not null unique,
  created_at timestamptz not null default now()
);

-- Shared, authoritative rate limiting. IP is stored only as a SHA-256 hash.
create table if not exists waitlist_attempts (
  id bigserial primary key,
  ip_hash text not null,
  attempted_at timestamptz not null default now()
);
create index if not exists waitlist_attempts_ip_time_idx
  on waitlist_attempts (ip_hash, attempted_at);
