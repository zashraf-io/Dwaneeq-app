// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'texts.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class TextsEn extends Texts {
  TextsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Dwaneeq';

  @override
  String get add => 'Add';

  @override
  String get home => 'Home';

  @override
  String get history => 'History';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get undo => 'Undo';

  @override
  String get saved => 'Saved';

  @override
  String get deleted => 'Deleted';

  @override
  String get newItem => 'New';

  @override
  String get none => 'None';

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get otherDay => 'Other day';

  @override
  String get amount => 'Amount';

  @override
  String get note => 'Note';

  @override
  String get category => 'Category';

  @override
  String get subcategory => 'Subcategory';

  @override
  String get wallet => 'Wallet';

  @override
  String get person => 'Person';

  @override
  String get date => 'Date';

  @override
  String get expense => 'Expense';

  @override
  String get income => 'Income';

  @override
  String get transfer => 'Transfer';

  @override
  String get debt => 'Debt';

  @override
  String get refund => 'Refund';

  @override
  String get refundHelp =>
      'Money back for something you bought. It lowers your spending.';

  @override
  String get fromWallet => 'From';

  @override
  String get toWallet => 'To';

  @override
  String get arrivedAmount => 'Amount that arrived';

  @override
  String get fee => 'Fee (optional)';

  @override
  String get feeNote => 'Fee';

  @override
  String rate(String from, String to) {
    return '1 $from in $to';
  }

  @override
  String get given => 'I gave';

  @override
  String get received => 'I received';

  @override
  String get forgivenByMe => 'I forgave';

  @override
  String get forgivenToMe => 'They forgave me';

  @override
  String get givenHelp => 'You lent, or paid back what you owed.';

  @override
  String get receivedHelp => 'You borrowed, or were paid back.';

  @override
  String get forgivenByMeHelp =>
      'They will not pay it back. It counts as spending.';

  @override
  String get forgivenToMeHelp =>
      'You will not pay it back. It counts as income.';

  @override
  String get currency => 'Currency';

  @override
  String get willItReturn => 'Will it come back?';

  @override
  String get returnsNone => 'No, it is for them';

  @override
  String get returnsAll => 'Yes, all of it';

  @override
  String get returnsPart => 'Yes, their part';

  @override
  String get myPart => 'My part';

  @override
  String get addPerson => 'For someone';

  @override
  String get newCategory => 'New category';

  @override
  String get newSubcategory => 'New subcategory';

  @override
  String get newPerson => 'New person';

  @override
  String get name => 'Name';

  @override
  String get alreadyThere => 'Already there:';

  @override
  String get create => 'Create';

  @override
  String get duplicateTitle => 'Already logged';

  @override
  String get duplicateText =>
      'The same amount is already saved for this day. Add it again?';

  @override
  String get addAgain => 'Add again';

  @override
  String get todaysEntries => 'Logged today';

  @override
  String get nothingToday => 'Nothing logged today yet';

  @override
  String get nothingYet =>
      'Nothing here yet. Your entries will appear here by day.';

  @override
  String get search => 'Search notes, categories, people';

  @override
  String get noResults => 'Nothing matches';

  @override
  String get edit => 'Edit';

  @override
  String get cannotEdit => 'This group can only be deleted here.';

  @override
  String get unsorted => 'No category';

  @override
  String get unrecorded => 'Unrecorded';

  @override
  String get correction => 'Balance correction';

  @override
  String get onlyInReports => 'Old history, not in any wallet';

  @override
  String ofWhichMine(String amount) {
    return '$amount of it is mine';
  }

  @override
  String withFee(String amount) {
    return 'fee $amount';
  }

  @override
  String get inWallets => 'In your wallets';

  @override
  String get notYours => 'Not yours';

  @override
  String get reallyYours => 'Really yours';

  @override
  String get wallets => 'Wallets';

  @override
  String get addWallet => 'Add wallet';

  @override
  String get defaultWallet => 'Default';

  @override
  String get makeDefault => 'Make default';

  @override
  String get correctBalance => 'Correct balance';

  @override
  String get realBalance => 'What is really in it now';

  @override
  String willRecordDown(String amount) {
    return '$amount will be saved as unrecorded spending.';
  }

  @override
  String willRecordUp(String amount) {
    return '$amount will be added as a correction. It is not income.';
  }

  @override
  String get debts => 'People';

  @override
  String get owesYou => 'owes you';

  @override
  String get youOwe => 'you owe';

  @override
  String get thisMonth => 'This month';

  @override
  String get spending => 'Spending';

  @override
  String get walletName => 'Wallet name';

  @override
  String get walletType => 'Type';

  @override
  String get typeCash => 'Cash';

  @override
  String get typeCard => 'Card';

  @override
  String get typeBank => 'Bank';

  @override
  String get typeOnline => 'Online';

  @override
  String get openingBalance => 'What is in it now';

  @override
  String get welcome => 'Where is your money?';

  @override
  String get welcomeText =>
      'Add each place that holds your money, with what is in it now. You can add more later.';

  @override
  String get mainCurrency => 'Main currency';

  @override
  String get mainCurrencyHelp =>
      'Reports use it. It cannot be changed after the first entry.';

  @override
  String get cashName => 'Cash';

  @override
  String get start => 'Start';

  @override
  String get language => 'Language';

  @override
  String get remove => 'Remove';

  @override
  String get problemAmount => 'Enter an amount above zero';

  @override
  String get problemNumber => 'Enter a number';

  @override
  String get problemArrived => 'Enter the amount that arrived';

  @override
  String get problemRate =>
      'No rate is saved yet. Connect to the internet or type it.';

  @override
  String get problemPerson => 'Choose a person';

  @override
  String get problemWallet => 'Choose a wallet';

  @override
  String get problemToWallet => 'Choose where it went';

  @override
  String get problemPart => 'Your part must be less than the total';

  @override
  String get problemName => 'Enter a name';

  @override
  String get problemNameTaken => 'This name is already used';

  @override
  String get problemFuture => 'The date is in the future';

  @override
  String get problemOther => 'Not saved. Check the values and try again.';

  @override
  String get openFailed => 'Your data could not be opened';

  @override
  String get openFailedText =>
      'Nothing was deleted. Do not uninstall the app, because that would remove your data.';

  @override
  String get openTooNew =>
      'Your data was saved by a newer version. Update the app.';

  @override
  String get addTitle => 'Add Transaction';

  @override
  String get homeTitle => 'Home';

  @override
  String get menu => 'Menu';

  @override
  String get stats => 'Stats';

  @override
  String get statsTitle => 'Your statistics!';

  @override
  String get plan => 'Free to spend';

  @override
  String get settings => 'Settings';

  @override
  String get calculator => 'Currency calculator';

  @override
  String get clear => 'Clear';

  @override
  String get close => 'Close';

  @override
  String get monthBalance => 'Your balance for this month';

  @override
  String get net => 'Net';

  @override
  String get remaining => 'Free to spend';

  @override
  String get monthCategories => 'Where the money went';

  @override
  String get rangeSpendingTitle => 'Where the money went';

  @override
  String get rangeIncomeTitle => 'Where the income came from';

  @override
  String get noIncomeYet => 'No income in these dates';

  @override
  String get lastMonth => 'Last month';

  @override
  String get thisYear => 'This year';

  @override
  String get otherDates => 'Other dates';

  @override
  String get showSubcategories => 'Show subcategories';

  @override
  String get noSpendingYet => 'No expenses yet';

  @override
  String get recent => 'Recent transactions';

  @override
  String get viewAll => 'View all';

  @override
  String get totalIncome => 'Total income';

  @override
  String get totalSpending => 'Total expenses';

  @override
  String get barTitle => 'Income and expenses by month';

  @override
  String get barHelp => 'Tap a month to see its details.';

  @override
  String get month => 'Month';

  @override
  String get exchangeGain => 'Exchange gain';

  @override
  String get forgivenDebts => 'Debts you forgave';

  @override
  String get spentOnPeople => 'Spent on people';

  @override
  String get filterAll => 'All';

  @override
  String get filterKind => 'Type';

  @override
  String get dateFrom => 'From';

  @override
  String get dateTo => 'To';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String get filters => 'Filters';

  @override
  String entryCount(String count) {
    return 'Transactions: $count';
  }

  @override
  String selectedCount(String count) {
    return 'Selected: $count';
  }

  @override
  String get deleteSelected => 'Delete selected';

  @override
  String get selectHelp => 'Press and hold a transaction to select several.';

  @override
  String thisRate(String from, String rate, String to) {
    return '1 $from = $rate $to';
  }

  @override
  String rateOfDay(String date) {
    return 'Rate of $date';
  }

  @override
  String rateEstimate(String date) {
    return 'Rate of $date. It is corrected by itself when the right day\'s rate arrives.';
  }

  @override
  String get rateSaved => 'Saved with this transaction';

  @override
  String get rateLoading => 'Getting the rate…';

  @override
  String get otherRate => 'Other rate';

  @override
  String get dayRate => 'Use the day\'s rate';

  @override
  String get balanceNow => 'Now';

  @override
  String get balanceAfter => 'After saving';

  @override
  String get settled => 'nothing between you';

  @override
  String theyOwe(String amount) {
    return 'owes you $amount';
  }

  @override
  String youOweAmount(String amount) {
    return 'you owe $amount';
  }

  @override
  String allOfIt(String amount) {
    return 'All of it: $amount';
  }

  @override
  String problemForgiveNone(String name) {
    return '$name owes you nothing, so there is nothing to forgive. If you gave money, save it first with \"I gave\".';
  }

  @override
  String problemForgivenNone(String name) {
    return 'You owe $name nothing. If you took money, save it first with \"I received\".';
  }

  @override
  String problemForgiveMore(String amount) {
    return 'This is more than the $amount that is owed';
  }

  @override
  String get paidBack => 'Paid back';

  @override
  String get forgive => 'Forgive';

  @override
  String get personEntries => 'Transactions';

  @override
  String get iPaidBack => 'I paid back';

  @override
  String get rename => 'Rename';

  @override
  String get archive => 'Hide';

  @override
  String get unarchive => 'Show again';

  @override
  String get archived => 'Hidden';

  @override
  String get mergeInto => 'Merge into another';

  @override
  String get mergeHelp =>
      'All its transactions move to the one you choose. This cannot be undone.';

  @override
  String get problemInUse => 'It was used before, so it can only be hidden.';

  @override
  String get problemMerge => 'These two cannot be merged';

  @override
  String get problemBuiltIn =>
      'The app made this category, so it cannot be changed.';

  @override
  String get transferFees => 'Transfer fees';

  @override
  String get problemDefaultWallet => 'Make another wallet the default first';

  @override
  String get billsLeft => 'Bills left this month';

  @override
  String get foreignBills => 'Also due this month, in other currencies:';

  @override
  String nextBills(String amount, String date) {
    return 'Next month\'s bills: $amount, from $date';
  }

  @override
  String get schedules => 'Repeating';

  @override
  String get schedulesHelp =>
      'Add what comes again and again, such as a subscription, internet or pocket money. When its day comes, the app asks you to confirm it.';

  @override
  String get newSchedule => 'New repeating item';

  @override
  String get dueTitle => 'Waiting for you';

  @override
  String moreDue(String count) {
    return '$count more';
  }

  @override
  String get confirm => 'Confirm';

  @override
  String get postpone => 'Postpone';

  @override
  String get skip => 'Skip';

  @override
  String get postponed => 'Postponed';

  @override
  String get skipped => 'Skipped';

  @override
  String get confirmNext => 'Confirm the next one now';

  @override
  String get skipNext => 'Skip the next one';

  @override
  String get deleteScheduleText =>
      'It will not be asked for again. What was already saved stays.';

  @override
  String get ended => 'Ended';

  @override
  String get automatic => 'Automatic';

  @override
  String get everyDay => 'Every day';

  @override
  String get everyWeek => 'Every week';

  @override
  String get everyMonth => 'Every month';

  @override
  String everyDays(String count) {
    return 'Every $count days';
  }

  @override
  String everyWeeks(String count) {
    return 'Every $count weeks';
  }

  @override
  String everyMonths(String count) {
    return 'Every $count months';
  }

  @override
  String get repeats => 'Repeats';

  @override
  String get every => 'Every';

  @override
  String get unitDay => 'Day';

  @override
  String get unitWeek => 'Week';

  @override
  String get unitMonth => 'Month';

  @override
  String get firstTime => 'First date';

  @override
  String get lastTime => 'Last date';

  @override
  String get noEnd => 'No end';

  @override
  String missedDates(String count) {
    return '$count past dates will wait for you to confirm them';
  }

  @override
  String get amountFixed => 'Always the same';

  @override
  String get amountAverage => 'Average';

  @override
  String get amountLast => 'Like last time';

  @override
  String get amountFixedHelp => 'Expect this amount every time';

  @override
  String get amountAverageHelp => 'Expect the average of the last three';

  @override
  String get amountLastHelp => 'Expect the last amount paid';

  @override
  String get saveAutomatically => 'Save it without asking';

  @override
  String get saveAutomaticallyHelp =>
      'On its day, the next time you open the app';

  @override
  String savedAutomatically(String names) {
    return 'Saved automatically: $names';
  }

  @override
  String get problemEvery => 'Enter a whole number';

  @override
  String get problemSchedule => 'These details do not fit together';

  @override
  String get problemScheduleStart =>
      'Choose a first date after the dates you already confirmed or skipped';

  @override
  String get withForm => 'Form';

  @override
  String get asNotes => 'Notes';

  @override
  String get notesHint => '12/3\n20 coffee\n76 transport';

  @override
  String get notesHelp =>
      'One item on each line, as in your notes. A date is for the lines below it. Nothing is saved before you review it.';

  @override
  String get oldNotes => 'Old notes';

  @override
  String get oldNotesHelp =>
      'They count in reports and do not change your wallets';

  @override
  String get review => 'Review';

  @override
  String get notesEmpty => 'There is nothing to save here';

  @override
  String toCheck(String count) {
    return 'To check: $count';
  }

  @override
  String allOf(String count) {
    return 'All: $count';
  }

  @override
  String saveAll(String count) {
    return 'Save all ($count)';
  }

  @override
  String savedCount(String count) {
    return 'Saved: $count';
  }

  @override
  String checkFirst(String count) {
    return 'Check the $count marked lines first';
  }

  @override
  String get isRight => 'It is right';

  @override
  String get done => 'Done';

  @override
  String get leaveOut => 'Leave it out';

  @override
  String get noAmount => 'No amount';

  @override
  String didYouMean(String word) {
    return 'Did you mean “$word”?';
  }

  @override
  String learnedWhy(String category, String count) {
    return '$category: you chose this $count times for these words';
  }

  @override
  String get doubtNoAmount => 'The amount is not clear';

  @override
  String get doubtNumbers => 'There is another number or unit in the line';

  @override
  String get doubtCurrency => 'The currency is not known';

  @override
  String get doubtWallet => 'Choose a wallet';

  @override
  String get doubtMoves => 'Is this a debt, a refund or a transfer?';

  @override
  String get doubtIncome => 'Is this income?';

  @override
  String doubtUnusual(String amount) {
    return 'Usually it is about $amount';
  }

  @override
  String get doubtDate => 'Check the date';

  @override
  String get doubtIncomplete => 'Something is missing';

  @override
  String get nightTitle => 'It is after midnight. Which day are you logging?';

  @override
  String get reminder => 'Evening reminder';

  @override
  String get reminderOn => 'Remind me to log';

  @override
  String get reminderHelp =>
      'One notification a day: what you logged, what is usual and missing, and what waits for you. It shows no amounts.';

  @override
  String get reminderNotAllowed =>
      'Allow notifications for Dwaneeq in the phone\'s settings';

  @override
  String get reminderTitle => 'Dwaneeq';

  @override
  String get reminderNothing => 'Nothing is logged today yet';

  @override
  String reminderLogged(String count) {
    return 'Logged today: $count';
  }

  @override
  String reminderMissing(String names) {
    return 'Usual today and not logged: $names';
  }

  @override
  String reminderDue(String names) {
    return 'Waiting for you: $names';
  }

  @override
  String get account => 'Account';

  @override
  String get accountHelp =>
      'Sign in to use your data on the phone and the PC, with a copy online. Without an account, your data is only on this device.';

  @override
  String get signInShort => 'Already use Dwaneeq on another device?';

  @override
  String get signIn => 'Sign in with Google';

  @override
  String get signInAgain => 'Sign in again';

  @override
  String get signingIn => 'Signing in…';

  @override
  String get signInBrowser => 'Continue in the browser, then return here';

  @override
  String signInStopped(String details) {
    return 'You are not signed in. $details';
  }

  @override
  String get signInOther =>
      'This device uses another account. Sign out of it first.';

  @override
  String get combineTitle => 'There is data in both places';

  @override
  String get combineText =>
      'Your account already has data, and so does this device. You can add this device\'s data to the account. If both have the same transactions, they will be there twice.';

  @override
  String get combineNotPossible =>
      'Your account already has data, with a different main currency. To continue, this device\'s data must be removed. You can save a copy of it first, in the settings.';

  @override
  String get combineAdd => 'Add this device\'s data';

  @override
  String get combineDrop =>
      'Use the account only, and delete this device\'s data';

  @override
  String get lastSync => 'Last sync';

  @override
  String get syncNever => 'Not yet';

  @override
  String get syncRunning => 'Syncing…';

  @override
  String get syncWaiting => 'Changes not sent yet';

  @override
  String get syncNow => 'Sync now';

  @override
  String syncRefused(String count) {
    return 'Changes the server did not accept: $count. They are only on this device.';
  }

  @override
  String get syncRetry => 'Send again';

  @override
  String get syncDrop => 'Give them up';

  @override
  String get syncDropText =>
      'This device will then have what the server has. The refused changes are lost.';

  @override
  String get problemOffline =>
      'No connection to the server. It will try again by itself.';

  @override
  String get problemOfflineNow =>
      'No connection to the server. Try again later.';

  @override
  String get problemSignedOut =>
      'Sync stopped. Sign in again to continue. Your data is safe on this device.';

  @override
  String get problemNotInvited =>
      'This address is not invited. Ask the owner of the server to add it.';

  @override
  String get problemTooOld =>
      'Update the app to sync. Until then it works on this device only.';

  @override
  String problemServer(String details) {
    return 'The server has a problem: $details';
  }

  @override
  String get signOut => 'Sign out';

  @override
  String get signOutText =>
      'Your data is removed from this device and stays in your account.';

  @override
  String signOutWaiting(String count) {
    return 'Changes not sent yet: $count. If you sign out now, they are lost for ever.';
  }

  @override
  String get signOutAnyway => 'Sign out and lose them';

  @override
  String get deleteAccount => 'Delete my account and data';

  @override
  String get deleteAccountText =>
      'Everything is deleted from the server and this device, for ever. Other devices keep their copy until you sign out there. Encrypted backups keep it for up to 12 months. Save a copy first if you may need it.';

  @override
  String get deleteForEver => 'Delete for ever';

  @override
  String get startOver => 'Delete everything and start over';

  @override
  String get startOverText =>
      'Everything on this device is deleted, for ever. There is no other copy unless you saved one.';

  @override
  String get members => 'People who can join';

  @override
  String get membersHelp =>
      'Only these Google addresses can use your server. Tell them before they join: as its owner, you are able to read their data.';

  @override
  String get memberAdd => 'Invite someone';

  @override
  String get memberEmail => 'Google address';

  @override
  String get memberEmailWrong => 'Write a full address';

  @override
  String get memberOwner => 'Owner';

  @override
  String get memberJoined => 'Joined';

  @override
  String get memberInvited => 'Invited, not joined yet';

  @override
  String get memberStopped => 'Access stopped';

  @override
  String get privacy => 'Privacy';

  @override
  String get privacyText =>
      'Your data is on your devices. If you sign in, a copy is also on the Dwaneeq server, so your devices can share it.\n\nOther users cannot read it. The server\'s owner could, because it is not encrypted there.\n\nThere are no ads and no tracking. The app asks a public service for exchange rates by date, and GitHub for the newest version. Neither gets any of your data.\n\nYou can save a copy of everything, and delete your account, at any time. Deleted data stays in encrypted backups for up to 12 months.';

  @override
  String get headsUpSwitch => 'Tell me when spending is higher than usual';

  @override
  String get lockSwitch => 'Lock with fingerprint';

  @override
  String get lockHelp =>
      'Asks for your fingerprint, or the phone\'s PIN, when the app opens and after a minute away.';

  @override
  String get lockHelpShort => 'Your fingerprint, or the phone\'s PIN';

  @override
  String get lockReason => 'Unlock Dwaneeq';

  @override
  String get lockedTitle => 'Dwaneeq is locked';

  @override
  String get unlock => 'Unlock';

  @override
  String get lockNoneOnPhone =>
      'Set up a fingerprint or a screen lock in the phone\'s settings first.';

  @override
  String get shortcuts => 'One tap';

  @override
  String get shortcutsHelp => 'Tap to save it today. Hold for more.';

  @override
  String shortcutOffer(String name) {
    return 'You log \"$name\" often. Save it with one tap from now on?';
  }

  @override
  String get shortcutMake => 'Add a shortcut';

  @override
  String get shortcutAmountOnce => 'Save with another amount';

  @override
  String get shortcutAmount => 'Change its amount';

  @override
  String get shortcutPin => 'Keep it first';

  @override
  String get shortcutUnpin => 'Do not keep it first';

  @override
  String get noThanks => 'No';

  @override
  String get changeSelected => 'Change';

  @override
  String get changeSelectedHelp =>
      'What does not fit a transaction stays as it is there.';

  @override
  String changedCount(String count) {
    return 'Changed: $count';
  }

  @override
  String get apply => 'Apply';

  @override
  String get exportCsv => 'Save as a table (CSV)';

  @override
  String get wishes => 'Things I want';

  @override
  String get wishAdd => 'Add to what I want';

  @override
  String get wishName => 'What is it?';

  @override
  String get wishDone => 'I bought it';

  @override
  String wishLeft(String amount) {
    return '$amount left after it';
  }

  @override
  String wishShort(String amount) {
    return '$amount missing';
  }

  @override
  String get scheduleOffer =>
      'These come every month. Add them, so they are counted before they are due.';

  @override
  String get calendar => 'Calendar';

  @override
  String get calendarNothing => 'Nothing is planned on this day';

  @override
  String get subcategories => 'Inside the categories';

  @override
  String get noSubcategory => 'Without a subcategory';

  @override
  String get foreignIncome => 'Income in foreign currency';

  @override
  String get conversions => 'Changing foreign money';

  @override
  String get conversionsHelp =>
      'What arrived, compared with the market rate of each day.';

  @override
  String get conversionRate => 'Your rate';

  @override
  String get conversionMarket => 'Market rate';

  @override
  String get conversionLost => 'Lost to the rate and fees';

  @override
  String get conversionWon => 'Better than the market';

  @override
  String get prices => 'How prices changed';

  @override
  String get pricesItem => 'Item';

  @override
  String get about => 'About Dwaneeq';

  @override
  String version(String number) {
    return 'Version $number';
  }

  @override
  String get updateCheck => 'Check for a new version';

  @override
  String updateGet(String number) {
    return 'Download version $number';
  }

  @override
  String updateInstall(String number) {
    return 'Update to version $number';
  }

  @override
  String updateAskTitle(String number) {
    return 'Update to version $number?';
  }

  @override
  String get updateAskText =>
      'Dwaneeq will close, install the new version and open again. Your data stays as it is.';

  @override
  String get updateNow => 'Update now';

  @override
  String updateDownloading(String percent) {
    return 'Downloading the update: $percent%';
  }

  @override
  String get updateFailed =>
      'The update could not be downloaded. Try again, or download it from the website.';

  @override
  String get updateAllow =>
      'Allow Dwaneeq to install apps, then tap Update again.';

  @override
  String get updateFromSite => 'Download from the website';

  @override
  String get updateNone => 'No newer version was found';

  @override
  String get licences => 'Licences';

  @override
  String get foreignMoney => 'Foreign money';

  @override
  String get foreignHelp => 'Not counted above. Its value at the latest rate:';

  @override
  String get lastsTitle => 'How long will it last?';

  @override
  String lastsDays(String count) {
    return 'About $count days, at your usual spending';
  }

  @override
  String get lastsYear => 'More than a year, at your usual spending';

  @override
  String get usualPerDay => 'Your usual day';

  @override
  String get lastsLater =>
      'This appears after 4 weeks of use, with transactions on at least 20 days.';

  @override
  String get affordTitle => 'Can I afford it?';

  @override
  String get price => 'Price';

  @override
  String get leftAfter => 'Left after it';

  @override
  String get headsUpTitle => 'Higher than usual';

  @override
  String usually(String amount, String usual) {
    return '$amount, usually $usual by this day';
  }

  @override
  String get swap => 'Swap';

  @override
  String get ratesDate => 'Rates updated on';

  @override
  String get ratesFresh => 'Up to date';

  @override
  String get ratesOld => 'Not updated. Connect to the internet and try again.';

  @override
  String get ratesNone => 'No rates yet';

  @override
  String get update => 'Update';

  @override
  String get look => 'Appearance';

  @override
  String get dark => 'Dark';

  @override
  String get light => 'Light';

  @override
  String get likeDevice => 'Like the phone';

  @override
  String get theme => 'Theme';

  @override
  String get black => 'Black';

  @override
  String get grey => 'Grey';

  @override
  String get blue => 'Blue';

  @override
  String get green => 'Green';

  @override
  String get purple => 'Purple';

  @override
  String get red => 'Red';

  @override
  String get yellow => 'Yellow';

  @override
  String get myData => 'Your data';

  @override
  String get categories => 'Categories';

  @override
  String get people => 'People';

  @override
  String get backup => 'Backup';

  @override
  String get backupHelp =>
      'The file has all your data and is not encrypted. Keep it somewhere private.';

  @override
  String get export => 'Save a copy';

  @override
  String get importFile => 'Open a copy';

  @override
  String get importAdd => 'Add it';

  @override
  String get exported => 'The copy was saved';

  @override
  String get importTitle => 'Add this data?';

  @override
  String importText(String entries, String present) {
    return 'New transactions: $entries. Already here: $present. Nothing you have is changed.';
  }

  @override
  String get importNothing => 'Everything in this file is already here';

  @override
  String get imported => 'The data was added';

  @override
  String get problemFile => 'This is not a Dwaneeq copy, or it is damaged';

  @override
  String get problemFileNew =>
      'This copy is from a newer version. Update the app.';

  @override
  String get problemFileCurrency => 'This copy has a different main currency';

  @override
  String problemFileRows(String count) {
    return 'Nothing was added: $count rows in the file are wrong';
  }

  @override
  String get problemCurrencyFixed =>
      'It cannot be changed after the first transaction';

  @override
  String get problemCurrencyWallet =>
      'Empty the opening balance of your other wallets first';

  @override
  String get currencyEgp => 'Egyptian pound';

  @override
  String get currencyUsd => 'US dollar';

  @override
  String get currencySar => 'Saudi riyal';

  @override
  String get currencyAed => 'UAE dirham';

  @override
  String get currencyEur => 'Euro';

  @override
  String get currencyGbp => 'British pound';

  @override
  String get currencyKwd => 'Kuwaiti dinar';
}
