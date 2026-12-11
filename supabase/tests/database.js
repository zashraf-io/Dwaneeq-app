// A Postgres in memory with the parts of Supabase that the migrations need.
import { PGlite } from '@electric-sql/pglite';
import { readFileSync, readdirSync } from 'node:fs';

const migrations = new URL('../migrations/', import.meta.url);

export async function createDatabase() {
  const db = new PGlite();
  await db.exec(`
    create role anon; create role authenticated;
    create schema auth;
    create table auth.users (
      id uuid primary key, email text, email_confirmed_at timestamptz
    );
    create function auth.uid() returns uuid language sql stable as $$
      select nullif(current_setting('request.jwt.claim.sub', true), '')::uuid
    $$;
    grant usage on schema auth, public to anon, authenticated;
    -- Supabase's own defaults, which the migrations must undo.
    alter default privileges in schema public
      grant all on tables to anon, authenticated;
    alter default privileges in schema public
      grant all on functions to anon, authenticated;
  `);
  for (const file of readdirSync(migrations).sort()) {
    await db.exec(readFileSync(new URL(file, migrations), 'utf8'));
  }
  return db;
}

/// Runs [work] as a signed-in user, or as nobody if [userId] is null.
export function as(db, userId, work) {
  return db.transaction(async (tx) => {
    await tx.query("select set_config('request.jwt.claim.sub', $1, true)", [
      userId ?? '',
    ]);
    await tx.exec(`set local role ${userId ? 'authenticated' : 'anon'}`);
    return work(tx);
  });
}

/// Calls a function with named arguments, as the Supabase API does.
export async function call(db, userId, name, args) {
  const keys = Object.keys(args);
  const list = keys.map((key, i) => `${key} => $${i + 1}`).join(', ');
  const result = await as(db, userId, (tx) =>
    tx.query(`select public.${name}(${list}) as result`, Object.values(args)),
  );
  return result.rows[0].result;
}

export async function addUser(
  db, id, email, { invited = true, owner = false } = {},
) {
  await db.query('insert into auth.users values ($1, $2, now())', [id, email]);
  if (invited) {
    await db.query(
      'insert into public.members (email, is_owner) values (lower($1), $2)',
      [email, owner],
    );
  }
}
