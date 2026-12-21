<p align="center">
  <img src="assets/logo.png" alt="Dwaneeq logo" width="120">
</p>

<h1 align="center">Dwaneeq</h1>

<p align="center">
  A personal finance app for irregular income, many small daily purchases,<br>
  and money spread over several wallets and currencies.
</p>

<p align="center">
  <a href="https://github.com/zashraf-io/Dwaneeq-app/releases/latest"><img alt="Latest release" src="https://img.shields.io/github/v/release/zashraf-io/Dwaneeq-app?label=download"></a>
  <img alt="Android and Windows" src="https://img.shields.io/badge/platforms-Android%20%7C%20Windows-informational">
  <img alt="Arabic and English" src="https://img.shields.io/badge/languages-Arabic%20%7C%20English-informational">
  <a href="LICENSE"><img alt="Licence: GPL-3.0" src="https://img.shields.io/badge/licence-GPL--3.0-blue"></a>
</p>

<p align="center">
  <img src="docs/screenshots/phone-home.png" alt="Home" width="200">
  <img src="docs/screenshots/phone-add.png" alt="Adding a transaction" width="200">
  <img src="docs/screenshots/phone-free-to-spend.png" alt="Free to spend" width="200">
  <img src="docs/screenshots/phone-home-ar.png" alt="Home in Arabic" width="200">
</p>

---

## Why Dwaneeq

Most finance apps expect one salary, one bank card and a few big purchases. Real life is often different: income arrives in parts and in different currencies, and the day is full of small purchases that end up in a notes app.

Dwaneeq is built for exactly that:

- **Log in one tap.** A usual purchase is one tap on a shortcut. Anything else is a short form, or one typed line.
- **Type a whole day at once.** Write or paste your notes, and each line becomes a transaction you check before saving.
- **Know what is really yours.** See how much is free to spend after debts and bills, and how long your money will last.
- **Keep the real exchange rate.** Every conversion keeps the rate you actually got, so past months never change.
- **Works offline.** Each device keeps all of your data and syncs when it is online.

## Screenshots

| Home | Add | Notes | History |
|:---:|:---:|:---:|:---:|
| <img src="docs/screenshots/phone-home.png" width="190"> | <img src="docs/screenshots/phone-add.png" width="190"> | <img src="docs/screenshots/phone-notes.png" width="190"> | <img src="docs/screenshots/phone-history.png" width="190"> |
| **Free to spend** | **Stats** | **Currency calculator** | **Settings** |
| <img src="docs/screenshots/phone-free-to-spend.png" width="190"> | <img src="docs/screenshots/phone-stats.png" width="190"> | <img src="docs/screenshots/phone-calculator.png" width="190"> | <img src="docs/screenshots/phone-settings.png" width="190"> |

**On Windows**, the same app uses wide layouts with a sidebar:

<p align="center">
  <img src="docs/screenshots/desktop-home.png" alt="Home on Windows" width="800">
</p>

<p align="center">
  <img src="docs/screenshots/desktop-history.png" alt="History on Windows" width="49%">
  <img src="docs/screenshots/desktop-stats.png" alt="Stats on Windows" width="49%">
</p>

<sub>All screenshots show invented demo data.</sub>

## Features

### Quick entry
- **Three ways to log:** shortcuts, a form made of buttons, or a text box. The app remembers which one you used last.
- **Shortcuts.** One tap saves a usual purchase for today, with Undo. Hold a shortcut to change its amount first.
  - The app offers to make one after you log the same item 3 times in 30 days.
  - Pinned shortcuts come first. The others are ordered by how often you use them on that weekday and at that hour.
- **The form.** You choose instead of typing: amount, kind, category, wallet, and optionally a person, date and note.
  - Categories are buttons, most used first. Choosing one shows its subcategories.
  - "+ New" creates a category and shows similar ones while you type, so nothing is created twice.
- **The text box.** Write one transaction per line: an amount, then what it was for. A line with only a date applies to the lines below it.
  ```
  23/11
  60 transport
  520 groceries
  310 going out
  150 health
  ```
  - Each line becomes a card with its amount, kind, category, wallet and date. You fix anything that is wrong, then save them all together, or nothing.
  - It reads Arabic and English, Arabic and Western digits, and currency words and symbols.
  - Paste several days of old notes at once, or import them only for reports without touching wallet balances.
  - A line that mentions a fee or commission (`رسوم`, `عمولة`, `fee`, `commission`) goes to the built-in **Transfer fees** category when nothing else fits.
- **Learning from you.** The app suggests the category, person and wallet you usually choose for the same words, and tells you why. It only fills a field when you have chosen the same thing often enough.
- **An Android home-screen widget** with your first four shortcuts and a button for a new transaction.

### Protection from mistakes
- **Duplicates:** "Already logged. Add again?" when a transaction looks like one you already saved.
- **After midnight:** between 00:00 and 04:00, the app asks once whether you mean today or yesterday.
- **Drafts:** text you have not saved yet survives closing the app.
- **Undo** after saving, and after deleting one or several transactions.
- **Warnings** when a wallet would go below zero, or when a refund is larger than the purchase.

### Wallets and transactions
- **Wallets** for cash, cards, bank accounts and online wallets, each in one currency, with an opening balance. The app never asks for card numbers.
- **Kinds of transaction:** expense, income, transfer, debt and refund.
- **Transfers with a fee:** withdrawing 200 with a fee of 5 records both, as one transaction. The fee is put in the built-in **Transfer fees** category.
- **Shared payments:** pay for a group, and only your share counts as your spending. The rest becomes what others owe you.
- **Refunds** lower that category's spending instead of counting as income. They can be linked to the original purchase.
- **Correct balance:** type a wallet's real balance, and the app records the difference.
- **Archive** a wallet you no longer use, and choose your default wallet.

### People and debts
- Lend, borrow, pay for someone, or keep money for them, with a running balance per person and per currency.
- One question when money goes to a person: **will it come back?** If not, it is spending for them. If yes, it is a debt.
- Repayments are suggested first when the person already owes you.
- **Forgive** all or part of a debt, but never more than is owed.
- Each person's page lists the debts and the spending for them separately.

### Categories
- No list to set up first: categories are created while you log, in any language.
- Two levels, category and subcategory, for expenses or for income.
- **Rename, archive, merge** or delete categories. Merged ones keep working on devices that were offline.
- Transactions without a category wait in a **To sort** list, which you can sort many at a time.
- **Transfer fees** is a built-in category. It is made for you, in your language, and it is not offered when you add a transaction. You find it in History and Stats, and you cannot rename, merge or delete it. The first time it is made, old fees without a category are moved into it, once.

### Currencies
- **EGP, USD, SAR, AED, EUR, GBP and KWD.** You choose your main currency at setup.
- **Daily market rates**, the same on every device, also for past dates.
- Each transaction keeps its rate, so reports never change after the fact. An estimated rate is replaced **once** when the real rate for that day arrives.
- **Conversions** store both amounts, the rate you got, and the market rate beside it.
- **Exchange gains and losses**, worked out from what your foreign money actually cost you.
- **A currency calculator** at the latest rates, showing how old they are.

### Free to spend
- What is in your wallets, minus what you owe and this month's bills still to pay. Overdue bills are included and marked.
- In the last week of the month, a note about next month's bills.
- Foreign money and what others owe you are shown beside it, never added to it.
- **How long will it last?** Your money, day by day, against your usual spending and your coming bills.
- **Can I afford it?** Type a price and see what would be left and how long it would last.
- **A wish list** of things you want, compared with your free money.
- **A heads-up** when a category's spending this month is much higher than usual. It can be turned off.

### Bills and repeating transactions
- **Schedules** for bills, income and transfers that repeat every few days, weeks or months.
- The amount can be fixed, the last one, or the average of the last three.
- Due items wait on Home and on the Add screen: **confirm** the real amount, **postpone** or **skip**.
- Optional automatic saving for fixed amounts.
- **A calendar** of what is due.
- **An evening reminder** at the time you choose, with what is missing and what is due. It shows no amounts, because others can see a locked phone. Folded, it is one short line. Opened, it shows one fact per line.

### History and reports
- **History** by day, with search and filters by type, category, **subcategory**, wallet, currency and dates. The category list shows only what fits the type you chose: income categories for Income, expense categories for Expense.
- Edit any transaction, or select several to delete or to change their category, person or wallet at once.
- **Stats:** totals, and income and spending by month. Tap a month, or choose **This month**, **Last month**, **This year** or your own **From** and **To** dates. The tiles and the pie below follow those dates.
  - **The pie** shows where the money went, or where the income came from. A category opens its transactions in History.
  - **Show subcategories** splits each category into shades of its own colour, so Transport in red has its subcategories in lighter and darker reds.
  - Spending per person is listed for the same dates.
- **More reports:**
  - foreign income in its own currency;
  - your conversion rates against the market;
  - how the price of repeated items changed;
  - unrecorded spending per month.

### On Windows
- Every feature of the phone, in wide layouts with a sidebar.
- Comfortable for reviewing and correcting a whole month: paste many lines into the text box, or change many transactions at once.

### Your data
- **A full backup file** to save and restore at any time. Restoring shows a preview first, then writes everything or nothing. It also moves data to another account without making copies twice.
- **CSV export** for spreadsheets, which opens with correct Arabic text in Excel.
- **Sync** between your phone and computer with a Google account, for invited users.
  - A saved change is sent after about a second, and an open app checks for news every minute.
  - **On Android, sync also runs in the background.** Changes made offline are sent when the phone is back online, even with the app closed or the phone locked. Android decides the exact time, usually within about 15 minutes.
- **Delete your account** and its data from the server at any time.

### Comfort and safety
- **Arabic** (right to left) and **English**.
- **Seven colour themes**, each with a dark and a light version, chosen per device.
- **A fingerprint lock** on Android, with the phone's PIN as a fallback.
- **Updates that install themselves.**

## Download

Get the newest version from the **[Releases page](https://github.com/zashraf-io/Dwaneeq-app/releases/latest)**.

| Platform | File | Notes |
|---|---|---|
| **Android** 7 or newer | `Dwaneeq-x.y.z.apk` | Allow your browser or file manager to install apps when Android asks. |
| **Windows** 10 or 11 (64-bit) | `Dwaneeq-x.y.z-setup.exe` | Installs for your user only, in a folder you choose. No administrator is needed. |
| **Windows**, without installing | `Dwaneeq-x.y.z-windows.zip` | Unzip and run `dwaneeq.exe`. This copy does not update itself. |

The Windows installer is not signed with a paid certificate, so Windows may show *"Windows protected your PC"* the first time. Choose **More info → Run anyway**.

### Updates

After you install it once, Dwaneeq checks for new versions itself. When one is available, it shows **"Update to version x.y.z"**:

- **On Windows**, it asks first, then closes, installs the new version and opens again.
- **On Android**, it downloads the update and Android shows its own **Install** screen.

Every download is checked against the release's `SHA256SUMS` file before it is installed. Android also accepts an update only if it is signed with the same key as the installed app.

## Your data and privacy

- **Your data lives on your devices.** The app works fully without an account or an internet connection.
- **Syncing is optional and by invitation.** Signing in with Google lets your phone and computer share the same data through the Dwaneeq server. The server's owner invites each user.
- **Other users cannot read your data.** The server's owner technically could, because it is not encrypted on the server. Anyone invited is told this first.
- **No ads, no tracking.** The app contacts only:
  - the Dwaneeq server, if you sign in;
  - a public exchange-rate service, which receives only a date;
  - GitHub, to check for a new version.

Background sync on Android talks to the Dwaneeq server only, and only if you are signed in.
- **You stay in control.** You can save a copy of everything, or delete your account, at any time.

## Built with

| Part | Choice |
|---|---|
| App | [Flutter](https://flutter.dev), one code base for Android and Windows |
| Local storage | SQLite through [Drift](https://drift.simonbinder.eu) |
| Sync and sign-in | [Supabase](https://supabase.com) (PostgreSQL) with Google sign-in |
| Exchange rates | The free [currency-api](https://github.com/fawazahmed0/exchange-api) |
| Windows installer | [Inno Setup](https://jrsoftware.org/isinfo.php) |

## Project layout

```
lib/                    The app: screens, settings and device features
packages/dwaneeq_core/  The rules, the database and sync, with no Flutter in them
supabase/               The server's SQL and its tests
android/  windows/      Platform code, and the Windows installer
docs/SPEC.md            The full design: rules, screens, sync and security
docs/screenshots/       The pictures above
```

The complete design, including how balances, currencies and sync work, is in **[docs/SPEC.md](docs/SPEC.md)**.

## Building from source

You need [Flutter](https://docs.flutter.dev/get-started/install) (stable channel), plus the Android SDK for Android, or Visual Studio with the C++ desktop tools for Windows.

```
flutter pub get
flutter run
```

The app works fully offline without signing in. Syncing works only for people invited to the Dwaneeq server. To sync through a server of your own, see the server sections of [docs/SPEC.md](docs/SPEC.md).

The Android build uses **Gradle 9.5.0** with **Android Gradle Plugin 8.13.2**. Do not move to a newer Gradle yet: plugin versions 8.x do not work with Gradle 9.6 or newer, and plugin version 9 needs a newer Flutter than 3.38.4.

## Licence

Copyright © 2026 Ziad Ashraf Mostafa

Dwaneeq is free software under the [GNU General Public License](LICENSE), version 3 only. It comes with no warranty. The name "Dwaneeq" and its logo are not covered by this licence.
