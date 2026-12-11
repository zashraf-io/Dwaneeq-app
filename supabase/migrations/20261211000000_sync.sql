-- The server side of Dwaneeq (docs/SPEC.md, sections 11 to 13).
--
-- Devices never write to the tables. They call push_changes, which checks who
-- is asking, and read with pull_changes. All of this is one transaction, so if
-- any part fails, nothing has changed.

begin;

-- What no client can call or see.
create schema if not exists private;
revoke all on schema private from public, anon, authenticated;

-- ---------------------------------------------------------------------------
-- People who may use the app
-- ---------------------------------------------------------------------------

create table public.members (
  email text primary key check (email = lower(trim(email)) and email like '%@%'),
  -- Set at the first sign-in with this address.
  user_id uuid unique references auth.users (id) on delete set null,
  is_owner boolean not null default false,
  active boolean not null default true,
  created_at timestamptz not null default now()
);

create table public.app_config (
  id int primary key default 1 check (id = 1),
  -- Apps with an older sync version keep working, but only on their device.
  oldest_sync_version int not null default 1
);
insert into public.app_config default values;

create function private.is_active_member() returns boolean
language sql stable security definer set search_path = ''
as $$
  select exists (
    select 1 from public.members
    where user_id = (select auth.uid()) and active
  );
$$;

create function private.is_currency(code text) returns boolean
language sql immutable set search_path = ''
as $$ select code ~ '^[A-Z]{3}$' $$;

-- ---------------------------------------------------------------------------
-- The user's data. The same columns as on the devices, and user_id.
-- ---------------------------------------------------------------------------

create sequence private.server_seq;

create table public.profiles (
  user_id uuid not null references auth.users (id) on delete cascade,
  id uuid not null,
  created_at timestamptz not null,
  updated_at timestamptz not null,
  server_seq bigint not null,
  deleted_at timestamptz,
  base_currency text not null check (private.is_currency(base_currency)),
  language text not null check (length(language) <= 10),
  reminder_time text check (reminder_time ~ '^[0-2][0-9]:[0-5][0-9]$'),
  heads_up_on boolean not null default true,
  primary key (user_id, id)
);

create table public.wallets (
  user_id uuid not null references auth.users (id) on delete cascade,
  id uuid not null,
  created_at timestamptz not null,
  updated_at timestamptz not null,
  server_seq bigint not null,
  deleted_at timestamptz,
  name text not null check (length(name) <= 200),
  type text not null check (type in ('cash', 'card', 'bank', 'online')),
  currency text not null check (private.is_currency(currency)),
  opening_minor bigint not null,
  opening_date date not null,
  opening_rate numeric check (opening_rate > 0),
  is_default boolean not null default false,
  sort_order int not null default 0,
  archived_at timestamptz,
  primary key (user_id, id)
);

create table public.categories (
  user_id uuid not null references auth.users (id) on delete cascade,
  id uuid not null,
  created_at timestamptz not null,
  updated_at timestamptz not null,
  server_seq bigint not null,
  deleted_at timestamptz,
  name text not null check (length(name) <= 200),
  type text not null check (type in ('expense', 'income')),
  parent_id uuid,
  merged_into_id uuid,
  archived_at timestamptz,
  primary key (user_id, id)
);

create table public.people (
  user_id uuid not null references auth.users (id) on delete cascade,
  id uuid not null,
  created_at timestamptz not null,
  updated_at timestamptz not null,
  server_seq bigint not null,
  deleted_at timestamptz,
  name text not null check (length(name) <= 200),
  -- A JSON list, kept exactly as the device wrote it.
  aliases text not null default '[]' check (jsonb_typeof(aliases::jsonb) = 'array'),
  archived_at timestamptz,
  primary key (user_id, id)
);

create table public.entries (
  user_id uuid not null references auth.users (id) on delete cascade,
  id uuid not null,
  created_at timestamptz not null,
  updated_at timestamptz not null,
  server_seq bigint not null,
  deleted_at timestamptz,
  kind text not null check (kind in (
    'expense', 'income', 'refund', 'transfer', 'given', 'received',
    'forgiven_by_me', 'forgiven_to_me', 'adjust_down', 'adjust_up'
  )),
  occurred_on date not null,
  wallet_id uuid,
  currency text not null check (private.is_currency(currency)),
  amount_minor bigint not null check (amount_minor > 0),
  to_wallet_id uuid,
  to_currency text check (private.is_currency(to_currency)),
  to_amount_minor bigint check (to_amount_minor > 0),
  category_id uuid,
  person_id uuid,
  rate numeric check (rate > 0),
  rate_source text check (rate_source in ('user', 'market', 'estimate')),
  base_minor bigint,
  base_currency text check (private.is_currency(base_currency)),
  note text not null default '' check (length(note) <= 5000),
  raw_text text check (length(raw_text) <= 5000),
  group_id uuid,
  refund_of_id uuid,
  schedule_event_id uuid,
  source text not null check (source in ('app', 'import', 'agent')),
  primary key (user_id, id)
);

create table public.shortcuts (
  user_id uuid not null references auth.users (id) on delete cascade,
  id uuid not null,
  created_at timestamptz not null,
  updated_at timestamptz not null,
  server_seq bigint not null,
  deleted_at timestamptz,
  label text not null check (length(label) <= 200),
  kind text not null check (kind in (
    'expense', 'income', 'refund', 'transfer', 'given', 'received',
    'forgiven_by_me', 'forgiven_to_me', 'adjust_down', 'adjust_up'
  )),
  currency text not null check (private.is_currency(currency)),
  amount_minor bigint check (amount_minor > 0),
  wallet_id uuid,
  category_id uuid,
  person_id uuid,
  is_pinned boolean not null default false,
  sort_order int not null default 0,
  primary key (user_id, id)
);

create table public.schedules (
  user_id uuid not null references auth.users (id) on delete cascade,
  id uuid not null,
  created_at timestamptz not null,
  updated_at timestamptz not null,
  server_seq bigint not null,
  deleted_at timestamptz,
  name text not null check (length(name) <= 200),
  kind text not null check (kind in ('expense', 'income', 'transfer')),
  currency text not null check (private.is_currency(currency)),
  amount_minor bigint not null check (amount_minor > 0),
  amount_mode text not null check (amount_mode in ('fixed', 'last', 'average')),
  wallet_id uuid,
  to_wallet_id uuid,
  category_id uuid,
  person_id uuid,
  start_on date not null,
  every_n int not null check (every_n > 0),
  unit text not null check (unit in ('day', 'week', 'month')),
  end_on date,
  auto_save boolean not null default false,
  primary key (user_id, id)
);

create table public.schedule_events (
  user_id uuid not null references auth.users (id) on delete cascade,
  id uuid not null,
  created_at timestamptz not null,
  updated_at timestamptz not null,
  server_seq bigint not null,
  deleted_at timestamptz,
  schedule_id uuid not null,
  due_on date not null,
  status text not null check (status in ('confirmed', 'skipped', 'postponed')),
  postponed_to date,
  entry_id uuid,
  primary key (user_id, id)
);

create table public.wishes (
  user_id uuid not null references auth.users (id) on delete cascade,
  id uuid not null,
  created_at timestamptz not null,
  updated_at timestamptz not null,
  server_seq bigint not null,
  deleted_at timestamptz,
  name text not null check (length(name) <= 200),
  price_minor bigint not null,
  currency text not null check (private.is_currency(currency)),
  done_at timestamptz,
  primary key (user_id, id)
);

-- A reference includes user_id, so it can never point to another user's row.
-- It is checked at the end of each change, because rows can come in any order.
do $$
declare
  link record;
begin
  for link in
    select * from (values
      ('categories', 'parent_id', 'categories'),
      ('categories', 'merged_into_id', 'categories'),
      ('entries', 'wallet_id', 'wallets'),
      ('entries', 'to_wallet_id', 'wallets'),
      ('entries', 'category_id', 'categories'),
      ('entries', 'person_id', 'people'),
      ('entries', 'refund_of_id', 'entries'),
      ('entries', 'schedule_event_id', 'schedule_events'),
      ('shortcuts', 'wallet_id', 'wallets'),
      ('shortcuts', 'category_id', 'categories'),
      ('shortcuts', 'person_id', 'people'),
      ('schedules', 'wallet_id', 'wallets'),
      ('schedules', 'to_wallet_id', 'wallets'),
      ('schedules', 'category_id', 'categories'),
      ('schedules', 'person_id', 'people'),
      ('schedule_events', 'schedule_id', 'schedules'),
      ('schedule_events', 'entry_id', 'entries')
    ) as links (source, link_column, target)
  loop
    execute format(
      'alter table public.%I add foreign key (user_id, %I)
         references public.%I (user_id, id) deferrable initially deferred',
      link.source, link.link_column, link.target
    );
    execute format(
      'create index on public.%I (user_id, %I) where %I is not null',
      link.source, link.link_column, link.link_column
    );
  end loop;
end $$;

create index on public.entries (user_id, occurred_on);

-- Changes that are already applied. A device repeats a push if the answer was
-- lost.
create table private.applied_changes (
  user_id uuid not null references auth.users (id) on delete cascade,
  change_id uuid not null,
  applied_at timestamptz not null default now(),
  primary key (user_id, change_id)
);

-- ---------------------------------------------------------------------------
-- Access
-- ---------------------------------------------------------------------------

create function private.synced_tables() returns text[]
language sql immutable set search_path = ''
as $$
  select array[
    'profiles', 'wallets', 'categories', 'people', 'entries', 'shortcuts',
    'schedules', 'schedule_events', 'wishes'
  ];
$$;

do $$
declare
  synced text;
begin
  foreach synced in array private.synced_tables() loop
    execute format('create index on public.%I (user_id, server_seq)', synced);
    execute format('alter table public.%I enable row level security', synced);
    execute format('revoke all on public.%I from public, anon, authenticated', synced);
    execute format('grant select on public.%I to authenticated', synced);
    execute format(
      'create policy "Active members read their own rows" on public.%I
         for select to authenticated
         using (user_id = (select auth.uid()) and (select private.is_active_member()))',
      synced
    );
  end loop;
end $$;

-- No policies: only the functions below use these.
alter table public.members enable row level security;
alter table public.app_config enable row level security;
alter table private.applied_changes enable row level security;
revoke all on public.members, public.app_config from public, anon, authenticated;

-- ---------------------------------------------------------------------------
-- Sync
-- ---------------------------------------------------------------------------

-- Returns the user's id. Refuses anyone who is not invited, and apps that are
-- too old.
create function private.enter(sync_version int) returns uuid
language plpgsql security definer set search_path = ''
as $$
declare
  me uuid := (select auth.uid());
begin
  if me is null then
    raise exception 'not_signed_in';
  end if;
  if not private.is_active_member() then
    -- The invitation is for an address, and belongs to its first user.
    update public.members m set user_id = me
    from auth.users u
    where u.id = me and u.email_confirmed_at is not null
      and m.email = lower(u.email) and m.user_id is null and m.active;
    if not found then
      raise exception 'not_a_member';
    end if;
  end if;
  if sync_version is null
     or sync_version < (select oldest_sync_version from public.app_config) then
    raise exception 'app_too_old';
  end if;
  return me;
end $$;

-- A row in the text form that the devices store.
create function private.row_for_device(data jsonb) returns jsonb
language sql stable set search_path = ''
as $$
  select jsonb_object_agg(key, case
    when jsonb_typeof(value) = 'null' then value
    when key like '%\_at' then to_jsonb(to_char(
      (value #>> '{}')::timestamptz at time zone 'UTC',
      'YYYY-MM-DD"T"HH24:MI:SS.US"Z"'
    ))
    -- As text, because a JSON number may lose digits.
    when key in ('rate', 'opening_rate') then to_jsonb(value #>> '{}')
    else value
  end)
  from jsonb_each(data - 'user_id');
$$;

-- Applies one row change for the user [me].
create function private.apply_row(me uuid, change jsonb) returns void
language plpgsql set search_path = ''
as $$
declare
  target text := change ->> 'table';
  row_id uuid := (change ->> 'id')::uuid;
  action text := change ->> 'action';
  sent jsonb := change -> 'values';
  complete jsonb;
  columns text[];
  column_list text;
  wrong text;
  stored_deleted timestamptz;
  is_stored boolean;
begin
  if target is null or not target = any (private.synced_tables()) then
    raise exception 'unknown_table %', target;
  end if;
  if row_id is null or jsonb_typeof(sent) is distinct from 'object'
     or action is null
     or action not in ('insert', 'update', 'delete', 'restore') then
    raise exception 'wrong_change';
  end if;

  -- Only columns that exist and that a device may set.
  select array_agg(sent_key), min(sent_key) filter (where
    sent_key in ('id', 'user_id', 'updated_at', 'server_seq') or not exists (
      select 1 from pg_catalog.pg_attribute a
      where a.attrelid = format('public.%I', target)::regclass
        and a.attname = sent_key and a.attnum > 0 and not a.attisdropped
    )
  ) into columns, wrong from jsonb_object_keys(sent) as keys (sent_key);
  if wrong is not null then
    raise exception 'unknown_column %.%', target, wrong;
  end if;
  columns := coalesce(columns, '{}');

  execute format(
    'select true, deleted_at from public.%I where user_id = $1 and id = $2',
    target
  ) into is_stored, stored_deleted using me, row_id;
  is_stored := coalesce(is_stored, false);

  -- Delete wins: only a restore changes a deleted row.
  if stored_deleted is not null and action <> 'restore' then
    return;
  end if;
  if not is_stored and action <> 'insert' then
    raise exception 'missing_row %.%', target, row_id;
  end if;

  complete := sent || jsonb_build_object(
    'id', row_id,
    'user_id', me,
    'updated_at', clock_timestamp(),
    'server_seq', nextval('private.server_seq')
  );
  if is_stored then
    -- The first device that made this row decides when it was created.
    columns := array_remove(columns, 'created_at')
      || array['updated_at', 'server_seq'];
  else
    -- Columns that were not sent get their default.
    columns := columns || array['id', 'user_id', 'updated_at', 'server_seq'];
  end if;
  select string_agg(quote_ident(c), ', ') into column_list
  from unnest(columns) as c;

  if is_stored then
    execute format(
      'update public.%1$I set (%2$s) = (
         select %2$s from jsonb_populate_record(null::public.%1$I, $3)
       ) where user_id = $1 and id = $2',
      target, column_list
    ) using me, row_id, complete;
  else
    execute format(
      'insert into public.%1$I (%2$s)
         select %2$s from jsonb_populate_record(null::public.%1$I, $1)',
      target, column_list
    ) using complete;
  end if;
end $$;

-- Applies changes in order: [{"change_id": ..., "rows": [...]}, ...]. Each one
-- is applied completely or not at all.
--
-- Returns {"refused": {change_id: reason}, "rows": [{"table", "row"}]} with
-- every row that was sent, as it is now.
create function public.push_changes(changes jsonb, sync_version int) returns jsonb
language plpgsql security definer set search_path = ''
-- An import is one large change.
set statement_timeout = '60s'
as $$
declare
  me uuid := private.enter(sync_version);
  one jsonb;
  item jsonb;
  this_id uuid;
  synced text;
  refused jsonb := '{}';
  saved jsonb := '[]';
  found_rows jsonb;
begin
  if jsonb_typeof(changes) is distinct from 'array' then
    raise exception 'wrong_change';
  end if;
  -- One push at a time for each user. So server_seq grows in the order in
  -- which rows become visible, and no device can skip one.
  perform pg_advisory_xact_lock(hashtextextended(me::text, 0));

  for one in select value from jsonb_array_elements(changes) loop
    this_id := (one ->> 'change_id')::uuid;
    continue when exists (
      select 1 from private.applied_changes
      where user_id = me and change_id = this_id
    );
    begin
      for item in select value from jsonb_array_elements(one -> 'rows') loop
        perform private.apply_row(me, item);
      end loop;
      set constraints all immediate;
      insert into private.applied_changes (user_id, change_id)
      values (me, this_id);
    exception when others then
      -- Only this change is undone.
      refused := refused || jsonb_build_object(this_id::text, sqlerrm);
    end;
    set constraints all deferred;
  end loop;

  delete from private.applied_changes
  where user_id = me and applied_at < now() - interval '90 days';

  foreach synced in array private.synced_tables() loop
    execute format(
      'select jsonb_agg(jsonb_build_object(
         ''table'', %1$L, ''row'', private.row_for_device(to_jsonb(t))))
       from public.%1$I t
       where t.user_id = $1 and t.id in (
         select (r ->> ''id'')::uuid
         from jsonb_array_elements($2) c, jsonb_array_elements(c -> ''rows'') r
         where r ->> ''table'' = %1$L
       )', synced
    ) into found_rows using me, changes;
    saved := saved || coalesce(found_rows, '[]');
  end loop;
  return jsonb_build_object('refused', refused, 'rows', saved);
end $$;

-- The user's rows that changed after [after], oldest change first.
create function public.pull_changes(
  after bigint, sync_version int, page_size int default 500
) returns jsonb
language plpgsql security definer set search_path = ''
as $$
declare
  me uuid := private.enter(sync_version);
  most int := least(greatest(page_size, 1), 1000);
  every_table text;
  found_rows jsonb;
  row_count int;
  last_seq bigint;
begin
  -- Every table gives at most one page, in the order of its index.
  select string_agg(format(
    '(select %1$L as source, t.server_seq as seq, to_jsonb(t) as data
      from public.%1$I t where t.user_id = $1 and t.server_seq > $2
      order by t.server_seq limit $3)', n
  ), ' union all ') into every_table from unnest(private.synced_tables()) as n;

  execute format(
    'select coalesce(jsonb_agg(jsonb_build_object(
        ''table'', p.source, ''row'', private.row_for_device(p.data)
      ) order by p.seq), ''[]''), count(*), max(p.seq)
     from (select * from (%s) u order by u.seq limit $3) p', every_table
  ) into found_rows, row_count, last_seq using me, after, most;

  return jsonb_build_object(
    'rows', found_rows,
    'last', coalesce(last_seq, after),
    'more', row_count = most
  );
end $$;

-- ---------------------------------------------------------------------------
-- Account
-- ---------------------------------------------------------------------------

-- Who is asking, and whether there is data already.
create function public.my_account(sync_version int) returns jsonb
language plpgsql security definer set search_path = ''
as $$
declare
  me uuid := private.enter(sync_version);
begin
  return (
    select jsonb_build_object(
      'user_id', me,
      'email', m.email,
      'is_owner', m.is_owner,
      'base_currency', (
        select p.base_currency from public.profiles p
        where p.user_id = me and p.deleted_at is null
        order by p.created_at, p.id limit 1
      )
    ) from public.members m where m.user_id = me
  );
end $$;

create function private.enter_as_owner(sync_version int) returns void
language plpgsql security definer set search_path = ''
as $$
declare
  me uuid := private.enter(sync_version);
begin
  if not exists (
    select 1 from public.members where user_id = me and is_owner
  ) then
    raise exception 'not_the_owner';
  end if;
end $$;

-- The owner invites people, and can take access away.
create function public.list_members(sync_version int) returns jsonb
language plpgsql security definer set search_path = ''
as $$
begin
  perform private.enter_as_owner(sync_version);
  return (
    select coalesce(jsonb_agg(jsonb_build_object(
      'email', email, 'active', active, 'is_owner', is_owner,
      'has_joined', user_id is not null
    ) order by created_at, email), '[]') from public.members
  );
end $$;

create function public.set_member(
  member_email text, is_active boolean, sync_version int
) returns void
language plpgsql security definer set search_path = ''
as $$
begin
  perform private.enter_as_owner(sync_version);
  insert into public.members as m (email, active)
  values (lower(trim(member_email)), is_active)
  -- The owner cannot lock themselves out.
  on conflict (email) do update set active = excluded.active or m.is_owner;
end $$;

-- Deletes the user and all their data from the server, for ever. Except for
-- the owner, the invitation is used up.
create function public.delete_my_account() returns void
language plpgsql security definer set search_path = ''
as $$
declare
  me uuid := (select auth.uid());
begin
  if me is null then
    raise exception 'not_signed_in';
  end if;
  delete from public.members where user_id = me and not is_owner;
  delete from auth.users where id = me;
end $$;

-- Postgres lets everyone call a new function, so this is taken back for all of
-- them. Only these can be called by a signed-in user.
revoke all on all functions in schema private from public, anon, authenticated;
revoke all on function
  public.push_changes(jsonb, int), public.pull_changes(bigint, int, int),
  public.my_account(int), public.list_members(int),
  public.set_member(text, boolean, int), public.delete_my_account()
from public, anon, authenticated;
grant execute on function
  public.push_changes(jsonb, int), public.pull_changes(bigint, int, int),
  public.my_account(int), public.list_members(int),
  public.set_member(text, boolean, int), public.delete_my_account()
to authenticated;
-- The policies call this one as the user.
grant usage on schema private to authenticated;
grant execute on function private.is_active_member() to authenticated;

commit;
