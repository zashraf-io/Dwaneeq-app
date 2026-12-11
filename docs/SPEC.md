# Dwaneeq V2 specification

Status: third draft, 11 December 2026. Phase 1 (core) is done. Phase 2 (the phone app) is built: every V1 section in its own style, automatic rates, backup files, schedules, the text box and the evening reminder. The owner is testing it. Shortcuts come in phase 5. Sync (phase 3) is next.

This file is public with the repo. It must never contain real balances, names or entries. All examples are invented.

**Contents:** [1 Goals](#1-goals) · [2 Core rules](#2-core-rules) · [3 Wallets and entries](#3-wallets-and-entries) · [4 Currencies](#4-currencies) · [5 People and debts](#5-people-and-debts) · [6 Categories](#6-categories) · [7 Quick entry](#7-quick-entry) · [8 Scheduling](#8-scheduling) · [9 Spending insight](#9-spending-insight) · [10 Screens](#10-screens) · [11 Database](#11-database) · [12 Sync](#12-sync) · [13 Accounts and security](#13-accounts-and-security) · [14 Import, export and backup](#14-import-export-and-backup) · [15 Code structure](#15-code-structure) · [16 Tests](#16-tests) · [17 Build phases](#17-build-phases) · [18 Risks](#18-risks) · [19 Decisions](#19-decisions)

---

## 1. Goals

Dwaneeq is a personal finance app for people with irregular income, many small daily purchases and money spread over several cards. V1 was a desktop app, so small purchases ended up in phone notes. V2 succeeds if those notes are no longer needed.

**V2.0 must:**

1. Log a usual purchase in one tap, and any other purchase with a short form or one typed line.
2. Accept a whole day, or several days, at once.
3. Work fully offline on Android **and** Windows, each with its own full SQLite copy, and sync when online.
4. Show how much money is really the user's and how much is free to spend.
5. Keep the real exchange rate of every conversion permanently.
6. Run on free plans.

**Not in V2.0:** monthly budgets, savings targets, shared family wallets, iPhone, open sign-up, an admin panel, bank connections, receipt photos, any LLM feature, access for AI agents (prepared for in section 15).

**Users:** the owner first, then a few invited friends. The database supports several users from the first version.

## 2. Core rules

These hold everywhere. A change that breaks one of them is a bug.

1. **Money is stored as whole numbers in the smallest unit** (piastres, cents), never as floating point.
2. **Balances are calculated from entries.** No balance is stored or synced.
3. **A recorded past value never follows today's exchange rate.**
4. **Transfers and debts are never income or spending.**
5. **Saving never waits for the internet** and never requires a category.
6. **The app does not guess silently.** Unclear input is shown for checking.
7. **Nothing used by an entry is deleted.** Wallets, categories and people are archived.
8. **Entries cannot be dated in the future.** Future money belongs to scheduling.
9. **A date is the user's local calendar date,** with no time zone conversion. Entries on the same day are ordered by creation time.

## 3. Wallets and entries

A **wallet** is a place that holds money in exactly one currency: cash, a prepaid card, a bank account or an online wallet. Its type affects only the icon and grouping. The app never asks for card numbers. A new user starts with one wallet, Cash, which is the default.

Each wallet has an opening balance and an opening date. The opening balance is what the wallet held *before* the entries logged in the app. Entries dated before the opening date appear in reports but do not change the balance.

### Entry kinds

Every entry is one row with a positive amount. Its kind decides the effect.

| Kind | Wallet | Person's balance | Counts as |
|---|---|---|---|
| `expense` | − | no change | Spending |
| `income` | + | no change | Income |
| `refund`: money back for something the user bought | + | no change | **Reduces** spending |
| `transfer` | source −, destination + | no change | Nothing |
| `given`: lent, paid for someone, or repaid by the user | − | + | Nothing |
| `received`: borrowed, kept for someone, or repaid to the user | + | − | Nothing |
| `forgiven_by_me` | no change | − | Spending |
| `forgiven_to_me` | no change | + | Income |
| `adjust_down` | − | no change | Spending, shown as "Unrecorded" |
| `adjust_up` | + | no change | Nothing |

A positive person's balance means they owe the user. A negative one means the user owes them.

### Grouped entries

Some actions create several rows that share a `group_id`. They are shown, edited and deleted as one.

| Action | Rows |
|---|---|
| Withdraw 200 from a card, fee 5 | `transfer` 200 card → cash; `expense` 5 from the card |
| Pay 300 for a shared purchase, 100 of it for the user | `expense` 100; `given` 200 |
| A friend pays 50 for the user's lunch | `received` 50 into Cash; `expense` 50 from Cash |

### Refunds

A refund is never income. It uses an expense category and lowers that category's spending and the month's total.

- It can be linked to the original purchase, which fills in the category, wallet and person. A warning appears if linked refunds exceed the purchase.
- It counts in the month the money came back, so past months do not change. A category can therefore be below zero in a month, and is shown that way.
- A friend paying back their share is a repayment (`received`), not a refund.

### Correct balance

The user types the wallet's real balance. The app creates `adjust_down` or `adjust_up` for the difference and shows the amount before saving.

### Validation

- The amount is above zero. Source and destination wallets differ.
- The category's type matches the kind (`refund` uses expense categories). Changing the kind clears a category that no longer fits.
- A wallet going below zero gives a warning and does not block saving.

## 4. Currencies

The **base currency** is chosen at first setup (EGP by default) and is used for reports. In V2.0 it can be changed only while there are no entries.

The reason is that every entry keeps a fixed base value. Changing from EGP to USD would need the USD rate on the date of every old entry, and the app has daily rates only from the day its rate job starts. Using today's rate for old entries would bring back V1's worst bug.

A later version can offer a guided change that converts each entry at its own date's rate and asks for the missing ones. To keep that possible, each entry records which currency its base value is in.

### Foreign income

Income of $100 stores three things: the amount ($100), the rate (50) and the base value (5,000 EGP). Reports always use the stored base value.

The rate comes from the first source that applies:

1. A rate typed by the user.
2. The market rate for that date.
3. The nearest saved rate, however old. It is marked as an estimate, shown with its date, and replaced **once**, when the real rate for that date arrives. After that it is fixed.
4. Only if no rate was ever saved, the app asks the user for one. It never assumes 1.

Typing a rate is always optional otherwise. The form shows the rate it will use and the day it is from.

### Conversion

A conversion is a transfer between wallets with different currencies. The user enters the amount that left and the amount that arrived, usually when the money arrives. The app stores both amounts and calculates the rate from them, so the rate is never rounded in storage. The market rate for that date is stored beside it for comparison.

### Exchange gain or loss

For each foreign currency, the app tracks how much the user holds and what it cost in base currency, across all wallets of that currency.

| Step | Held | Cost (EGP) | Average | Result |
|---|---|---|---|---|
| Receive $100 at 50 | $100 | 5,000 | 50 | Income 5,000 |
| Receive $100 at 54 | $200 | 10,400 | 52 | Income 5,400 |
| Convert $100, receive 5,300 EGP | $100 | 5,200 | 52 | Gain 100 |

Rules:

- **Convert to base currency:** gain = base amount received − (amount × average cost).
- **Convert from base currency:** the base amount paid is added to the cost.
- **Convert between two foreign currencies:** the cost moves to the new currency, and the gain is zero.
- **Foreign expense:** spending is recorded at that day's rate. The difference from average cost is an exchange gain or loss.
- **Foreign refund:** uses the original purchase's rate if linked, otherwise that day's rate. The amount and its base value return to the amount held and its cost.
- **Opening balance:** needs a rate, which sets its starting cost.
- **`adjust_up` and `adjust_down`:** use the average cost, or that day's rate if nothing is held.
- **Debts:** do not change the amount held or its cost. "Held" therefore means what is in the wallets, plus what people owe the user, minus what the user owes them.
- **Converting more than is held** (borrowed dollars, for example): the missing part gives no gain at that moment, and the amount held becomes negative. The gain or loss appears when the dollars are earned or bought back. Borrowing $100, converting it at 50 and later repaying it with dollars earned at 55 is a loss of 500 EGP.

Gains are shown on their own line and are not part of income. Editing an older foreign entry can change later gains, and the app says so before saving. It never changes other entries' recorded income.

### Market rates

One rate per currency per date comes from the free [currency-api](https://github.com/fawazahmed0/exchange-api), which needs no key, has a second address for when the first fails, and also has **past dates**.

The server keeps them in `market_rates`, so every device uses the same rates. A daily job in `dwaneeq-backups` saves the day's rates there, rounded to 8 decimals, and fills any of the last 7 days it missed. It can also fill past days once, from a chosen date. Devices can read the table only through `market_rates(days)`, and nobody but the job can write to it. A day already saved is never changed.

The app looks for today's rates when it starts or comes back to the front, for the day of an entry while it is typed, and for every day that has an estimated entry. It asks the server first, for all the missing days in one call. A day the server does not have, or every day when the user is not signed in or the server cannot be reached, comes from currency-api directly. A request to currency-api contains only the date.

Unconverted foreign money is valued at the latest rate and labelled as an estimate with the rate's date.

## 5. People and debts

A person has a name, optional other spellings, and a running balance **per currency**.

When money goes out and the entry names a person, the app asks one question: **"هيرجعوا؟"** (will it come back?)

- **No:** a normal expense *for* that person.
- **Yes:** a debt (`given`).

When money comes in from a person, the user chooses between income, a repayment, and money they owe or are keeping. The last two are both `received`. If the person already owes the user, repayment is suggested first.

"Forgive" closes all or part of a balance. **No more can be forgiven than is owed,** so forgiving never turns a debt into its opposite. For every debt, the form shows the balance before and after saving. The person's page lists every entry, separated into debts and spending for them.

## 6. Categories

- A new user has no categories. They are created while logging, by typing a name.
- There are two levels: category and optional subcategory. Each is either for expenses or for income.
- The same name may exist under different parents, types and users.
- A category has one name, in whatever language the user typed. No translation is needed.
- An entry without a category is valid and appears in a "To sort" list that can be processed in bulk.
- A person is never a category. Medicine bought for a relative is `Health → Medicine`, **for:** that person.

**Rename** changes the name everywhere. **Archive** hides a category from new entries and keeps it in history. **Merge** moves all entries to another category, archives the old one and records where it went, so entries synced later from an offline device follow it. **Delete** is offered only if the category was never used.

## 7. Quick entry

The app opens on this screen. It offers three ways to log: shortcuts, a form with buttons, and a text box. The app remembers whether the form or the text box was used last.

### Shortcuts

A shortcut stores a label, amount, kind, wallet, category and person. One tap saves with today's date and shows Undo. A long press changes the amount first. The app offers to create a shortcut after the same item has been logged 3 times in 30 days. Pinned shortcuts come first. The others are ordered by how often they are used on that weekday and at that hour.

An Android home-screen widget shows the first four shortcuts and a button for a new entry. A tap opens the app, which saves and shows Undo.

### Form

The form is for choosing instead of typing:

1. Amount, with a number pad.
2. Kind: expense (selected first), income, transfer, debt or refund.
3. **Category: existing categories as single-choice buttons,** most used first. Choosing one shows its subcategories as a second row of buttons.
4. Wallet, also as buttons, with the default already selected.
5. Optional: person, date, note.

**"+ New"** at the end of the category buttons opens a text field. While the user types, similar existing categories appear, so the same category is not created twice. The new category is selected immediately.

The same buttons are used to fix a card from the text box. The text box never creates a category by itself.

### Text box

Each line becomes a card showing amount, kind, category, person, wallet and date. The user fixes cards if needed and saves them together. Either all cards are saved or none.

```
18/11
100 دخل مصروف
76 مواصلات
20 قهوة
```

How a line is read:

1. **Normalise.** Arabic digits become Western and `٫` becomes `.`. For matching only, diacritics and tatweel are removed, and `أ إ آ ا`, `ى ي` and `ة ه` are treated as equal. The original text is kept.
2. **Date.** A line holding only a date, with or without a word such as `نفقات`, sets the date for the lines below it. A date without a year means the most recent past one.
3. **Amount.** A number attached to `ج`, `جنيه`, `$` or `دولار` is preferred over a plain number.
4. **Kind.** `دخل` means income. Otherwise the line is an expense.
5. **Person.** Known people are matched, including after the prefix `ل` (for example `لأحمد`).
6. **The rest.** Category, subcategory and wallet are suggested from the remaining words.

Nothing is saved until the user has seen the cards. A card is **highlighted for checking**, and must be confirmed, if it has:

- no amount, more than one number, a number with a unit (`2 كيلو`), an unknown currency, or a currency that no wallet has;
- a date that does not exist, goes back in time, or is more than a month after the one above it, and a line with a word such as `امبارح`;
- words that were income before, without `دخل`;
- an entry that is already saved;
- words suggesting a refund, debt, repayment or transfer (`استرداد`, `مرتجع`, `سلف`, `تحويل`, `سحب`, `فلوس`), unless the line is about a fee (`رسوم`);
- an unusual amount: above 3 times or below a third of the typical amount for the same words, once there are 5 earlier uses. This catches 760 typed instead of 76.

**Typos in words:** if a word is unknown, the app looks for a known one that differs by one letter (two for words of 8 letters or more). Swapped neighbouring letters count as one difference. Words under 4 letters must match exactly, because short words are too easily confused. A corrected match is shown as "Did you mean مواصلات?" and is never applied silently. If nothing matches, the category stays empty and the entry can still be saved.

**Reliability must be measured, not assumed.** Before phase 2 ends, the reader is tested on the owner's real notes, locally. The target is that every wrong amount or date is highlighted, so none is saved unnoticed. If the target is missed, highlighting becomes stricter.

**First measurement (11 December 2026):** on 166 real lines under 46 dates, every amount and date was read correctly, and 13 lines were highlighted.

**Old notes:** a switch saves the cards as history without a wallet, so they count in reports and in no balance.

**Repeated words:** when the user gives a card a category, other cards with the same words and no category get it too.

### Learning

Suggestions come from the user's own past entries. For each word, the app counts which category, person and wallet were chosen, with recent entries weighing more. It fills a field only with at least 3 matching uses and 80% agreement. These limits are starting values, to be tuned by measurement. The app can show the reason: "You chose Food for this 5 times."

**Learning belongs to the account, not the device.** Entries and their original typed text are synced, and each device calculates the counts from them. Devices with the same entries and app version give the same suggestions, and a new device has learned everything after its first sync. Only the calculated counts are not synced, because they can always be rebuilt and syncing them could cause conflicts.

No LLM is used. If one is added later, it is off by default, receives only the text it must read, is called through the server so that no key is in the app, and never does calculations.

### Protection

- **Duplicates:** an entry with the same date, kind and amount, and the same category or text, triggers "Already logged. Add again?" It never blocks.
- **After midnight:** between 00:00 and 04:00, the app asks "today or yesterday?" once per session.
- **Drafts:** unsaved text survives closing the app.
- **Evening reminder:** one optional notification at a chosen time tells how much is logged, which usual items are missing, and which scheduled items wait. An item is usual if its category was used on at least 3 of the last 4 same weekdays. The text has no amounts, because others can see a locked phone. Android cannot look into the data at that moment, so the next 14 evenings are planned again whenever something changes.

## 8. Scheduling

A schedule has a name, kind (expense, income or transfer), expected amount, wallet, category, person, start date, repeat rule (every N days, weeks or months) and optional end date.

- The expected amount is fixed, the last real amount, or the average of the last three. The default is the average.
- A monthly item on day 29, 30 or 31 uses the last day of shorter months.
- When due, it appears on Home, on the entry screen and in the evening reminder. The user **confirms** the real amount, **postpones** or **skips**.
- Automatic saving is off by default and available only for fixed amounts. It happens the next time the app opens, with the due date as the entry date.
- Several missed dates are listed separately, never merged.
- Deleting a confirmed entry makes its date wait again. With automatic saving the date becomes skipped, otherwise the app would save the same entry again.
- Changing the repeat rule needs a start date after every date already confirmed or skipped, so paid bills are not asked for again.
- The app may notice similar entries at regular intervals and offer to schedule them.

## 9. Spending insight

This replaces V1's budget screen.

### Free to spend

```
In your wallets           5,000     all base-currency wallets
Not yours                  −300     total the user owes to people
Really yours              4,700
Bills left this month    −2,150     unpaid scheduled expenses up to the last day
Free to spend             2,550
```

Each month is separate: only bills due up to the last day of the current month are subtracted. Unconfirmed bills from earlier months are included too and marked as overdue, until they are confirmed or skipped.

In the last 7 days of the month, a small line appears under the total: "Next month's bills: about 1,900, first on the 3rd." It does not change the total.

Money owed *to* the user and foreign money are shown beside this and never added. Expected income is never added. Foreign-currency bills are listed separately.

### How long it lasts

Starting from "Really yours", the app goes forward day by day, subtracting everyday daily spending and each scheduled bill on its due date, until the money runs out. The result is shown in weeks, up to one year. Next month's bills are therefore counted here even though "Free to spend" leaves them out.

Everyday spending covers the last 56 days. Refunds are subtracted. It leaves out scheduled items and rare large entries, meaning those above the 95th percentile *and* above 5 times the median entry. With less than 56 days of history, it uses the days available. The figure stays hidden until there are 28 days of history with entries on at least 20 of them.

### Can I afford it?

The user types a price and sees what would remain free to spend this month and how many weeks the money would then last. The item can be saved to a wish list. No money is reserved.

### Heads-up

If a category's spending this month is more than twice its usual level by the same day of the month, the app says so once that month. "Usual" is the median of at least 3 earlier months. This can be turned off.

### Reports

- Income, spending and exchange gain per month
- Spending by category and subcategory, or person
- Foreign income in its own currency and in base currency
- Conversions: the rate received against the market rate, compared by destination wallet
- Price history of repeated items, such as a daily ride
- Unrecorded spending per month

## 10. Screens

The interface is in Arabic (right to left) and English, with Western digits. It keeps the look of V1: panels on a near-black page with darker tiles inside, centred titles, a filled button for what is chosen, green income and red expenses, and the gold logo. V1's seven colour themes each have a dark and a light version, chosen per device. Tests check that all text in them is readable.

The menu has V1's sections. On the phone, the ones used every day are also in a bar at the bottom, with Add in gold in the middle.

| Phone screen | Contents |
|---|---|
| **Home** (opens first, as in V1) | This month's income, expenses, net and free to spend, wallets, debts, spending by category, recent entries |
| **Add** | Due items, shortcuts, form or text box, today's entries |
| **History** | Entries by day, search, filters by type, category, wallet, currency and dates, edit, delete one or several with Undo |
| **Free to spend** | Section 9: the calculation, foreign money, how long it lasts, "Can I afford it?", heads-up |
| **Stats** | Totals, income and expenses by month, and one month's categories and people. A category opens its entries in History |
| **Settings** | Appearance, theme, language, main currency, categories, people, wallets, backup file. Later schedules, wish list and "To sort" |
| **Currency calculator** | Conversion at the latest rates, and how old they are |
| Entry details | All fields, grouped rows, change of kind |
| Transfer | Two wallets, two amounts if currencies differ, fee, calculated rate |
| Wallet | Balance, entries, "Correct balance" |
| Person | Balance, entries, "Forgive" |
| First setup | Language, base currency, wallets with real balances, optional import |

**Windows** uses the same code with a sidebar and wide layouts:

- Bulk entry by pasting lines into the text box, as on the phone. An editable table may come later
- Bulk changes of category, person or wallet
- A calendar of schedules

**Targets:** the entry screen is usable within 2 seconds of a cold start on the owner's phone, saving takes under 100 ms, and lists stay smooth with 20,000 entries.

## 11. Database

The same synced tables exist in SQLite (each device) and Postgres (Supabase).

### Columns on every synced table

| Column | Purpose |
|---|---|
| `id` (uuid) | Created on the device |
| `user_id` (uuid) | Server only. Set from the signed-in user, never from the request |
| `created_at` | Set by the device |
| `updated_at`, `server_seq` | Set by the server |
| `deleted_at` | Marks a deletion |

### Synced tables

| Table | Its own columns |
|---|---|
| `profiles` | `base_currency`, `language`, `reminder_time`, `heads_up_on`. One row per user |
| `wallets` | `name`, `type` (cash, card, bank, online), `currency`, `opening_minor`, `opening_date`, `opening_rate`, `is_default`, `sort_order`, `archived_at` |
| `categories` | `name`, `type` (expense, income), `parent_id`, `merged_into_id`, `archived_at` |
| `people` | `name`, `aliases`, `archived_at` |
| `entries` | See below |
| `shortcuts` | `label`, `kind`, `currency`, `amount_minor`, `wallet_id`, `category_id`, `person_id`, `is_pinned`, `sort_order` |
| `schedules` | `name`, `kind`, `currency`, `amount_minor`, `amount_mode` (fixed, last, average), `wallet_id`, `to_wallet_id`, `category_id`, `person_id`, `start_on`, `every_n`, `unit` (day, week, month), `end_on`, `auto_save` |
| `schedule_events` | `schedule_id`, `due_on`, `status` (confirmed, skipped, postponed), `postponed_to`, `entry_id`. Created only when the user or automatic saving acts |
| `wishes` | `name`, `price_minor`, `currency`, `done_at` |

### The `entries` table

| Column | Notes |
|---|---|
| `kind` | One of the kinds in section 3 |
| `occurred_on` | Date |
| `wallet_id` | Empty only for the two `forgiven` kinds and for report-only imports |
| `currency`, `amount_minor` | Above zero. The currency matches the wallet's |
| `to_wallet_id`, `to_currency`, `to_amount_minor` | Transfers only |
| `category_id`, `person_id` | Optional |
| `rate` | Base currency per 1 unit, as an exact decimal (`numeric` in Postgres, text in SQLite). For conversions, this is the market rate kept for comparison |
| `rate_source` | `user`, `market` or `estimate` |
| `base_minor`, `base_currency` | Fixed base value and its currency. Equals `amount_minor` for base currency |
| `note`, `raw_text` | The user's note, and the original typed line |
| `group_id` | Links grouped rows |
| `refund_of_id` | The original purchase, for a linked refund. Optional |
| `schedule_event_id` | Set if a schedule created the entry |
| `source` | `app`, `import`, or later `agent` |

### Other tables

| Table | Where | Purpose |
|---|---|---|
| `exchange_rates` (`rate_on`, `currency`, `per_usd`) | Device | Daily market rates, downloaded by each device |
| `members` (`email`, `user_id`, `is_owner`, `active`) | Server | Who may use the app |
| `applied_changes` (`user_id`, `change_id`, `applied_at`) | Server | Stops a repeated push from being applied twice. Kept 90 days |
| `app_config` | Server | Oldest version allowed to sync |
| `outbox`, `sync_state`, `drafts` | Device | Waiting changes, last sync position, unsaved text |

### Constraints

- References between tables use (`user_id`, `id`) on the server, so a row can never point to another user's data. SQLite has no such references, because sync can bring a row before the one it points to. The actions check them instead.
- Category names are **not** unique in the database. Two offline devices may create the same name, and rejecting one would break sync. The app prevents duplicates on one device and offers a merge when sync brings one.
- If sync produces two default wallets, the most recently updated one wins.
- `entries` is indexed by (`user_id`, `occurred_on`), and every synced table by (`user_id`, `server_seq`).

## 12. Sync

Each device, phone or PC, has the user's full data in its own SQLite file. Screens read only from SQLite, so the PC works offline exactly as the phone does.

**Saving:** the row and an `outbox` item with a unique `change_id` are written in one SQLite transaction. All rows of one group are in the same outbox item. One item is never split, so an import is one large push. The server function may run for 60 seconds for this.

**Pushing:** the device sends a batch of changes, in order, to one server function. In one transaction, the function:

1. Locks this user's sync, so `server_seq` values become visible in order and no device can skip a row.
2. Ignores any `change_id` it has already applied.
3. Writes **only the columns that were sent**, so an older app cannot erase newer fields.
4. Sets `updated_at` and `server_seq`, and returns the saved rows.

**Pulling:** the device asks for rows with `server_seq` above its last position, in pages of 500. It stores the rows and the new position in one transaction. A row with a waiting local change is not overwritten.

**Conflicts:**

- **Two edits to one row:** the last to reach the server wins.
- **Edit against delete:** delete wins. Undoing a delete is a separate `restore` change.
- **The same bill confirmed on two devices:** the event id is made from the schedule id and due date (UUID v5), and the entry id from the event id. Both devices therefore produce the same entry, not two.

**When it runs:** when the app opens, a few seconds after a save, every 5 minutes while it is open, and on request. Failures are retried with growing delays. Settings shows the last sync time and the number of waiting changes. A change that the server rejects stays visible with its reason and does not block unrelated changes. The user can send it again or give it up, and the device then takes the server's version.

**Versions:** while older apps are supported, server changes only add things. Below the oldest supported version, the app keeps working locally, stops syncing and asks for an update.

## 13. Accounts and security

- **Sign-in** is with Google only. Android uses the native flow. Windows opens the browser and returns to the app at `http://localhost:43110/` (OAuth with PKCE).
- **Before the first sign-in,** the app can be used locally. Signing in uploads that data. If the account already has data, the app explains this and asks before combining them.
- **After sign-in,** the app opens offline. An expired session pauses sync and never blocks the app.
- **Local files:** each account has its own database file. Signing out warns about unsynced changes, then removes the file.
- **Invite only:** row-level security on every user table requires that the row belongs to the signed-in user *and* that the user is an active member. Someone who is not invited may be able to sign in, but can read and write nothing.
- **Keys:** the app holds only Supabase's public key. The service key and database password exist only as GitHub secrets in the backups repo.
- **Device:** login tokens go in the system's secure storage. On Android, Settings can turn on a lock: the app then asks for the fingerprint, or the phone's own PIN, pattern or password, when it opens and when it comes back after a minute in the background. Shorter trips, such as choosing a file or signing in, do not lock it. The setting belongs to the device and is not synced. Android's automatic backup is turned off, so an old database cannot be restored over a synced one. The local database is not encrypted in V2.0.
- **Privacy:** the server's owner can technically read users' data. Friends must be told before joining. Users can export everything and delete their account. Deleted data remains in encrypted backups until they expire.
- **Signing key:** the Android signing key is kept outside the repo in two safe places. Without it, updates cannot be installed over the app.

## 14. Import, export and backup

### Full backup file

This is one JSON file with a format version, the source account's id and all synced tables. Money stays in whole minor units. The file is not encrypted, and the app says so when exporting.

**Import** shows a preview (new, already present, invalid) before writing, then writes everything or nothing. If any row is invalid, nothing is written.

- **A new device that was not set up:** everything is restored as it was, including settings.
- **Same account:** ids are kept. Existing rows are skipped, and deleted rows stay deleted.
- **Another account:** each new id is made from the target account and the old id (UUID v5), and all references follow. Importing the file again creates nothing new.

### CSV

CSV is for export only, in UTF-8 with a byte order mark so Excel shows Arabic correctly. Text starting with `=`, `+`, `-` or `@` is escaped so a spreadsheet cannot run it as a formula.

### V1 data and phone notes

- A separate tool reads the V1 database and writes a full backup file, so there is only one import path to test. New ids come from V1 ids, so it can be repeated safely.
- V1 categories are mapped through a list that the user edits. Income in V1's "Refund" category becomes `refund`. Opening card balances that were logged as income are marked and left out.
- Phone notes are pasted into the text box in **report-only** mode.
- Report-only entries have no wallet. They count in reports, but not in wallet balances, people's balances or currency cost.
- For old foreign income, the original amount may be added. The EGP actually received becomes the base value.
- The real source files stay outside the repo.

### Server backup

Supabase's Postgres is the **live** database that devices sync with. The backup is an **old copy** of it for disasters, and nothing in the app reads it. GitHub cannot replace Postgres: it has no per-user access rules, no safe way for several devices to write at once, and it keeps deleted data in its history.

One backup covers the whole server: all users' data, accounts and members. It is not a per-user backup. For that, each user exports a file from the app.

The private repo `dwaneeq-backups` runs GitHub Actions, scheduled away from the start of the hour, when delays are more likely.

| When | Job |
|---|---|
| Daily | Make one small request, so Supabase sees activity and does not pause the project |
| Weekly | Dump the database, encrypt it with a public key (`age`) and save it as a release of that repo |

This repo stays private although its files are encrypted. Otherwise anyone could keep a copy and open it if the key ever leaked. The decryption key is never on GitHub and is kept in two safe places. Backups older than 12 months are deleted. They are never in git history. Restoring into an empty project, including each user getting their own data after signing in, is tested before friends join, and every 6 months after that. GitHub's failure emails must be on.

## 15. Code structure

| Part | Choice |
|---|---|
| App | Flutter, for Android and Windows |
| Local database | SQLite through Drift, with tested migrations |
| State | Riverpod |
| Server | Supabase: Postgres and Auth, with SQL migrations in the repo |
| Charts, notifications, widget | Chosen in the phase that needs them, after checking that the package is maintained |

```
dwaneeq-app/
  docs/SPEC.md
  lib/
    features/    one folder per screen area
    l10n/        Arabic and English text
  packages/
    dwaneeq_core/      plain Dart, no Flutter
      domain/    money, entries, balances, currency cost, schedules, insight
      parsing/   text lines, learning
      actions/   add entry, transfer, confirm bill, correct balance...
      data/      SQLite, sync, import/export
  supabase/      migrations and database tests
  tool/          safety checks (the V1 importer is in packages/dwaneeq_core/tool)
  test/
```

Three rules prevent V1's main structural problem, where screens, calculations and queries were mixed:

1. `dwaneeq_core` never imports Flutter. `domain` and `parsing` also never import the database.
2. Screens never run SQL.
3. Every change to data goes through `actions`, which checks the rules in sections 2 to 6. Screens, the importer and any future agent use the same actions.

### Repos and licence

| Repo | Visibility | Contents |
|---|---|---|
| `dwaneeq-app` | Public | Code, this spec, releases |
| `dwaneeq-backups` | Private, always | Encrypted backups |
| `Dwaneeq` (V1) | Public | Archived when V2 replaces it |

Because the code is public:

- Databases, exports, notes, signing keys and settings files with keys are ignored by git from the first commit.
- An automatic check blocks secrets and database files, both before a commit and on GitHub.
- The Supabase public key is expected to be known by anyone. The access rules protect the data, and their tests must pass before real data is uploaded.
- Signing keys are available only to the job that publishes a version, never to pull requests.

**Licence:** GPL-3.0 (version 3 only). Anyone who distributes the app or a changed version must offer its source code under the same licence. Packages must have a compatible licence, which is checked before adding one. Outside contributions are not accepted until there is an agreement that lets the owner change the licence later. The name and icon are not covered by the code's licence.

### Future access for AI agents (MCP)

This is not in V2.0, but the structure must allow it without changing the core.

- **First option, on the PC:** a small local MCP server in Dart that uses `dwaneeq_core` and the PC's SQLite file. It works offline, and its changes sync like any other.
- **Later option, online:** an MCP server on Supabase for agents that are not on the PC. It writes through the same sync function as a device. It needs its own sign-in and a server version of the balance calculations, so it is more work.

Rules for either option:

- Access is off by default, read-only at first, and can be withdrawn at any time.
- An agent proposes entries, and the user confirms them in the app before they count. Entries are marked `source = agent`.
- An agent can never delete, export everything or change settings.
- The app warns that whatever an agent reads is sent to that agent's AI provider.

### Releases and updates

The apps are not in a store. Each version is on the Releases page of the public `dwaneeq-app` repo.

**Publishing:** pushing a version tag starts a GitHub Action that runs all tests, builds and signs the Android APK, and builds the Windows installer (`Dwaneeq-x.y.z-setup.exe`) and a portable zip file. It adds `SHA256SUMS`, with the SHA-256 of each file. The release is a draft until the owner publishes it. The Action stops if the build number (after the `+` in `pubspec.yaml`) did not go up, because Android refuses such an update.

**Installing on Windows:** the installer is made with Inno Setup (`windows/installer/dwaneeq.iss`). It installs for the current user only, in `%LOCALAPPDATA%\Programs\Dwaneeq`, so it never asks for an administrator. Its fixed AppId lets a newer installer replace the installed version. The data is not in that folder, so installing, updating and uninstalling leave it alone.

**Updating:**

1. The app asks GitHub for the newest published release when it opens, or on request.
2. If there is a newer one, Home and Settings show "Update to version x.y.z".
3. The app takes the file for its device from that release (the APK, or the Windows installer), and only from `github.com/<owner>/dwaneeq-app/releases/download/`. Downloads follow redirects only to GitHub's own sites, over HTTPS.
4. It downloads the file, and refuses it if its size or SHA-256 differs from the release's `SHA256SUMS`.
5. **Windows** asks first, because the app closes: "Dwaneeq will close, install the new version and open again." The installer then runs silently, and opens the new version.
6. **Android** hands the APK to the system's installer, which shows its own Install screen. The first time, Android asks the user to allow Dwaneeq to install apps. Android accepts the update only if it is signed with the same key.
7. If anything fails, the app says so and offers the Releases page instead.
8. Before changing the local database's structure, the new version makes a copy of it. If the change fails, the copy is restored and the error is shown.

The checksum protects against a broken or changed download, but it comes from the same release as the file. Someone who took over the GitHub account could replace both. On Android the signing key still protects against that; on Windows it does not, because the app has no paid certificate.

Updates are never forced. An app older than the oldest supported version keeps working offline and only stops syncing. Windows may show a SmartScreen warning when the installer is first run by hand, because it is not signed. Updates the app installs itself do not show it.

The Android signing key is a GitHub secret in `dwaneeq-app` and in two safe places outside GitHub. On the owner's PC its passwords are in `android/key.properties`, which git ignores.

## 16. Tests

Every push runs formatting, analysis and all tests.

### V1 bugs that must not return

| V1 bug | V2 test |
|---|---|
| Past totals changed with today's rate | Adding a new rate leaves all fixed base values unchanged |
| A missing rate counted as 1 | A foreign entry uses a saved rate, or asks for one if there is none |
| An expense was saved under an income category | Changing the kind clears the category |
| A repeated category name crashed the app | The same name works for another type, parent and user |
| Deleting a category orphaned its entries | Used categories can only be archived or merged |
| Passwords with capitals locked users out | Not applicable, because sign-in is with Google |
| An old database stopped working after an update | Every old schema version migrates with its data intact |
| History filters failed with only one date | Filters work with "from" only, "to" only, both and neither |

### Other tests

- **Accounting:** for random sequences of entries, everything the user owns must equal opening balances plus income, upward corrections and exchange gains, minus spending. Transfers and debts add nothing. The worked examples in this file are tests too.
- **Sync:** two simulated devices go through random edits, deletes, lost replies, repeated pushes and offline periods. They must end with identical data and no lost or doubled entries.
- **Security:** a second user, a non-member and a signed-out client can read and write none of the first user's data.
- **Updates:** only a higher version is offered, and a failed database change restores the copy.
- **Text reading:** the repo contains invented examples only, including typos and unusual amounts. Real notes are measured locally and never committed.
- **Suggestions:** learn from the older 70% of entries and predict the newer 30%. Report how many fields were filled and how many were right.
- **Import:** export, import into another account and compare. Import the same file twice. Import a damaged file.

## 17. Build phases

Each phase ends with something that can be checked. The next one starts only when the exit check passes.

| Phase | Build | Exit check |
|---|---|---|
| **0. Setup** | Public repo with its safety checks, Flutter project, automatic tests, signing key | An empty app installs on the phone and opens on Windows |
| **1. Core** | `domain`, SQLite, backup file format, V1 importer | V1 data imports, and monthly totals match V1 apart from the listed exclusions |
| **2. Phone, offline** | First setup, Add, Home, History, wallets, transfers, automatic rates, reports, people, categories, schedules, reminder, import/export | **The owner stops using phone notes for 2 weeks** |
| **3. Sync** | Supabase, Google sign-in, sync, encrypted backups, update check | All sync and security tests pass, and a backup is restored successfully |
| **4. Windows** | Wide layout, bulk changes, schedule calendar, installer and self-update | A month is reviewed and corrected on the desktop, and the changes appear on the phone |
| **5. Insight** | More reports (subcategories, conversions, price history), shortcut and schedule suggestions, home-screen widget | Figures match hand-checked examples |
| **6. Friends** | Invitations, privacy note, account deletion | After 2–4 weeks of the owner's use without lost or doubled entries, 2–3 friends join |

Until phase 3, the phone holds the only copy of new data. The app therefore reminds the user to export a backup file every week during phase 2.

## 18. Risks

Free-plan facts were checked on 11 December 2026 and can change.

| Risk | Response |
|---|---|
| Sync loses or doubles entries | The rules in section 12, simulated-device tests, backups, and a trial by the owner alone |
| Supabase pauses free projects after 1 week of inactivity | Daily request and daily use. If it still pauses, devices keep working and the project can be restored |
| Supabase's free plan has no automatic backups | Weekly encrypted dump, plus a full copy on every device |
| Supabase's free plan is limited to 500 MB | Expected use is a few MB per user per year |
| GitHub disables scheduled jobs in public repos after 60 days without activity, and can delay or drop runs | Both jobs are in the private `dwaneeq-backups` repo |
| The rate service changes or stops | Only one function reads it. Saved rates stay usable, and a rate can always be typed |
| Android's developer verification is planned to expand worldwide in 2027 | Before phase 6, check the announced free account for limited distribution (up to 20 devices) |
| Google Play needs 12 testers for 14 days, and probably a registration fee | Not needed for V2.0 |
| Private data or a key is committed to the public repo | Ignore rules, automatic checks, invented test data. A leaked key is replaced at once, because git history keeps it |
| The project grows too large to finish | Phase 2 alone already replaces phone notes |

## 19. Decisions

No questions are open.

Agreed so far:

- Licence: GPL-3.0
- App ID: `app.dwaneeq`. It must not change once real data is kept in the installed app, because Android treats a different ID as a different app
- New public repo for code and releases, a private one for backups, and V1 kept separately
- Flutter for Android and Windows
- SQLite on each device, synced with Supabase
- Google sign-in only, invite only
- Foreign income fixed at the rate of the day it was received, with exchange gain shown separately
- Blank categories with one level of subcategories
- No budgets; "Free to spend" instead
- Statistics on the device instead of an LLM
- V1 history used for reports only
- Three ways to log: shortcuts, form with buttons, text box
- A lower corrected balance counts as "Unrecorded" spending
- Refunds are their own kind and reduce spending
- "Free to spend" subtracts the current month's bills only, with a reminder near the month's end
- If one device edits an entry and another deletes it, delete wins
- Western digits in the Arabic interface
- The local database is not encrypted
