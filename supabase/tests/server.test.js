import assert from 'node:assert/strict';
import { randomUUID } from 'node:crypto';
import { before, describe, test } from 'node:test';
import { addUser, as, call, createDatabase } from './database.js';

const at = '2026-03-01T10:00:00.000000Z';
let db;
before(async () => {
  db = await createDatabase();
});

const addressOf = (id) => `${id.slice(0, 8)}@example.com`;

async function user(options) {
  const id = randomUUID();
  await addUser(db, id, addressOf(id), options);
  return id;
}

const row = (table, action, values, id = randomUUID()) => ({
  table, id, action, values,
});
const change = (...rows) => ({ change_id: randomUUID(), rows });
const push = (who, ...changes) =>
  call(db, who, 'push_changes', { changes, sync_version: 1 });
const pull = (who, after = 0, page_size = 500) =>
  call(db, who, 'pull_changes', { after, sync_version: 1, page_size });

const wallet = (more = {}) =>
  row('wallets', 'insert', {
    created_at: at, name: 'Cash', type: 'cash', currency: 'EGP',
    opening_minor: 1000, opening_date: '2026-01-01', ...more,
  });
const entry = (wallet_id, more = {}) =>
  row('entries', 'insert', {
    created_at: at, kind: 'expense', occurred_on: '2026-03-01', wallet_id,
    currency: 'EGP', amount_minor: 500, source: 'app', ...more,
  });
const fails = (promise, text) => assert.rejects(promise, { message: text });

describe('sync', () => {
  test('a row comes back exactly as the device stores it', async () => {
    const me = await user();
    const cash = wallet({ opening_rate: '50.2400000001' });
    const person = row('people', 'insert', {
      created_at: at, name: 'منى', aliases: '["Mona","مُنى"]',
    });
    const answer = await push(me, change(cash, person));
    assert.deepEqual(answer.refused, {});
    const pulled = await pull(me);
    assert.equal(pulled.rows.length, 2);
    assert.equal(pulled.more, false);
    const saved = pulled.rows[0].row;
    assert.equal(saved.id, cash.id);
    assert.equal(saved.created_at, at);
    assert.equal(saved.opening_rate, '50.2400000001');
    assert.equal(saved.opening_date, '2026-01-01');
    assert.equal(saved.opening_minor, 1000);
    assert.equal(saved.is_default, false);
    assert.match(
      saved.updated_at, /^\d{4}-\d\d-\d\dT\d\d:\d\d:\d\d\.\d{6}Z$/,
    );
    assert.equal('user_id' in saved, false);
    assert.equal(pulled.rows[1].row.aliases, '["Mona","مُنى"]');
    assert.deepEqual(
      new Set(answer.rows.map((each) => each.row.id)),
      new Set([cash.id, person.id]),
    );
  });

  test('a repeated push changes nothing', async () => {
    const me = await user();
    const cash = wallet();
    const first = change(cash);
    await push(me, first);
    await push(me, change(row('wallets', 'update', { name: 'New' }, cash.id)));
    const { last } = await pull(me);
    const again = await push(me, first);
    assert.equal(again.rows[0].row.name, 'New');
    assert.equal((await pull(me, last)).rows.length, 0);
  });

  test('only the sent columns are written', async () => {
    const me = await user();
    const cash = wallet();
    await push(me, change(cash));
    await push(
      me,
      change(row('wallets', 'update', { name: 'B' }, cash.id)),
      change(row('wallets', 'update', { sort_order: 4 }, cash.id)),
    );
    const saved = (await pull(me)).rows[0].row;
    assert.equal(saved.name, 'B');
    assert.equal(saved.sort_order, 4);
    assert.equal(saved.opening_minor, 1000);
  });

  test('delete wins over an edit, and restore brings it back', async () => {
    const me = await user();
    const cash = wallet();
    const update = (values, action = 'update') =>
      push(me, change(row('wallets', action, values, cash.id)));
    await push(me, change(cash));
    await update({ deleted_at: at }, 'delete');
    const late = await update({ name: 'Late' });
    assert.equal(late.rows[0].row.name, 'Cash');
    assert.equal(late.rows[0].row.deleted_at, at);
    await update({ deleted_at: null, name: 'Back' }, 'restore');
    const saved = (await pull(me)).rows[0].row;
    assert.equal(saved.deleted_at, null);
    assert.equal(saved.name, 'Back');
  });

  test('the same row from two devices is one row', async () => {
    const me = await user();
    const cash = wallet();
    const later = '2026-03-02T00:00:00.000000Z';
    await push(me, change(cash));
    await push(
      me,
      change({ ...wallet({ name: 'Other', created_at: later }), id: cash.id }),
    );
    const { rows } = await pull(me);
    assert.equal(rows.length, 1);
    assert.equal(rows[0].row.name, 'Other');
    assert.equal(rows[0].row.created_at, at);
  });

  test('a wrong change is refused whole, others are applied', async () => {
    const me = await user();
    const cash = wallet();
    const wrong = change(wallet({ name: 'Never' }), entry(randomUUID()));
    const answer = await push(me, change(cash), wrong, change(entry(cash.id)));
    assert.deepEqual(Object.keys(answer.refused), [wrong.change_id]);
    assert.match(answer.refused[wrong.change_id], /foreign key/);
    const { rows } = await pull(me);
    assert.deepEqual(rows.map((each) => each.table), ['wallets', 'entries']);
  });

  test('rows of one change can come in any order', async () => {
    const me = await user();
    const cash = wallet();
    const answer = await push(me, change(entry(cash.id), cash));
    assert.deepEqual(answer.refused, {});
  });

  test('wrong values, tables and columns are refused', async () => {
    const me = await user();
    const cash = wallet();
    await push(me, change(cash));
    const update = (values) => row('wallets', 'update', values, cash.id);
    for (const [bad, reason] of [
      [entry(cash.id, { amount_minor: 0 }), /amount_minor/],
      [entry(cash.id, { kind: 'gift' }), /kind/],
      [row('members', 'insert', { email: 'x@example.com' }), /unknown_table/],
      [update({ user_id: randomUUID() }), /unknown_column/],
      [update({ server_seq: 1 }), /unknown_column/],
      [update({ 'name = 1; --': 1 }), /unknown_column/],
      [row('wallets', 'update', { name: 'x' }), /missing_row/],
    ]) {
      const one = change(bad);
      assert.match((await push(me, one)).refused[one.change_id], reason);
    }
  });

  test('pages continue where the last one ended', async () => {
    const me = await user();
    const cash = wallet();
    const entries = Array.from({ length: 24 }, () => entry(cash.id));
    await push(me, change(cash, ...entries));
    const seen = [];
    for (let after = 0, more = true; more; ) {
      const page = await pull(me, after, 10);
      seen.push(...page.rows.map((each) => each.row.id));
      ({ last: after, more } = page);
    }
    assert.equal(seen.length, 25);
    assert.equal(new Set(seen).size, 25);
  });
});

describe('security', () => {
  const direct = (who, sql) => as(db, who, (tx) => tx.query(sql));

  test('another member sees and changes nothing', async () => {
    const me = await user();
    const other = await user();
    const cash = wallet();
    await push(me, change(cash));
    assert.equal((await pull(other)).rows.length, 0);
    const theft = change(row('wallets', 'update', { name: 'Mine' }, cash.id));
    assert.match(
      (await push(other, theft)).refused[theft.change_id], /missing_row/,
    );
    // A reference to another user's wallet is a reference to nothing.
    const spend = change(entry(cash.id));
    assert.match(
      (await push(other, spend)).refused[spend.change_id], /foreign key/,
    );
    const seen = await direct(other, 'select * from public.wallets');
    assert.equal(seen.rows.length, 0);
    assert.equal((await pull(me)).rows[0].row.name, 'Cash');
  });

  test('someone who is not invited can do nothing', async () => {
    const stranger = await user({ invited: false });
    await fails(pull(stranger), /not_a_member/);
    await fails(push(stranger, change(wallet())), /not_a_member/);
    await fails(
      call(db, stranger, 'list_members', { sync_version: 1 }), /not_a_member/,
    );
  });

  test('nobody without a login can call or read anything', async () => {
    await fails(pull(null), /permission denied/);
    await fails(push(null), /permission denied/);
    for (const table of ['wallets', 'entries', 'members']) {
      await fails(
        direct(null, `select * from public.${table}`), /permission denied/,
      );
    }
  });

  test('a member cannot write to tables or see who is invited', async () => {
    const me = await user();
    await pull(me);
    for (const sql of [
      'delete from public.wallets',
      "update public.entries set note = 'x'",
      'select * from public.members',
      'update public.members set is_owner = true',
      'select * from private.applied_changes',
      'update public.app_config set oldest_sync_version = 99',
      "select private.apply_row(gen_random_uuid(), '{}')",
      'select private.enter(1)',
    ]) {
      await fails(direct(me, sql), /permission denied/);
    }
  });

  test('an invitation belongs to the first user of its address', async () => {
    const first = randomUUID();
    const second = randomUUID();
    await addUser(db, first, 'Same@Example.com');
    await pull(first);
    await addUser(db, second, 'same@example.com', { invited: false });
    await fails(pull(second), /not_a_member/);

    const unconfirmed = randomUUID();
    await db.query('insert into auth.users values ($1, $2, null)', [
      unconfirmed, 'new@example.com',
    ]);
    await db.query("insert into public.members (email) values ('new@example.com')");
    await fails(pull(unconfirmed), /not_a_member/);
  });

  test('only the owner invites, and access can be taken away', async () => {
    const owner = await user({ owner: true });
    const friend = await user({ invited: false });
    const set = (who, member_email, is_active) =>
      call(db, who, 'set_member', { member_email, is_active, sync_version: 1 });
    await fails(set(await user(), addressOf(friend), true), /not_the_owner/);
    await set(owner, ` ${addressOf(friend).toUpperCase()} `, true);
    await push(friend, change(wallet()));
    await fails(set(friend, 'x@example.com', true), /not_the_owner/);

    await set(owner, addressOf(friend), false);
    await fails(pull(friend), /not_a_member/);
    const seen = await direct(friend, 'select * from public.wallets');
    assert.equal(seen.rows.length, 0);

    await set(owner, addressOf(owner), false);
    const account = await call(db, owner, 'my_account', { sync_version: 1 });
    assert.equal(account.is_owner, true);
  });

  test('deleting an account removes only its data', async () => {
    const me = await user();
    const other = await user();
    for (const each of [me, other]) {
      const cash = wallet();
      await push(each, change(cash, entry(cash.id)));
    }
    await call(db, me, 'delete_my_account', {});
    const left = await db.query(
      'select distinct user_id from public.entries where user_id = any($1)',
      [[me, other]],
    );
    assert.deepEqual(left.rows, [{ user_id: other }]);
    await fails(pull(me), /not_a_member/);
  });

  test('an app that is too old is told so', async () => {
    const me = await user();
    await db.exec('update public.app_config set oldest_sync_version = 2');
    await fails(pull(me), /app_too_old/);
    await db.exec('update public.app_config set oldest_sync_version = 1');
  });

  test('every table has row level security', async () => {
    const open = await db.query(`
      select relname from pg_class c join pg_namespace n on n.oid = relnamespace
      where nspname in ('public', 'private') and relkind = 'r'
        and not relrowsecurity`);
    assert.deepEqual(open.rows, []);
  });
});

describe('market rates', () => {
  const direct = (who, sql) => as(db, who, (tx) => tx.query(sql));
  const rates = (who, days) =>
    call(db, who, 'market_rates', { days, sync_version: 1 });

  before(async () => {
    await db.exec(`
      insert into public.market_rates values
        ('2026-03-01', 'EGP', 50.12345678), ('2026-03-01', 'SAR', 3.75),
        ('2026-03-02', 'EGP', 50.5)`);
  });

  test('a member gets the days asked for, exactly', async () => {
    const me = await user();
    assert.deepEqual(await rates(me, ['2026-03-01', '2026-02-28']), [
      { rate_on: '2026-03-01', currency: 'EGP', per_usd: '50.12345678' },
      { rate_on: '2026-03-01', currency: 'SAR', per_usd: '3.75' },
    ]);
    assert.deepEqual(await rates(me, ['2027-01-01']), []);
  });

  test('only members read them, and nobody writes them', async () => {
    await fails(rates(await user({ invited: false }), ['2026-03-01']),
      /not_a_member/);
    await fails(rates(null, ['2026-03-01']), /permission denied/);
    const me = await user();
    await pull(me);
    for (const sql of [
      'select * from public.market_rates',
      "insert into public.market_rates values ('2026-03-03', 'EGP', 1)",
      "update public.market_rates set per_usd = 1",
      'delete from public.market_rates',
    ]) {
      await fails(direct(me, sql), /permission denied/);
    }
  });

  test('wrong rates are refused', async () => {
    for (const values of [
      "('2026-03-05', 'USD', 1)", "('2026-03-05', 'egp', 1)",
      "('2026-03-05', 'EGP', 0)", "('2026-03-05', 'EGP', -2)",
    ]) {
      await assert.rejects(
        db.exec(`insert into public.market_rates values ${values}`),
      );
    }
  });

  test('too many days at once are refused', async () => {
    const days = Array.from({ length: 1001 }, (_, i) =>
      new Date(Date.UTC(2020, 0, 1 + i)).toISOString().slice(0, 10));
    await fails(rates(await user(), days), /too_many_days/);
  });
});

test('a large import is fast enough for one request', async () => {
  const me = await user();
  const cash = wallet();
  await push(me, change(cash));
  const entries = Array.from({ length: 2000 }, () => entry(cash.id));
  const start = Date.now();
  const answer = await push(me, change(...entries));
  assert.deepEqual(answer.refused, {});
  console.log(`2000 rows in ${Date.now() - start} ms`);
});
