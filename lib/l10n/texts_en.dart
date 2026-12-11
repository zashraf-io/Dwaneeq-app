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
  String get problemRate => 'Enter the exchange rate';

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
}
