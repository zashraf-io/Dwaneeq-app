import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'texts_ar.dart';
import 'texts_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of Texts
/// returned by `Texts.of(context)`.
///
/// Applications need to include `Texts.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/texts.dart';
///
/// return MaterialApp(
///   localizationsDelegates: Texts.localizationsDelegates,
///   supportedLocales: Texts.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the Texts.supportedLocales
/// property.
abstract class Texts {
  Texts(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static Texts of(BuildContext context) {
    return Localizations.of<Texts>(context, Texts)!;
  }

  static const LocalizationsDelegate<Texts> delegate = _TextsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Dwaneeq'**
  String get appName;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @deleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get deleted;

  /// No description provided for @newItem.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get newItem;

  /// No description provided for @none.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get none;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @otherDay.
  ///
  /// In en, this message translates to:
  /// **'Other day'**
  String get otherDay;

  /// No description provided for @amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amount;

  /// No description provided for @note.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get note;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @subcategory.
  ///
  /// In en, this message translates to:
  /// **'Subcategory'**
  String get subcategory;

  /// No description provided for @wallet.
  ///
  /// In en, this message translates to:
  /// **'Wallet'**
  String get wallet;

  /// No description provided for @person.
  ///
  /// In en, this message translates to:
  /// **'Person'**
  String get person;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @expense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get expense;

  /// No description provided for @income.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get income;

  /// No description provided for @transfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get transfer;

  /// No description provided for @debt.
  ///
  /// In en, this message translates to:
  /// **'Debt'**
  String get debt;

  /// No description provided for @refund.
  ///
  /// In en, this message translates to:
  /// **'Refund'**
  String get refund;

  /// No description provided for @refundHelp.
  ///
  /// In en, this message translates to:
  /// **'Money back for something you bought. It lowers your spending.'**
  String get refundHelp;

  /// No description provided for @fromWallet.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get fromWallet;

  /// No description provided for @toWallet.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get toWallet;

  /// No description provided for @arrivedAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount that arrived'**
  String get arrivedAmount;

  /// No description provided for @fee.
  ///
  /// In en, this message translates to:
  /// **'Fee (optional)'**
  String get fee;

  /// No description provided for @feeNote.
  ///
  /// In en, this message translates to:
  /// **'Fee'**
  String get feeNote;

  /// No description provided for @rate.
  ///
  /// In en, this message translates to:
  /// **'1 {from} in {to}'**
  String rate(String from, String to);

  /// No description provided for @given.
  ///
  /// In en, this message translates to:
  /// **'I gave'**
  String get given;

  /// No description provided for @received.
  ///
  /// In en, this message translates to:
  /// **'I received'**
  String get received;

  /// No description provided for @forgivenByMe.
  ///
  /// In en, this message translates to:
  /// **'I forgave'**
  String get forgivenByMe;

  /// No description provided for @forgivenToMe.
  ///
  /// In en, this message translates to:
  /// **'They forgave me'**
  String get forgivenToMe;

  /// No description provided for @givenHelp.
  ///
  /// In en, this message translates to:
  /// **'You lent, or paid back what you owed.'**
  String get givenHelp;

  /// No description provided for @receivedHelp.
  ///
  /// In en, this message translates to:
  /// **'You borrowed, or were paid back.'**
  String get receivedHelp;

  /// No description provided for @forgivenByMeHelp.
  ///
  /// In en, this message translates to:
  /// **'They will not pay it back. It counts as spending.'**
  String get forgivenByMeHelp;

  /// No description provided for @forgivenToMeHelp.
  ///
  /// In en, this message translates to:
  /// **'You will not pay it back. It counts as income.'**
  String get forgivenToMeHelp;

  /// No description provided for @currency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get currency;

  /// No description provided for @willItReturn.
  ///
  /// In en, this message translates to:
  /// **'Will it come back?'**
  String get willItReturn;

  /// No description provided for @returnsNone.
  ///
  /// In en, this message translates to:
  /// **'No, it is for them'**
  String get returnsNone;

  /// No description provided for @returnsAll.
  ///
  /// In en, this message translates to:
  /// **'Yes, all of it'**
  String get returnsAll;

  /// No description provided for @returnsPart.
  ///
  /// In en, this message translates to:
  /// **'Yes, their part'**
  String get returnsPart;

  /// No description provided for @myPart.
  ///
  /// In en, this message translates to:
  /// **'My part'**
  String get myPart;

  /// No description provided for @addPerson.
  ///
  /// In en, this message translates to:
  /// **'For someone'**
  String get addPerson;

  /// No description provided for @newCategory.
  ///
  /// In en, this message translates to:
  /// **'New category'**
  String get newCategory;

  /// No description provided for @newSubcategory.
  ///
  /// In en, this message translates to:
  /// **'New subcategory'**
  String get newSubcategory;

  /// No description provided for @newPerson.
  ///
  /// In en, this message translates to:
  /// **'New person'**
  String get newPerson;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @alreadyThere.
  ///
  /// In en, this message translates to:
  /// **'Already there:'**
  String get alreadyThere;

  /// No description provided for @create.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// No description provided for @duplicateTitle.
  ///
  /// In en, this message translates to:
  /// **'Already logged'**
  String get duplicateTitle;

  /// No description provided for @duplicateText.
  ///
  /// In en, this message translates to:
  /// **'The same amount is already saved for this day. Add it again?'**
  String get duplicateText;

  /// No description provided for @addAgain.
  ///
  /// In en, this message translates to:
  /// **'Add again'**
  String get addAgain;

  /// No description provided for @todaysEntries.
  ///
  /// In en, this message translates to:
  /// **'Logged today'**
  String get todaysEntries;

  /// No description provided for @nothingToday.
  ///
  /// In en, this message translates to:
  /// **'Nothing logged today yet'**
  String get nothingToday;

  /// No description provided for @nothingYet.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet. Your entries will appear here by day.'**
  String get nothingYet;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search notes, categories, people'**
  String get search;

  /// No description provided for @noResults.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches'**
  String get noResults;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @cannotEdit.
  ///
  /// In en, this message translates to:
  /// **'This group can only be deleted here.'**
  String get cannotEdit;

  /// No description provided for @unsorted.
  ///
  /// In en, this message translates to:
  /// **'No category'**
  String get unsorted;

  /// No description provided for @unrecorded.
  ///
  /// In en, this message translates to:
  /// **'Unrecorded'**
  String get unrecorded;

  /// No description provided for @correction.
  ///
  /// In en, this message translates to:
  /// **'Balance correction'**
  String get correction;

  /// No description provided for @onlyInReports.
  ///
  /// In en, this message translates to:
  /// **'Old history, not in any wallet'**
  String get onlyInReports;

  /// No description provided for @ofWhichMine.
  ///
  /// In en, this message translates to:
  /// **'{amount} of it is mine'**
  String ofWhichMine(String amount);

  /// No description provided for @withFee.
  ///
  /// In en, this message translates to:
  /// **'fee {amount}'**
  String withFee(String amount);

  /// No description provided for @inWallets.
  ///
  /// In en, this message translates to:
  /// **'In your wallets'**
  String get inWallets;

  /// No description provided for @notYours.
  ///
  /// In en, this message translates to:
  /// **'Not yours'**
  String get notYours;

  /// No description provided for @reallyYours.
  ///
  /// In en, this message translates to:
  /// **'Really yours'**
  String get reallyYours;

  /// No description provided for @wallets.
  ///
  /// In en, this message translates to:
  /// **'Wallets'**
  String get wallets;

  /// No description provided for @addWallet.
  ///
  /// In en, this message translates to:
  /// **'Add wallet'**
  String get addWallet;

  /// No description provided for @defaultWallet.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get defaultWallet;

  /// No description provided for @makeDefault.
  ///
  /// In en, this message translates to:
  /// **'Make default'**
  String get makeDefault;

  /// No description provided for @correctBalance.
  ///
  /// In en, this message translates to:
  /// **'Correct balance'**
  String get correctBalance;

  /// No description provided for @realBalance.
  ///
  /// In en, this message translates to:
  /// **'What is really in it now'**
  String get realBalance;

  /// No description provided for @willRecordDown.
  ///
  /// In en, this message translates to:
  /// **'{amount} will be saved as unrecorded spending.'**
  String willRecordDown(String amount);

  /// No description provided for @willRecordUp.
  ///
  /// In en, this message translates to:
  /// **'{amount} will be added as a correction. It is not income.'**
  String willRecordUp(String amount);

  /// No description provided for @debts.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get debts;

  /// No description provided for @owesYou.
  ///
  /// In en, this message translates to:
  /// **'owes you'**
  String get owesYou;

  /// No description provided for @youOwe.
  ///
  /// In en, this message translates to:
  /// **'you owe'**
  String get youOwe;

  /// No description provided for @thisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get thisMonth;

  /// No description provided for @spending.
  ///
  /// In en, this message translates to:
  /// **'Spending'**
  String get spending;

  /// No description provided for @walletName.
  ///
  /// In en, this message translates to:
  /// **'Wallet name'**
  String get walletName;

  /// No description provided for @walletType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get walletType;

  /// No description provided for @typeCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get typeCash;

  /// No description provided for @typeCard.
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get typeCard;

  /// No description provided for @typeBank.
  ///
  /// In en, this message translates to:
  /// **'Bank'**
  String get typeBank;

  /// No description provided for @typeOnline.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get typeOnline;

  /// No description provided for @openingBalance.
  ///
  /// In en, this message translates to:
  /// **'What is in it now'**
  String get openingBalance;

  /// No description provided for @welcome.
  ///
  /// In en, this message translates to:
  /// **'Where is your money?'**
  String get welcome;

  /// No description provided for @welcomeText.
  ///
  /// In en, this message translates to:
  /// **'Add each place that holds your money, with what is in it now. You can add more later.'**
  String get welcomeText;

  /// No description provided for @mainCurrency.
  ///
  /// In en, this message translates to:
  /// **'Main currency'**
  String get mainCurrency;

  /// No description provided for @mainCurrencyHelp.
  ///
  /// In en, this message translates to:
  /// **'Reports use it. It cannot be changed after the first entry.'**
  String get mainCurrencyHelp;

  /// No description provided for @cashName.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get cashName;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @problemAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount above zero'**
  String get problemAmount;

  /// No description provided for @problemNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a number'**
  String get problemNumber;

  /// No description provided for @problemArrived.
  ///
  /// In en, this message translates to:
  /// **'Enter the amount that arrived'**
  String get problemArrived;

  /// No description provided for @problemRate.
  ///
  /// In en, this message translates to:
  /// **'No rate is saved yet. Connect to the internet or type it.'**
  String get problemRate;

  /// No description provided for @problemPerson.
  ///
  /// In en, this message translates to:
  /// **'Choose a person'**
  String get problemPerson;

  /// No description provided for @problemWallet.
  ///
  /// In en, this message translates to:
  /// **'Choose a wallet'**
  String get problemWallet;

  /// No description provided for @problemToWallet.
  ///
  /// In en, this message translates to:
  /// **'Choose where it went'**
  String get problemToWallet;

  /// No description provided for @problemPart.
  ///
  /// In en, this message translates to:
  /// **'Your part must be less than the total'**
  String get problemPart;

  /// No description provided for @problemName.
  ///
  /// In en, this message translates to:
  /// **'Enter a name'**
  String get problemName;

  /// No description provided for @problemNameTaken.
  ///
  /// In en, this message translates to:
  /// **'This name is already used'**
  String get problemNameTaken;

  /// No description provided for @problemFuture.
  ///
  /// In en, this message translates to:
  /// **'The date is in the future'**
  String get problemFuture;

  /// No description provided for @problemOther.
  ///
  /// In en, this message translates to:
  /// **'Not saved. Check the values and try again.'**
  String get problemOther;

  /// No description provided for @openFailed.
  ///
  /// In en, this message translates to:
  /// **'Your data could not be opened'**
  String get openFailed;

  /// No description provided for @openFailedText.
  ///
  /// In en, this message translates to:
  /// **'Nothing was deleted. Do not uninstall the app, because that would remove your data.'**
  String get openFailedText;

  /// No description provided for @openTooNew.
  ///
  /// In en, this message translates to:
  /// **'Your data was saved by a newer version. Update the app.'**
  String get openTooNew;

  /// No description provided for @addTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Transaction'**
  String get addTitle;

  /// No description provided for @homeTitle.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get homeTitle;

  /// No description provided for @menu.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get menu;

  /// No description provided for @stats.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get stats;

  /// No description provided for @statsTitle.
  ///
  /// In en, this message translates to:
  /// **'Your statistics!'**
  String get statsTitle;

  /// No description provided for @plan.
  ///
  /// In en, this message translates to:
  /// **'Free to spend'**
  String get plan;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @calculator.
  ///
  /// In en, this message translates to:
  /// **'Currency calculator'**
  String get calculator;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @monthBalance.
  ///
  /// In en, this message translates to:
  /// **'Your balance for this month'**
  String get monthBalance;

  /// No description provided for @net.
  ///
  /// In en, this message translates to:
  /// **'Net'**
  String get net;

  /// No description provided for @remaining.
  ///
  /// In en, this message translates to:
  /// **'Free to spend'**
  String get remaining;

  /// No description provided for @monthCategories.
  ///
  /// In en, this message translates to:
  /// **'Where the money went'**
  String get monthCategories;

  /// No description provided for @rangeSpendingTitle.
  ///
  /// In en, this message translates to:
  /// **'Where the money went'**
  String get rangeSpendingTitle;

  /// No description provided for @rangeIncomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Where the income came from'**
  String get rangeIncomeTitle;

  /// No description provided for @noIncomeYet.
  ///
  /// In en, this message translates to:
  /// **'No income in these dates'**
  String get noIncomeYet;

  /// No description provided for @lastMonth.
  ///
  /// In en, this message translates to:
  /// **'Last month'**
  String get lastMonth;

  /// No description provided for @thisYear.
  ///
  /// In en, this message translates to:
  /// **'This year'**
  String get thisYear;

  /// No description provided for @otherDates.
  ///
  /// In en, this message translates to:
  /// **'Other dates'**
  String get otherDates;

  /// No description provided for @showSubcategories.
  ///
  /// In en, this message translates to:
  /// **'Show subcategories'**
  String get showSubcategories;

  /// No description provided for @noSpendingYet.
  ///
  /// In en, this message translates to:
  /// **'No expenses yet'**
  String get noSpendingYet;

  /// No description provided for @recent.
  ///
  /// In en, this message translates to:
  /// **'Recent transactions'**
  String get recent;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get viewAll;

  /// No description provided for @totalIncome.
  ///
  /// In en, this message translates to:
  /// **'Total income'**
  String get totalIncome;

  /// No description provided for @totalSpending.
  ///
  /// In en, this message translates to:
  /// **'Total expenses'**
  String get totalSpending;

  /// No description provided for @barTitle.
  ///
  /// In en, this message translates to:
  /// **'Income and expenses by month'**
  String get barTitle;

  /// No description provided for @barHelp.
  ///
  /// In en, this message translates to:
  /// **'Tap a month to see its details.'**
  String get barHelp;

  /// No description provided for @month.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get month;

  /// No description provided for @exchangeGain.
  ///
  /// In en, this message translates to:
  /// **'Exchange gain'**
  String get exchangeGain;

  /// No description provided for @forgivenDebts.
  ///
  /// In en, this message translates to:
  /// **'Debts you forgave'**
  String get forgivenDebts;

  /// No description provided for @spentOnPeople.
  ///
  /// In en, this message translates to:
  /// **'Spent on people'**
  String get spentOnPeople;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterKind.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get filterKind;

  /// No description provided for @dateFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get dateFrom;

  /// No description provided for @dateTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get dateTo;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get clearFilters;

  /// No description provided for @filters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filters;

  /// No description provided for @entryCount.
  ///
  /// In en, this message translates to:
  /// **'Transactions: {count}'**
  String entryCount(String count);

  /// No description provided for @selectedCount.
  ///
  /// In en, this message translates to:
  /// **'Selected: {count}'**
  String selectedCount(String count);

  /// No description provided for @deleteSelected.
  ///
  /// In en, this message translates to:
  /// **'Delete selected'**
  String get deleteSelected;

  /// No description provided for @selectHelp.
  ///
  /// In en, this message translates to:
  /// **'Press and hold a transaction to select several.'**
  String get selectHelp;

  /// No description provided for @thisRate.
  ///
  /// In en, this message translates to:
  /// **'1 {from} = {rate} {to}'**
  String thisRate(String from, String rate, String to);

  /// No description provided for @rateOfDay.
  ///
  /// In en, this message translates to:
  /// **'Rate of {date}'**
  String rateOfDay(String date);

  /// No description provided for @rateEstimate.
  ///
  /// In en, this message translates to:
  /// **'Rate of {date}. It is corrected by itself when the right day\'s rate arrives.'**
  String rateEstimate(String date);

  /// No description provided for @rateSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved with this transaction'**
  String get rateSaved;

  /// No description provided for @rateLoading.
  ///
  /// In en, this message translates to:
  /// **'Getting the rate…'**
  String get rateLoading;

  /// No description provided for @otherRate.
  ///
  /// In en, this message translates to:
  /// **'Other rate'**
  String get otherRate;

  /// No description provided for @dayRate.
  ///
  /// In en, this message translates to:
  /// **'Use the day\'s rate'**
  String get dayRate;

  /// No description provided for @balanceNow.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get balanceNow;

  /// No description provided for @balanceAfter.
  ///
  /// In en, this message translates to:
  /// **'After saving'**
  String get balanceAfter;

  /// No description provided for @settled.
  ///
  /// In en, this message translates to:
  /// **'nothing between you'**
  String get settled;

  /// No description provided for @theyOwe.
  ///
  /// In en, this message translates to:
  /// **'owes you {amount}'**
  String theyOwe(String amount);

  /// No description provided for @youOweAmount.
  ///
  /// In en, this message translates to:
  /// **'you owe {amount}'**
  String youOweAmount(String amount);

  /// No description provided for @allOfIt.
  ///
  /// In en, this message translates to:
  /// **'All of it: {amount}'**
  String allOfIt(String amount);

  /// No description provided for @problemForgiveNone.
  ///
  /// In en, this message translates to:
  /// **'{name} owes you nothing, so there is nothing to forgive. If you gave money, save it first with \"I gave\".'**
  String problemForgiveNone(String name);

  /// No description provided for @problemForgivenNone.
  ///
  /// In en, this message translates to:
  /// **'You owe {name} nothing. If you took money, save it first with \"I received\".'**
  String problemForgivenNone(String name);

  /// No description provided for @problemForgiveMore.
  ///
  /// In en, this message translates to:
  /// **'This is more than the {amount} that is owed'**
  String problemForgiveMore(String amount);

  /// No description provided for @paidBack.
  ///
  /// In en, this message translates to:
  /// **'Paid back'**
  String get paidBack;

  /// No description provided for @forgive.
  ///
  /// In en, this message translates to:
  /// **'Forgive'**
  String get forgive;

  /// No description provided for @personEntries.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get personEntries;

  /// No description provided for @iPaidBack.
  ///
  /// In en, this message translates to:
  /// **'I paid back'**
  String get iPaidBack;

  /// No description provided for @rename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get rename;

  /// No description provided for @archive.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get archive;

  /// No description provided for @unarchive.
  ///
  /// In en, this message translates to:
  /// **'Show again'**
  String get unarchive;

  /// No description provided for @archived.
  ///
  /// In en, this message translates to:
  /// **'Hidden'**
  String get archived;

  /// No description provided for @mergeInto.
  ///
  /// In en, this message translates to:
  /// **'Merge into another'**
  String get mergeInto;

  /// No description provided for @mergeHelp.
  ///
  /// In en, this message translates to:
  /// **'All its transactions move to the one you choose. This cannot be undone.'**
  String get mergeHelp;

  /// No description provided for @problemInUse.
  ///
  /// In en, this message translates to:
  /// **'It was used before, so it can only be hidden.'**
  String get problemInUse;

  /// No description provided for @problemMerge.
  ///
  /// In en, this message translates to:
  /// **'These two cannot be merged'**
  String get problemMerge;

  /// No description provided for @problemBuiltIn.
  ///
  /// In en, this message translates to:
  /// **'The app made this category, so it cannot be changed.'**
  String get problemBuiltIn;

  /// No description provided for @transferFees.
  ///
  /// In en, this message translates to:
  /// **'Transfer fees'**
  String get transferFees;

  /// No description provided for @problemDefaultWallet.
  ///
  /// In en, this message translates to:
  /// **'Make another wallet the default first'**
  String get problemDefaultWallet;

  /// No description provided for @billsLeft.
  ///
  /// In en, this message translates to:
  /// **'Bills left this month'**
  String get billsLeft;

  /// No description provided for @foreignBills.
  ///
  /// In en, this message translates to:
  /// **'Also due this month, in other currencies:'**
  String get foreignBills;

  /// No description provided for @nextBills.
  ///
  /// In en, this message translates to:
  /// **'Next month\'s bills: {amount}, from {date}'**
  String nextBills(String amount, String date);

  /// No description provided for @schedules.
  ///
  /// In en, this message translates to:
  /// **'Repeating'**
  String get schedules;

  /// No description provided for @schedulesHelp.
  ///
  /// In en, this message translates to:
  /// **'Add what comes again and again, such as a subscription, internet or pocket money. When its day comes, the app asks you to confirm it.'**
  String get schedulesHelp;

  /// No description provided for @newSchedule.
  ///
  /// In en, this message translates to:
  /// **'New repeating item'**
  String get newSchedule;

  /// No description provided for @dueTitle.
  ///
  /// In en, this message translates to:
  /// **'Waiting for you'**
  String get dueTitle;

  /// No description provided for @moreDue.
  ///
  /// In en, this message translates to:
  /// **'{count} more'**
  String moreDue(String count);

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @postpone.
  ///
  /// In en, this message translates to:
  /// **'Postpone'**
  String get postpone;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @postponed.
  ///
  /// In en, this message translates to:
  /// **'Postponed'**
  String get postponed;

  /// No description provided for @skipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get skipped;

  /// No description provided for @confirmNext.
  ///
  /// In en, this message translates to:
  /// **'Confirm the next one now'**
  String get confirmNext;

  /// No description provided for @skipNext.
  ///
  /// In en, this message translates to:
  /// **'Skip the next one'**
  String get skipNext;

  /// No description provided for @deleteScheduleText.
  ///
  /// In en, this message translates to:
  /// **'It will not be asked for again. What was already saved stays.'**
  String get deleteScheduleText;

  /// No description provided for @ended.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get ended;

  /// No description provided for @automatic.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get automatic;

  /// No description provided for @everyDay.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get everyDay;

  /// No description provided for @everyWeek.
  ///
  /// In en, this message translates to:
  /// **'Every week'**
  String get everyWeek;

  /// No description provided for @everyMonth.
  ///
  /// In en, this message translates to:
  /// **'Every month'**
  String get everyMonth;

  /// No description provided for @everyDays.
  ///
  /// In en, this message translates to:
  /// **'Every {count} days'**
  String everyDays(String count);

  /// No description provided for @everyWeeks.
  ///
  /// In en, this message translates to:
  /// **'Every {count} weeks'**
  String everyWeeks(String count);

  /// No description provided for @everyMonths.
  ///
  /// In en, this message translates to:
  /// **'Every {count} months'**
  String everyMonths(String count);

  /// No description provided for @repeats.
  ///
  /// In en, this message translates to:
  /// **'Repeats'**
  String get repeats;

  /// No description provided for @every.
  ///
  /// In en, this message translates to:
  /// **'Every'**
  String get every;

  /// No description provided for @unitDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get unitDay;

  /// No description provided for @unitWeek.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get unitWeek;

  /// No description provided for @unitMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get unitMonth;

  /// No description provided for @firstTime.
  ///
  /// In en, this message translates to:
  /// **'First date'**
  String get firstTime;

  /// No description provided for @lastTime.
  ///
  /// In en, this message translates to:
  /// **'Last date'**
  String get lastTime;

  /// No description provided for @noEnd.
  ///
  /// In en, this message translates to:
  /// **'No end'**
  String get noEnd;

  /// No description provided for @missedDates.
  ///
  /// In en, this message translates to:
  /// **'{count} past dates will wait for you to confirm them'**
  String missedDates(String count);

  /// No description provided for @amountFixed.
  ///
  /// In en, this message translates to:
  /// **'Always the same'**
  String get amountFixed;

  /// No description provided for @amountAverage.
  ///
  /// In en, this message translates to:
  /// **'Average'**
  String get amountAverage;

  /// No description provided for @amountLast.
  ///
  /// In en, this message translates to:
  /// **'Like last time'**
  String get amountLast;

  /// No description provided for @amountFixedHelp.
  ///
  /// In en, this message translates to:
  /// **'Expect this amount every time'**
  String get amountFixedHelp;

  /// No description provided for @amountAverageHelp.
  ///
  /// In en, this message translates to:
  /// **'Expect the average of the last three'**
  String get amountAverageHelp;

  /// No description provided for @amountLastHelp.
  ///
  /// In en, this message translates to:
  /// **'Expect the last amount paid'**
  String get amountLastHelp;

  /// No description provided for @saveAutomatically.
  ///
  /// In en, this message translates to:
  /// **'Save it without asking'**
  String get saveAutomatically;

  /// No description provided for @saveAutomaticallyHelp.
  ///
  /// In en, this message translates to:
  /// **'On its day, the next time you open the app'**
  String get saveAutomaticallyHelp;

  /// No description provided for @savedAutomatically.
  ///
  /// In en, this message translates to:
  /// **'Saved automatically: {names}'**
  String savedAutomatically(String names);

  /// No description provided for @problemEvery.
  ///
  /// In en, this message translates to:
  /// **'Enter a whole number'**
  String get problemEvery;

  /// No description provided for @problemSchedule.
  ///
  /// In en, this message translates to:
  /// **'These details do not fit together'**
  String get problemSchedule;

  /// No description provided for @problemScheduleStart.
  ///
  /// In en, this message translates to:
  /// **'Choose a first date after the dates you already confirmed or skipped'**
  String get problemScheduleStart;

  /// No description provided for @withForm.
  ///
  /// In en, this message translates to:
  /// **'Form'**
  String get withForm;

  /// No description provided for @asNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get asNotes;

  /// No description provided for @notesHint.
  ///
  /// In en, this message translates to:
  /// **'12/3\n20 coffee\n76 transport'**
  String get notesHint;

  /// No description provided for @notesHelp.
  ///
  /// In en, this message translates to:
  /// **'One item on each line, as in your notes. A date is for the lines below it. Nothing is saved before you review it.'**
  String get notesHelp;

  /// No description provided for @oldNotes.
  ///
  /// In en, this message translates to:
  /// **'Old notes'**
  String get oldNotes;

  /// No description provided for @oldNotesHelp.
  ///
  /// In en, this message translates to:
  /// **'They count in reports and do not change your wallets'**
  String get oldNotesHelp;

  /// No description provided for @review.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get review;

  /// No description provided for @notesEmpty.
  ///
  /// In en, this message translates to:
  /// **'There is nothing to save here'**
  String get notesEmpty;

  /// No description provided for @toCheck.
  ///
  /// In en, this message translates to:
  /// **'To check: {count}'**
  String toCheck(String count);

  /// No description provided for @allOf.
  ///
  /// In en, this message translates to:
  /// **'All: {count}'**
  String allOf(String count);

  /// No description provided for @saveAll.
  ///
  /// In en, this message translates to:
  /// **'Save all ({count})'**
  String saveAll(String count);

  /// No description provided for @savedCount.
  ///
  /// In en, this message translates to:
  /// **'Saved: {count}'**
  String savedCount(String count);

  /// No description provided for @checkFirst.
  ///
  /// In en, this message translates to:
  /// **'Check the {count} marked lines first'**
  String checkFirst(String count);

  /// No description provided for @isRight.
  ///
  /// In en, this message translates to:
  /// **'It is right'**
  String get isRight;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @leaveOut.
  ///
  /// In en, this message translates to:
  /// **'Leave it out'**
  String get leaveOut;

  /// No description provided for @noAmount.
  ///
  /// In en, this message translates to:
  /// **'No amount'**
  String get noAmount;

  /// No description provided for @didYouMean.
  ///
  /// In en, this message translates to:
  /// **'Did you mean “{word}”?'**
  String didYouMean(String word);

  /// No description provided for @learnedWhy.
  ///
  /// In en, this message translates to:
  /// **'{category}: you chose this {count} times for these words'**
  String learnedWhy(String category, String count);

  /// No description provided for @doubtNoAmount.
  ///
  /// In en, this message translates to:
  /// **'The amount is not clear'**
  String get doubtNoAmount;

  /// No description provided for @doubtNumbers.
  ///
  /// In en, this message translates to:
  /// **'There is another number or unit in the line'**
  String get doubtNumbers;

  /// No description provided for @doubtCurrency.
  ///
  /// In en, this message translates to:
  /// **'The currency is not known'**
  String get doubtCurrency;

  /// No description provided for @doubtWallet.
  ///
  /// In en, this message translates to:
  /// **'Choose a wallet'**
  String get doubtWallet;

  /// No description provided for @doubtMoves.
  ///
  /// In en, this message translates to:
  /// **'Is this a debt, a refund or a transfer?'**
  String get doubtMoves;

  /// No description provided for @doubtIncome.
  ///
  /// In en, this message translates to:
  /// **'Is this income?'**
  String get doubtIncome;

  /// No description provided for @doubtUnusual.
  ///
  /// In en, this message translates to:
  /// **'Usually it is about {amount}'**
  String doubtUnusual(String amount);

  /// No description provided for @doubtDate.
  ///
  /// In en, this message translates to:
  /// **'Check the date'**
  String get doubtDate;

  /// No description provided for @doubtIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Something is missing'**
  String get doubtIncomplete;

  /// No description provided for @nightTitle.
  ///
  /// In en, this message translates to:
  /// **'It is after midnight. Which day are you logging?'**
  String get nightTitle;

  /// No description provided for @reminder.
  ///
  /// In en, this message translates to:
  /// **'Evening reminder'**
  String get reminder;

  /// No description provided for @reminderOn.
  ///
  /// In en, this message translates to:
  /// **'Remind me to log'**
  String get reminderOn;

  /// No description provided for @reminderHelp.
  ///
  /// In en, this message translates to:
  /// **'One notification a day: what you logged, what is usual and missing, and what waits for you. It shows no amounts.'**
  String get reminderHelp;

  /// No description provided for @reminderNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications for Dwaneeq in the phone\'s settings'**
  String get reminderNotAllowed;

  /// No description provided for @reminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Dwaneeq'**
  String get reminderTitle;

  /// No description provided for @reminderNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing is logged today yet'**
  String get reminderNothing;

  /// No description provided for @reminderLogged.
  ///
  /// In en, this message translates to:
  /// **'Logged today: {count}'**
  String reminderLogged(String count);

  /// No description provided for @reminderMissing.
  ///
  /// In en, this message translates to:
  /// **'Usual today and not logged: {names}'**
  String reminderMissing(String names);

  /// No description provided for @reminderDue.
  ///
  /// In en, this message translates to:
  /// **'Waiting for you: {names}'**
  String reminderDue(String names);

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @accountHelp.
  ///
  /// In en, this message translates to:
  /// **'Sign in to use your data on the phone and the PC, with a copy online. Without an account, your data is only on this device.'**
  String get accountHelp;

  /// No description provided for @signInShort.
  ///
  /// In en, this message translates to:
  /// **'Already use Dwaneeq on another device?'**
  String get signInShort;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google'**
  String get signIn;

  /// No description provided for @signInAgain.
  ///
  /// In en, this message translates to:
  /// **'Sign in again'**
  String get signInAgain;

  /// No description provided for @signingIn.
  ///
  /// In en, this message translates to:
  /// **'Signing in…'**
  String get signingIn;

  /// No description provided for @signInBrowser.
  ///
  /// In en, this message translates to:
  /// **'Continue in the browser, then return here'**
  String get signInBrowser;

  /// No description provided for @signInStopped.
  ///
  /// In en, this message translates to:
  /// **'You are not signed in. {details}'**
  String signInStopped(String details);

  /// No description provided for @signInOther.
  ///
  /// In en, this message translates to:
  /// **'This device uses another account. Sign out of it first.'**
  String get signInOther;

  /// No description provided for @combineTitle.
  ///
  /// In en, this message translates to:
  /// **'There is data in both places'**
  String get combineTitle;

  /// No description provided for @combineText.
  ///
  /// In en, this message translates to:
  /// **'Your account already has data, and so does this device. You can add this device\'s data to the account. If both have the same transactions, they will be there twice.'**
  String get combineText;

  /// No description provided for @combineNotPossible.
  ///
  /// In en, this message translates to:
  /// **'Your account already has data, with a different main currency. To continue, this device\'s data must be removed. You can save a copy of it first, in the settings.'**
  String get combineNotPossible;

  /// No description provided for @combineAdd.
  ///
  /// In en, this message translates to:
  /// **'Add this device\'s data'**
  String get combineAdd;

  /// No description provided for @combineDrop.
  ///
  /// In en, this message translates to:
  /// **'Use the account only, and delete this device\'s data'**
  String get combineDrop;

  /// No description provided for @lastSync.
  ///
  /// In en, this message translates to:
  /// **'Last sync'**
  String get lastSync;

  /// No description provided for @syncNever.
  ///
  /// In en, this message translates to:
  /// **'Not yet'**
  String get syncNever;

  /// No description provided for @syncRunning.
  ///
  /// In en, this message translates to:
  /// **'Syncing…'**
  String get syncRunning;

  /// No description provided for @syncWaiting.
  ///
  /// In en, this message translates to:
  /// **'Changes not sent yet'**
  String get syncWaiting;

  /// No description provided for @syncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get syncNow;

  /// No description provided for @syncRefused.
  ///
  /// In en, this message translates to:
  /// **'Changes the server did not accept: {count}. They are only on this device.'**
  String syncRefused(String count);

  /// No description provided for @syncRetry.
  ///
  /// In en, this message translates to:
  /// **'Send again'**
  String get syncRetry;

  /// No description provided for @syncDrop.
  ///
  /// In en, this message translates to:
  /// **'Give them up'**
  String get syncDrop;

  /// No description provided for @syncDropText.
  ///
  /// In en, this message translates to:
  /// **'This device will then have what the server has. The refused changes are lost.'**
  String get syncDropText;

  /// No description provided for @problemOffline.
  ///
  /// In en, this message translates to:
  /// **'No connection to the server. It will try again by itself.'**
  String get problemOffline;

  /// No description provided for @problemOfflineNow.
  ///
  /// In en, this message translates to:
  /// **'No connection to the server. Try again later.'**
  String get problemOfflineNow;

  /// No description provided for @problemSignedOut.
  ///
  /// In en, this message translates to:
  /// **'Sync stopped. Sign in again to continue. Your data is safe on this device.'**
  String get problemSignedOut;

  /// No description provided for @problemNotInvited.
  ///
  /// In en, this message translates to:
  /// **'This address is not invited. Ask the owner of the server to add it.'**
  String get problemNotInvited;

  /// No description provided for @problemTooOld.
  ///
  /// In en, this message translates to:
  /// **'Update the app to sync. Until then it works on this device only.'**
  String get problemTooOld;

  /// No description provided for @problemServer.
  ///
  /// In en, this message translates to:
  /// **'The server has a problem: {details}'**
  String problemServer(String details);

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @signOutText.
  ///
  /// In en, this message translates to:
  /// **'Your data is removed from this device and stays in your account.'**
  String get signOutText;

  /// No description provided for @signOutWaiting.
  ///
  /// In en, this message translates to:
  /// **'Changes not sent yet: {count}. If you sign out now, they are lost for ever.'**
  String signOutWaiting(String count);

  /// No description provided for @signOutAnyway.
  ///
  /// In en, this message translates to:
  /// **'Sign out and lose them'**
  String get signOutAnyway;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete my account and data'**
  String get deleteAccount;

  /// No description provided for @deleteAccountText.
  ///
  /// In en, this message translates to:
  /// **'Everything is deleted from the server and this device, for ever. Other devices keep their copy until you sign out there. Encrypted backups keep it for up to 12 months. Save a copy first if you may need it.'**
  String get deleteAccountText;

  /// No description provided for @deleteForEver.
  ///
  /// In en, this message translates to:
  /// **'Delete for ever'**
  String get deleteForEver;

  /// No description provided for @startOver.
  ///
  /// In en, this message translates to:
  /// **'Delete everything and start over'**
  String get startOver;

  /// No description provided for @startOverText.
  ///
  /// In en, this message translates to:
  /// **'Everything on this device is deleted, for ever. There is no other copy unless you saved one.'**
  String get startOverText;

  /// No description provided for @members.
  ///
  /// In en, this message translates to:
  /// **'People who can join'**
  String get members;

  /// No description provided for @membersHelp.
  ///
  /// In en, this message translates to:
  /// **'Only these Google addresses can use your server. Tell them before they join: as its owner, you are able to read their data.'**
  String get membersHelp;

  /// No description provided for @memberAdd.
  ///
  /// In en, this message translates to:
  /// **'Invite someone'**
  String get memberAdd;

  /// No description provided for @memberEmail.
  ///
  /// In en, this message translates to:
  /// **'Google address'**
  String get memberEmail;

  /// No description provided for @memberEmailWrong.
  ///
  /// In en, this message translates to:
  /// **'Write a full address'**
  String get memberEmailWrong;

  /// No description provided for @memberOwner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get memberOwner;

  /// No description provided for @memberJoined.
  ///
  /// In en, this message translates to:
  /// **'Joined'**
  String get memberJoined;

  /// No description provided for @memberInvited.
  ///
  /// In en, this message translates to:
  /// **'Invited, not joined yet'**
  String get memberInvited;

  /// No description provided for @memberStopped.
  ///
  /// In en, this message translates to:
  /// **'Access stopped'**
  String get memberStopped;

  /// No description provided for @privacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get privacy;

  /// No description provided for @privacyText.
  ///
  /// In en, this message translates to:
  /// **'Your data is on your devices. If you sign in, a copy is also on the Dwaneeq server, so your devices can share it.\n\nOther users cannot read it. The server\'s owner could, because it is not encrypted there.\n\nThere are no ads and no tracking. The app asks a public service for exchange rates by date, and GitHub for the newest version. Neither gets any of your data.\n\nYou can save a copy of everything, and delete your account, at any time. Deleted data stays in encrypted backups for up to 12 months.'**
  String get privacyText;

  /// No description provided for @headsUpSwitch.
  ///
  /// In en, this message translates to:
  /// **'Tell me when spending is higher than usual'**
  String get headsUpSwitch;

  /// No description provided for @lockSwitch.
  ///
  /// In en, this message translates to:
  /// **'Lock with fingerprint'**
  String get lockSwitch;

  /// No description provided for @lockHelp.
  ///
  /// In en, this message translates to:
  /// **'Asks for your fingerprint, or the phone\'s PIN, when the app opens and after a minute away.'**
  String get lockHelp;

  /// No description provided for @lockHelpShort.
  ///
  /// In en, this message translates to:
  /// **'Your fingerprint, or the phone\'s PIN'**
  String get lockHelpShort;

  /// No description provided for @lockReason.
  ///
  /// In en, this message translates to:
  /// **'Unlock Dwaneeq'**
  String get lockReason;

  /// No description provided for @lockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Dwaneeq is locked'**
  String get lockedTitle;

  /// No description provided for @unlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get unlock;

  /// No description provided for @lockNoneOnPhone.
  ///
  /// In en, this message translates to:
  /// **'Set up a fingerprint or a screen lock in the phone\'s settings first.'**
  String get lockNoneOnPhone;

  /// No description provided for @shortcuts.
  ///
  /// In en, this message translates to:
  /// **'One tap'**
  String get shortcuts;

  /// No description provided for @shortcutsHelp.
  ///
  /// In en, this message translates to:
  /// **'Tap to save it today. Hold for more.'**
  String get shortcutsHelp;

  /// No description provided for @shortcutOffer.
  ///
  /// In en, this message translates to:
  /// **'You log \"{name}\" often. Save it with one tap from now on?'**
  String shortcutOffer(String name);

  /// No description provided for @shortcutMake.
  ///
  /// In en, this message translates to:
  /// **'Add a shortcut'**
  String get shortcutMake;

  /// No description provided for @shortcutAmountOnce.
  ///
  /// In en, this message translates to:
  /// **'Save with another amount'**
  String get shortcutAmountOnce;

  /// No description provided for @shortcutAmount.
  ///
  /// In en, this message translates to:
  /// **'Change its amount'**
  String get shortcutAmount;

  /// No description provided for @shortcutPin.
  ///
  /// In en, this message translates to:
  /// **'Keep it first'**
  String get shortcutPin;

  /// No description provided for @shortcutUnpin.
  ///
  /// In en, this message translates to:
  /// **'Do not keep it first'**
  String get shortcutUnpin;

  /// No description provided for @noThanks.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get noThanks;

  /// No description provided for @changeSelected.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get changeSelected;

  /// No description provided for @changeSelectedHelp.
  ///
  /// In en, this message translates to:
  /// **'What does not fit a transaction stays as it is there.'**
  String get changeSelectedHelp;

  /// No description provided for @changedCount.
  ///
  /// In en, this message translates to:
  /// **'Changed: {count}'**
  String changedCount(String count);

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @exportCsv.
  ///
  /// In en, this message translates to:
  /// **'Save as a table (CSV)'**
  String get exportCsv;

  /// No description provided for @wishes.
  ///
  /// In en, this message translates to:
  /// **'Things I want'**
  String get wishes;

  /// No description provided for @wishAdd.
  ///
  /// In en, this message translates to:
  /// **'Add to what I want'**
  String get wishAdd;

  /// No description provided for @wishName.
  ///
  /// In en, this message translates to:
  /// **'What is it?'**
  String get wishName;

  /// No description provided for @wishDone.
  ///
  /// In en, this message translates to:
  /// **'I bought it'**
  String get wishDone;

  /// No description provided for @wishLeft.
  ///
  /// In en, this message translates to:
  /// **'{amount} left after it'**
  String wishLeft(String amount);

  /// No description provided for @wishShort.
  ///
  /// In en, this message translates to:
  /// **'{amount} missing'**
  String wishShort(String amount);

  /// No description provided for @scheduleOffer.
  ///
  /// In en, this message translates to:
  /// **'These come every month. Add them, so they are counted before they are due.'**
  String get scheduleOffer;

  /// No description provided for @calendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get calendar;

  /// No description provided for @calendarNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing is planned on this day'**
  String get calendarNothing;

  /// No description provided for @subcategories.
  ///
  /// In en, this message translates to:
  /// **'Inside the categories'**
  String get subcategories;

  /// No description provided for @noSubcategory.
  ///
  /// In en, this message translates to:
  /// **'Without a subcategory'**
  String get noSubcategory;

  /// No description provided for @foreignIncome.
  ///
  /// In en, this message translates to:
  /// **'Income in foreign currency'**
  String get foreignIncome;

  /// No description provided for @conversions.
  ///
  /// In en, this message translates to:
  /// **'Changing foreign money'**
  String get conversions;

  /// No description provided for @conversionsHelp.
  ///
  /// In en, this message translates to:
  /// **'What arrived, compared with the market rate of each day.'**
  String get conversionsHelp;

  /// No description provided for @conversionRate.
  ///
  /// In en, this message translates to:
  /// **'Your rate'**
  String get conversionRate;

  /// No description provided for @conversionMarket.
  ///
  /// In en, this message translates to:
  /// **'Market rate'**
  String get conversionMarket;

  /// No description provided for @conversionLost.
  ///
  /// In en, this message translates to:
  /// **'Lost to the rate and fees'**
  String get conversionLost;

  /// No description provided for @conversionWon.
  ///
  /// In en, this message translates to:
  /// **'Better than the market'**
  String get conversionWon;

  /// No description provided for @prices.
  ///
  /// In en, this message translates to:
  /// **'How prices changed'**
  String get prices;

  /// No description provided for @pricesItem.
  ///
  /// In en, this message translates to:
  /// **'Item'**
  String get pricesItem;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About Dwaneeq'**
  String get about;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version {number}'**
  String version(String number);

  /// No description provided for @updateCheck.
  ///
  /// In en, this message translates to:
  /// **'Check for a new version'**
  String get updateCheck;

  /// No description provided for @updateGet.
  ///
  /// In en, this message translates to:
  /// **'Download version {number}'**
  String updateGet(String number);

  /// No description provided for @updateInstall.
  ///
  /// In en, this message translates to:
  /// **'Update to version {number}'**
  String updateInstall(String number);

  /// No description provided for @updateAskTitle.
  ///
  /// In en, this message translates to:
  /// **'Update to version {number}?'**
  String updateAskTitle(String number);

  /// No description provided for @updateAskText.
  ///
  /// In en, this message translates to:
  /// **'Dwaneeq will close, install the new version and open again. Your data stays as it is.'**
  String get updateAskText;

  /// No description provided for @updateNow.
  ///
  /// In en, this message translates to:
  /// **'Update now'**
  String get updateNow;

  /// No description provided for @updateDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading the update: {percent}%'**
  String updateDownloading(String percent);

  /// No description provided for @updateFailed.
  ///
  /// In en, this message translates to:
  /// **'The update could not be downloaded. Try again, or download it from the website.'**
  String get updateFailed;

  /// No description provided for @updateAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow Dwaneeq to install apps, then tap Update again.'**
  String get updateAllow;

  /// No description provided for @updateFromSite.
  ///
  /// In en, this message translates to:
  /// **'Download from the website'**
  String get updateFromSite;

  /// No description provided for @updateNone.
  ///
  /// In en, this message translates to:
  /// **'No newer version was found'**
  String get updateNone;

  /// No description provided for @licences.
  ///
  /// In en, this message translates to:
  /// **'Licences'**
  String get licences;

  /// No description provided for @foreignMoney.
  ///
  /// In en, this message translates to:
  /// **'Foreign money'**
  String get foreignMoney;

  /// No description provided for @foreignHelp.
  ///
  /// In en, this message translates to:
  /// **'Not counted above. Its value at the latest rate:'**
  String get foreignHelp;

  /// No description provided for @lastsTitle.
  ///
  /// In en, this message translates to:
  /// **'How long will it last?'**
  String get lastsTitle;

  /// No description provided for @lastsDays.
  ///
  /// In en, this message translates to:
  /// **'About {count} days, at your usual spending'**
  String lastsDays(String count);

  /// No description provided for @lastsYear.
  ///
  /// In en, this message translates to:
  /// **'More than a year, at your usual spending'**
  String get lastsYear;

  /// No description provided for @usualPerDay.
  ///
  /// In en, this message translates to:
  /// **'Your usual day'**
  String get usualPerDay;

  /// No description provided for @lastsLater.
  ///
  /// In en, this message translates to:
  /// **'This appears after 4 weeks of use, with transactions on at least 20 days.'**
  String get lastsLater;

  /// No description provided for @affordTitle.
  ///
  /// In en, this message translates to:
  /// **'Can I afford it?'**
  String get affordTitle;

  /// No description provided for @price.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get price;

  /// No description provided for @leftAfter.
  ///
  /// In en, this message translates to:
  /// **'Left after it'**
  String get leftAfter;

  /// No description provided for @headsUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Higher than usual'**
  String get headsUpTitle;

  /// No description provided for @usually.
  ///
  /// In en, this message translates to:
  /// **'{amount}, usually {usual} by this day'**
  String usually(String amount, String usual);

  /// No description provided for @swap.
  ///
  /// In en, this message translates to:
  /// **'Swap'**
  String get swap;

  /// No description provided for @ratesDate.
  ///
  /// In en, this message translates to:
  /// **'Rates updated on'**
  String get ratesDate;

  /// No description provided for @ratesFresh.
  ///
  /// In en, this message translates to:
  /// **'Up to date'**
  String get ratesFresh;

  /// No description provided for @ratesOld.
  ///
  /// In en, this message translates to:
  /// **'Not updated. Connect to the internet and try again.'**
  String get ratesOld;

  /// No description provided for @ratesNone.
  ///
  /// In en, this message translates to:
  /// **'No rates yet'**
  String get ratesNone;

  /// No description provided for @update.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get update;

  /// No description provided for @look.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get look;

  /// No description provided for @dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get dark;

  /// No description provided for @light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get light;

  /// No description provided for @likeDevice.
  ///
  /// In en, this message translates to:
  /// **'Like the phone'**
  String get likeDevice;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @black.
  ///
  /// In en, this message translates to:
  /// **'Black'**
  String get black;

  /// No description provided for @grey.
  ///
  /// In en, this message translates to:
  /// **'Grey'**
  String get grey;

  /// No description provided for @blue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get blue;

  /// No description provided for @green.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get green;

  /// No description provided for @purple.
  ///
  /// In en, this message translates to:
  /// **'Purple'**
  String get purple;

  /// No description provided for @red.
  ///
  /// In en, this message translates to:
  /// **'Red'**
  String get red;

  /// No description provided for @yellow.
  ///
  /// In en, this message translates to:
  /// **'Yellow'**
  String get yellow;

  /// No description provided for @myData.
  ///
  /// In en, this message translates to:
  /// **'Your data'**
  String get myData;

  /// No description provided for @categories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categories;

  /// No description provided for @people.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get people;

  /// No description provided for @backup.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get backup;

  /// No description provided for @backupHelp.
  ///
  /// In en, this message translates to:
  /// **'The file has all your data and is not encrypted. Keep it somewhere private.'**
  String get backupHelp;

  /// No description provided for @export.
  ///
  /// In en, this message translates to:
  /// **'Save a copy'**
  String get export;

  /// No description provided for @importFile.
  ///
  /// In en, this message translates to:
  /// **'Open a copy'**
  String get importFile;

  /// No description provided for @importAdd.
  ///
  /// In en, this message translates to:
  /// **'Add it'**
  String get importAdd;

  /// No description provided for @exported.
  ///
  /// In en, this message translates to:
  /// **'The copy was saved'**
  String get exported;

  /// No description provided for @importTitle.
  ///
  /// In en, this message translates to:
  /// **'Add this data?'**
  String get importTitle;

  /// No description provided for @importText.
  ///
  /// In en, this message translates to:
  /// **'New transactions: {entries}. Already here: {present}. Nothing you have is changed.'**
  String importText(String entries, String present);

  /// No description provided for @importNothing.
  ///
  /// In en, this message translates to:
  /// **'Everything in this file is already here'**
  String get importNothing;

  /// No description provided for @imported.
  ///
  /// In en, this message translates to:
  /// **'The data was added'**
  String get imported;

  /// No description provided for @problemFile.
  ///
  /// In en, this message translates to:
  /// **'This is not a Dwaneeq copy, or it is damaged'**
  String get problemFile;

  /// No description provided for @problemFileNew.
  ///
  /// In en, this message translates to:
  /// **'This copy is from a newer version. Update the app.'**
  String get problemFileNew;

  /// No description provided for @problemFileCurrency.
  ///
  /// In en, this message translates to:
  /// **'This copy has a different main currency'**
  String get problemFileCurrency;

  /// No description provided for @problemFileRows.
  ///
  /// In en, this message translates to:
  /// **'Nothing was added: {count} rows in the file are wrong'**
  String problemFileRows(String count);

  /// No description provided for @problemCurrencyFixed.
  ///
  /// In en, this message translates to:
  /// **'It cannot be changed after the first transaction'**
  String get problemCurrencyFixed;

  /// No description provided for @problemCurrencyWallet.
  ///
  /// In en, this message translates to:
  /// **'Empty the opening balance of your other wallets first'**
  String get problemCurrencyWallet;

  /// No description provided for @currencyEgp.
  ///
  /// In en, this message translates to:
  /// **'Egyptian pound'**
  String get currencyEgp;

  /// No description provided for @currencyUsd.
  ///
  /// In en, this message translates to:
  /// **'US dollar'**
  String get currencyUsd;

  /// No description provided for @currencySar.
  ///
  /// In en, this message translates to:
  /// **'Saudi riyal'**
  String get currencySar;

  /// No description provided for @currencyAed.
  ///
  /// In en, this message translates to:
  /// **'UAE dirham'**
  String get currencyAed;

  /// No description provided for @currencyEur.
  ///
  /// In en, this message translates to:
  /// **'Euro'**
  String get currencyEur;

  /// No description provided for @currencyGbp.
  ///
  /// In en, this message translates to:
  /// **'British pound'**
  String get currencyGbp;

  /// No description provided for @currencyKwd.
  ///
  /// In en, this message translates to:
  /// **'Kuwaiti dinar'**
  String get currencyKwd;
}

class _TextsDelegate extends LocalizationsDelegate<Texts> {
  const _TextsDelegate();

  @override
  Future<Texts> load(Locale locale) {
    return SynchronousFuture<Texts>(lookupTexts(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_TextsDelegate old) => false;
}

Texts lookupTexts(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return TextsAr();
    case 'en':
      return TextsEn();
  }

  throw FlutterError(
    'Texts.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
