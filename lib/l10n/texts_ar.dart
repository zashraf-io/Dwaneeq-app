// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'texts.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class TextsAr extends Texts {
  TextsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'دوانيق';

  @override
  String get add => 'إضافة';

  @override
  String get home => 'الرئيسية';

  @override
  String get history => 'السجل';

  @override
  String get save => 'حفظ';

  @override
  String get cancel => 'إلغاء';

  @override
  String get delete => 'حذف';

  @override
  String get undo => 'تراجع';

  @override
  String get saved => 'تم الحفظ';

  @override
  String get deleted => 'تم الحذف';

  @override
  String get newItem => 'جديد';

  @override
  String get none => 'بدون';

  @override
  String get today => 'اليوم';

  @override
  String get yesterday => 'أمس';

  @override
  String get otherDay => 'يوم آخر';

  @override
  String get amount => 'المبلغ';

  @override
  String get note => 'ملاحظة';

  @override
  String get category => 'البند';

  @override
  String get subcategory => 'البند الفرعي';

  @override
  String get wallet => 'المحفظة';

  @override
  String get person => 'الشخص';

  @override
  String get date => 'التاريخ';

  @override
  String get expense => 'نفقة';

  @override
  String get income => 'دخل';

  @override
  String get transfer => 'تحويل';

  @override
  String get debt => 'سلف ودين';

  @override
  String get refund => 'استرداد';

  @override
  String get refundHelp => 'فلوس رجعت لك عن شيء اشتريته. تُخصم من نفقاتك.';

  @override
  String get fromWallet => 'من';

  @override
  String get toWallet => 'إلى';

  @override
  String get arrivedAmount => 'المبلغ الذي وصل';

  @override
  String get fee => 'الرسوم (اختياري)';

  @override
  String get feeNote => 'رسوم';

  @override
  String rate(String from, String to) {
    return 'سعر 1 $from بالـ$to';
  }

  @override
  String get given => 'أعطيت';

  @override
  String get received => 'أخذت';

  @override
  String get forgivenByMe => 'سامحت';

  @override
  String get forgivenToMe => 'سامحني';

  @override
  String get givenHelp => 'سلّفت، أو رددت ما عليك.';

  @override
  String get receivedHelp => 'استلفت، أو رجعت لك فلوسك.';

  @override
  String get forgivenByMeHelp => 'لن يردّها. تُحسب من نفقاتك.';

  @override
  String get forgivenToMeHelp => 'لن تردّها. تُحسب دخلًا.';

  @override
  String get currency => 'العملة';

  @override
  String get willItReturn => 'هيرجعوا؟';

  @override
  String get returnsNone => 'لا، هي له';

  @override
  String get returnsAll => 'نعم، كلها';

  @override
  String get returnsPart => 'نعم، نصيبه';

  @override
  String get myPart => 'نصيبي أنا';

  @override
  String get addPerson => 'لشخص';

  @override
  String get newCategory => 'بند جديد';

  @override
  String get newSubcategory => 'بند فرعي جديد';

  @override
  String get newPerson => 'شخص جديد';

  @override
  String get name => 'الاسم';

  @override
  String get alreadyThere => 'موجود بالفعل:';

  @override
  String get create => 'إنشاء';

  @override
  String get duplicateTitle => 'مسجّل من قبل';

  @override
  String get duplicateText => 'نفس المبلغ محفوظ لهذا اليوم. هل تضيفه مرة أخرى؟';

  @override
  String get addAgain => 'إضافة مرة أخرى';

  @override
  String get todaysEntries => 'المسجّل اليوم';

  @override
  String get nothingToday => 'لم تسجّل شيئًا اليوم';

  @override
  String get nothingYet =>
      'لا يوجد شيء بعد. ستظهر هنا نفقاتك ودخلك يومًا بيوم.';

  @override
  String get search => 'بحث في الملاحظات والبنود والأشخاص';

  @override
  String get noResults => 'لا توجد نتائج';

  @override
  String get edit => 'تعديل';

  @override
  String get cannotEdit => 'هذه المجموعة يمكن حذفها فقط من هنا.';

  @override
  String get unsorted => 'بدون بند';

  @override
  String get unrecorded => 'غير مسجّل';

  @override
  String get correction => 'تصحيح الرصيد';

  @override
  String get onlyInReports => 'سجل قديم، ليس في أي محفظة';

  @override
  String ofWhichMine(String amount) {
    return 'منها $amount لي';
  }

  @override
  String withFee(String amount) {
    return 'رسوم $amount';
  }

  @override
  String get inWallets => 'في محافظك';

  @override
  String get notYours => 'ليست لك';

  @override
  String get reallyYours => 'لك فعلًا';

  @override
  String get wallets => 'المحافظ';

  @override
  String get addWallet => 'إضافة محفظة';

  @override
  String get defaultWallet => 'الأساسية';

  @override
  String get makeDefault => 'اجعلها الأساسية';

  @override
  String get correctBalance => 'تصحيح الرصيد';

  @override
  String get realBalance => 'الموجود فيها فعلًا الآن';

  @override
  String willRecordDown(String amount) {
    return 'سيُحفظ $amount كنفقة غير مسجّلة.';
  }

  @override
  String willRecordUp(String amount) {
    return 'سيُضاف $amount كتصحيح، ولا يُحسب دخلًا.';
  }

  @override
  String get debts => 'الأشخاص';

  @override
  String get owesYou => 'عليه لك';

  @override
  String get youOwe => 'له عليك';

  @override
  String get thisMonth => 'هذا الشهر';

  @override
  String get spending => 'النفقات';

  @override
  String get walletName => 'اسم المحفظة';

  @override
  String get walletType => 'النوع';

  @override
  String get typeCash => 'كاش';

  @override
  String get typeCard => 'كارت';

  @override
  String get typeBank => 'بنك';

  @override
  String get typeOnline => 'إلكترونية';

  @override
  String get openingBalance => 'الموجود فيها الآن';

  @override
  String get welcome => 'أين فلوسك؟';

  @override
  String get welcomeText =>
      'أضف كل مكان فيه فلوسك، واكتب الموجود فيه الآن. يمكنك إضافة غيره لاحقًا.';

  @override
  String get mainCurrency => 'العملة الأساسية';

  @override
  String get mainCurrencyHelp =>
      'تُستخدم في التقارير، ولا يمكن تغييرها بعد أول تسجيل.';

  @override
  String get cashName => 'كاش';

  @override
  String get start => 'ابدأ';

  @override
  String get language => 'اللغة';

  @override
  String get remove => 'إزالة';

  @override
  String get problemAmount => 'اكتب مبلغًا أكبر من صفر';

  @override
  String get problemNumber => 'اكتب رقمًا';

  @override
  String get problemArrived => 'اكتب المبلغ الذي وصل';

  @override
  String get problemRate => 'لا يوجد سعر محفوظ بعد. اتصل بالإنترنت أو اكتبه.';

  @override
  String get problemPerson => 'اختر الشخص';

  @override
  String get problemWallet => 'اختر محفظة';

  @override
  String get problemToWallet => 'اختر المحفظة التي وصل إليها';

  @override
  String get problemPart => 'نصيبك يجب أن يكون أقل من المبلغ كله';

  @override
  String get problemName => 'اكتب اسمًا';

  @override
  String get problemNameTaken => 'هذا الاسم مستخدم';

  @override
  String get problemFuture => 'التاريخ في المستقبل';

  @override
  String get problemOther => 'لم يتم الحفظ. راجع البيانات وحاول مرة أخرى.';

  @override
  String get openFailed => 'تعذّر فتح بياناتك';

  @override
  String get openFailedText =>
      'لم يُحذف شيء. لا تحذف التطبيق، لأن ذلك يمسح بياناتك.';

  @override
  String get openTooNew => 'بياناتك محفوظة بإصدار أحدث. حدّث التطبيق.';

  @override
  String get addTitle => 'إضافة عملية';

  @override
  String get homeTitle => 'الصفحة الرئيسية';

  @override
  String get menu => 'القائمة';

  @override
  String get stats => 'إحصائيات';

  @override
  String get statsTitle => 'إحصائياتك!';

  @override
  String get plan => 'المتاح للصرف';

  @override
  String get settings => 'الإعدادات';

  @override
  String get calculator => 'حاسبة العملات';

  @override
  String get clear => 'مسح';

  @override
  String get close => 'إغلاق';

  @override
  String get monthBalance => 'رصيدك للشهر الحالي';

  @override
  String get net => 'الصافي';

  @override
  String get remaining => 'المتاح للصرف';

  @override
  String get monthCategories => 'توزيع النفقات للشهر';

  @override
  String get rangeSpendingTitle => 'أين ذهبت الأموال';

  @override
  String get rangeIncomeTitle => 'من أين جاء الدخل';

  @override
  String get noIncomeYet => 'لا يوجد دخل في هذه الفترة';

  @override
  String get lastMonth => 'الشهر الماضي';

  @override
  String get thisYear => 'هذه السنة';

  @override
  String get otherDates => 'تواريخ أخرى';

  @override
  String get showSubcategories => 'إظهار الفئات الفرعية';

  @override
  String get noSpendingYet => 'لا توجد نفقات بعد';

  @override
  String get recent => 'المعاملات الحديثة';

  @override
  String get viewAll => 'عرض الكل';

  @override
  String get totalIncome => 'الدخل الكلي';

  @override
  String get totalSpending => 'النفقات الكلية';

  @override
  String get barTitle => 'الدخل والنفقات على مدار الشهور';

  @override
  String get barHelp => 'اضغط على شهر لترى تفاصيله.';

  @override
  String get month => 'الشهر';

  @override
  String get exchangeGain => 'فرق سعر العملة';

  @override
  String get forgivenDebts => 'ديون سامحت فيها';

  @override
  String get spentOnPeople => 'نفقات على الأشخاص';

  @override
  String get filterAll => 'الكل';

  @override
  String get filterKind => 'النوع';

  @override
  String get dateFrom => 'من تاريخ';

  @override
  String get dateTo => 'إلى تاريخ';

  @override
  String get clearFilters => 'إلغاء الفلاتر';

  @override
  String get filters => 'الفلاتر';

  @override
  String entryCount(String count) {
    return 'عدد العمليات: $count';
  }

  @override
  String selectedCount(String count) {
    return 'المحدد: $count';
  }

  @override
  String get deleteSelected => 'حذف المحدد';

  @override
  String get selectHelp => 'اضغط مطولًا على عملية لتحديد أكثر من واحدة.';

  @override
  String thisRate(String from, String rate, String to) {
    return '1 $from = $rate $to';
  }

  @override
  String rateOfDay(String date) {
    return 'سعر يوم $date';
  }

  @override
  String rateEstimate(String date) {
    return 'سعر يوم $date. سيُصحَّح وحده عندما يصل سعر اليوم الصحيح.';
  }

  @override
  String get rateSaved => 'محفوظ مع هذه العملية';

  @override
  String get rateLoading => 'جاري جلب السعر…';

  @override
  String get otherRate => 'سعر آخر';

  @override
  String get dayRate => 'استخدم سعر اليوم';

  @override
  String get balanceNow => 'الآن';

  @override
  String get balanceAfter => 'بعد الحفظ';

  @override
  String get settled => 'لا شيء بينكما';

  @override
  String theyOwe(String amount) {
    return 'عليه لك $amount';
  }

  @override
  String youOweAmount(String amount) {
    return 'له عليك $amount';
  }

  @override
  String allOfIt(String amount) {
    return 'المبلغ كله: $amount';
  }

  @override
  String problemForgiveNone(String name) {
    return '$name ليس عليه لك شيء لتسامحه فيه. إن كنت أعطيته فلوسًا فسجّلها أولًا بـ«أعطيت».';
  }

  @override
  String problemForgivenNone(String name) {
    return 'ليس عليك شيء لـ$name. إن كنت أخذت منه فلوسًا فسجّلها أولًا بـ«أخذت».';
  }

  @override
  String problemForgiveMore(String amount) {
    return 'المبلغ أكبر من الدين، وهو $amount';
  }

  @override
  String get paidBack => 'ردّ الفلوس';

  @override
  String get forgive => 'سامحه';

  @override
  String get personEntries => 'العمليات';

  @override
  String get iPaidBack => 'رددت الفلوس';

  @override
  String get rename => 'تغيير الاسم';

  @override
  String get archive => 'إخفاء';

  @override
  String get unarchive => 'إظهار';

  @override
  String get archived => 'مخفي';

  @override
  String get mergeInto => 'دمج في بند آخر';

  @override
  String get mergeHelp =>
      'تنتقل كل عملياته إلى البند الذي تختاره. لا يمكن التراجع عن الدمج.';

  @override
  String get problemInUse => 'تم استخدامه من قبل، لذلك يمكن إخفاؤه فقط.';

  @override
  String get problemMerge => 'لا يمكن دمج هذين البندين';

  @override
  String get problemBuiltIn => 'هذا البند من التطبيق ولا يمكن تغييره.';

  @override
  String get transferFees => 'رسوم التحويل';

  @override
  String get problemDefaultWallet => 'اجعل محفظة أخرى هي الأساسية أولًا';

  @override
  String get billsLeft => 'فواتير باقية هذا الشهر';

  @override
  String get foreignBills => 'مستحق أيضًا هذا الشهر بعملات أخرى:';

  @override
  String nextBills(String amount, String date) {
    return 'فواتير الشهر القادم: $amount، من $date';
  }

  @override
  String get schedules => 'العمليات المتكررة';

  @override
  String get schedulesHelp =>
      'أضف ما يتكرر، مثل اشتراك أو فاتورة النت أو المصروف. عندما يأتي موعده يسألك التطبيق لتأكيده.';

  @override
  String get newSchedule => 'عملية متكررة جديدة';

  @override
  String get dueTitle => 'في انتظار تأكيدك';

  @override
  String moreDue(String count) {
    return '$count أخرى';
  }

  @override
  String get confirm => 'تأكيد';

  @override
  String get postpone => 'تأجيل';

  @override
  String get skip => 'تخطي';

  @override
  String get postponed => 'تم التأجيل';

  @override
  String get skipped => 'تم التخطي';

  @override
  String get confirmNext => 'تأكيد القادمة الآن';

  @override
  String get skipNext => 'تخطي القادمة';

  @override
  String get deleteScheduleText =>
      'لن يُطلب تأكيدها مرة أخرى. ما تم حفظه يبقى كما هو.';

  @override
  String get ended => 'انتهت';

  @override
  String get automatic => 'تلقائي';

  @override
  String get everyDay => 'كل يوم';

  @override
  String get everyWeek => 'كل أسبوع';

  @override
  String get everyMonth => 'كل شهر';

  @override
  String everyDays(String count) {
    return 'كل $count يوم';
  }

  @override
  String everyWeeks(String count) {
    return 'كل $count أسبوع';
  }

  @override
  String everyMonths(String count) {
    return 'كل $count شهر';
  }

  @override
  String get repeats => 'التكرار';

  @override
  String get every => 'كل';

  @override
  String get unitDay => 'يوم';

  @override
  String get unitWeek => 'أسبوع';

  @override
  String get unitMonth => 'شهر';

  @override
  String get firstTime => 'أول موعد';

  @override
  String get lastTime => 'آخر موعد';

  @override
  String get noEnd => 'بدون نهاية';

  @override
  String missedDates(String count) {
    return '$count مواعيد سابقة ستنتظر تأكيدك';
  }

  @override
  String get amountFixed => 'ثابت';

  @override
  String get amountAverage => 'متوسط';

  @override
  String get amountLast => 'مثل آخر مرة';

  @override
  String get amountFixedHelp => 'توقّع هذا المبلغ كل مرة';

  @override
  String get amountAverageHelp => 'توقّع متوسط آخر ثلاث مرات';

  @override
  String get amountLastHelp => 'توقّع آخر مبلغ';

  @override
  String get saveAutomatically => 'احفظها بدون سؤال';

  @override
  String get saveAutomaticallyHelp => 'في موعدها، عند فتح التطبيق بعده';

  @override
  String savedAutomatically(String names) {
    return 'تم الحفظ تلقائيًا: $names';
  }

  @override
  String get problemEvery => 'اكتب رقمًا صحيحًا';

  @override
  String get problemSchedule => 'هذه التفاصيل لا تتوافق معًا';

  @override
  String get problemScheduleStart =>
      'اختر أول موعد بعد المواعيد التي أكدتها أو تخطيتها';

  @override
  String get withForm => 'بالأزرار';

  @override
  String get asNotes => 'كتابة';

  @override
  String get notesHint => 'نفقات 12/3\n20ج قهوة\n76ج مواصلات\n100ج دخل مصروف';

  @override
  String get notesHelp =>
      'كل عملية في سطر كما تكتب في ملاحظاتك. التاريخ للسطور التي تحته. لا يُحفظ شيء قبل مراجعتك.';

  @override
  String get oldNotes => 'ملاحظات قديمة';

  @override
  String get oldNotesHelp => 'تُحسب في التقارير ولا تغيّر أرصدة المحافظ';

  @override
  String get review => 'مراجعة';

  @override
  String get notesEmpty => 'لا يوجد شيء للحفظ';

  @override
  String toCheck(String count) {
    return 'تحتاج مراجعة: $count';
  }

  @override
  String allOf(String count) {
    return 'الكل: $count';
  }

  @override
  String saveAll(String count) {
    return 'حفظ الكل ($count)';
  }

  @override
  String savedCount(String count) {
    return 'تم حفظ $count';
  }

  @override
  String checkFirst(String count) {
    return 'راجع السطور المحددة أولًا ($count)';
  }

  @override
  String get isRight => 'صحيح';

  @override
  String get done => 'تم';

  @override
  String get leaveOut => 'استبعاد';

  @override
  String get noAmount => 'بدون مبلغ';

  @override
  String didYouMean(String word) {
    return 'هل تقصد “$word”؟';
  }

  @override
  String learnedWhy(String category, String count) {
    return '$category: اخترته $count مرات لنفس الكلام';
  }

  @override
  String get doubtNoAmount => 'المبلغ غير واضح';

  @override
  String get doubtNumbers => 'يوجد رقم آخر أو وحدة قياس في السطر';

  @override
  String get doubtCurrency => 'العملة غير معروفة';

  @override
  String get doubtWallet => 'اختر المحفظة';

  @override
  String get doubtMoves => 'هل هذا سلف أو استرداد أو تحويل؟';

  @override
  String get doubtIncome => 'هل هذا دخل؟';

  @override
  String doubtUnusual(String amount) {
    return 'المعتاد حوالي $amount';
  }

  @override
  String get doubtDate => 'تأكد من التاريخ';

  @override
  String get doubtIncomplete => 'توجد بيانات ناقصة';

  @override
  String get nightTitle => 'الساعة بعد منتصف الليل. تسجّل لأي يوم؟';

  @override
  String get reminder => 'تذكير المساء';

  @override
  String get reminderOn => 'ذكّرني بالتسجيل';

  @override
  String get reminderHelp =>
      'إشعار واحد في اليوم: ما سجّلته، والمعتاد الذي لم تسجّله، وما ينتظر تأكيدك. بدون أي مبالغ.';

  @override
  String get reminderNotAllowed => 'اسمح بإشعارات دوانيق من إعدادات الهاتف';

  @override
  String get reminderTitle => 'دوانيق';

  @override
  String get reminderNothing => 'لم تسجّل شيئًا اليوم بعد';

  @override
  String reminderLogged(String count) {
    return 'سجّلت اليوم: $count';
  }

  @override
  String reminderMissing(String names) {
    return 'معتاد اليوم ولم تسجّله: $names';
  }

  @override
  String reminderDue(String names) {
    return 'في انتظار تأكيدك: $names';
  }

  @override
  String get account => 'الحساب';

  @override
  String get accountHelp =>
      'سجّل الدخول لتستخدم بياناتك على الهاتف والكمبيوتر، مع نسخة على الإنترنت. بدون حساب، بياناتك على هذا الجهاز فقط.';

  @override
  String get signInShort => 'تستخدم دوانيق على جهاز آخر؟';

  @override
  String get signIn => 'تسجيل الدخول بحساب Google';

  @override
  String get signInAgain => 'تسجيل الدخول مرة أخرى';

  @override
  String get signingIn => 'جارٍ تسجيل الدخول…';

  @override
  String get signInBrowser => 'أكمل في المتصفح ثم ارجع هنا';

  @override
  String signInStopped(String details) {
    return 'لم يتم تسجيل الدخول. $details';
  }

  @override
  String get signInOther =>
      'هذا الجهاز يستخدم حسابًا آخر. سجّل الخروج منه أولًا.';

  @override
  String get combineTitle => 'توجد بيانات في المكانين';

  @override
  String get combineText =>
      'حسابك فيه بيانات، وهذا الجهاز أيضًا. يمكنك إضافة بيانات الجهاز إلى الحساب. إذا كانت نفس العمليات في المكانين، ستظهر مرتين.';

  @override
  String get combineNotPossible =>
      'حسابك فيه بيانات بعملة أساسية مختلفة. للمتابعة يجب حذف بيانات هذا الجهاز. يمكنك حفظ نسخة منها أولًا من الإعدادات.';

  @override
  String get combineAdd => 'أضف بيانات هذا الجهاز';

  @override
  String get combineDrop => 'استخدم الحساب فقط واحذف بيانات هذا الجهاز';

  @override
  String get lastSync => 'آخر مزامنة';

  @override
  String get syncNever => 'لم تتم بعد';

  @override
  String get syncRunning => 'جارٍ المزامنة…';

  @override
  String get syncWaiting => 'تغييرات لم تُرسل بعد';

  @override
  String get syncNow => 'مزامنة الآن';

  @override
  String syncRefused(String count) {
    return 'تغييرات لم يقبلها الخادم: $count. هي على هذا الجهاز فقط.';
  }

  @override
  String get syncRetry => 'إرسال مرة أخرى';

  @override
  String get syncDrop => 'التخلي عنها';

  @override
  String get syncDropText =>
      'سيصبح على هذا الجهاز ما هو على الخادم. ستضيع التغييرات المرفوضة.';

  @override
  String get problemOffline => 'لا يوجد اتصال بالخادم. سيحاول مرة أخرى وحده.';

  @override
  String get problemOfflineNow => 'لا يوجد اتصال بالخادم. حاول لاحقًا.';

  @override
  String get problemSignedOut =>
      'توقفت المزامنة. سجّل الدخول مرة أخرى للمتابعة. بياناتك محفوظة على هذا الجهاز.';

  @override
  String get problemNotInvited =>
      'هذا البريد غير مدعو. اطلب من صاحب الخادم إضافته.';

  @override
  String get problemTooOld =>
      'حدّث التطبيق لتعود المزامنة. حتى ذلك الحين يعمل على هذا الجهاز فقط.';

  @override
  String problemServer(String details) {
    return 'توجد مشكلة في الخادم: $details';
  }

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String get signOutText => 'ستُحذف بياناتك من هذا الجهاز وتبقى في حسابك.';

  @override
  String signOutWaiting(String count) {
    return 'تغييرات لم تُرسل بعد: $count. إذا خرجت الآن ستضيع نهائيًا.';
  }

  @override
  String get signOutAnyway => 'الخروج وفقدانها';

  @override
  String get deleteAccount => 'حذف حسابي وبياناتي';

  @override
  String get deleteAccountText =>
      'سيُحذف كل شيء من الخادم ومن هذا الجهاز نهائيًا. تبقى نسخة على أجهزتك الأخرى حتى تسجّل الخروج منها. وتبقى في النسخ المشفّرة حتى 12 شهرًا. احفظ نسخة أولًا إذا كنت قد تحتاجها.';

  @override
  String get deleteForEver => 'حذف نهائي';

  @override
  String get startOver => 'حذف كل شيء والبدء من جديد';

  @override
  String get startOverText =>
      'سيُحذف كل ما على هذا الجهاز نهائيًا. لا توجد نسخة أخرى إلا إذا حفظت واحدة.';

  @override
  String get members => 'من يمكنه الانضمام';

  @override
  String get membersHelp =>
      'فقط هذه العناوين يمكنها استخدام خادمك. أخبرهم قبل الانضمام: بصفتك صاحبه، يمكنك قراءة بياناتهم.';

  @override
  String get memberAdd => 'دعوة شخص';

  @override
  String get memberEmail => 'عنوان Google';

  @override
  String get memberEmailWrong => 'اكتب عنوانًا كاملًا';

  @override
  String get memberOwner => 'صاحب الخادم';

  @override
  String get memberJoined => 'انضم';

  @override
  String get memberInvited => 'مدعو ولم ينضم بعد';

  @override
  String get memberStopped => 'الوصول موقوف';

  @override
  String get privacy => 'الخصوصية';

  @override
  String get privacyText =>
      'بياناتك على أجهزتك. وإذا سجّلت الدخول، تكون منها نسخة على خادم دوانيق حتى تتشاركها أجهزتك.\n\nلا يستطيع المستخدمون الآخرون قراءتها. لكن صاحب الخادم يستطيع، لأنها غير مشفّرة هناك.\n\nلا توجد إعلانات ولا تتبّع. يسأل التطبيق خدمة عامة عن أسعار الصرف بالتاريخ، ويسأل GitHub عن أحدث إصدار. لا يصل إليهما شيء من بياناتك.\n\nيمكنك حفظ نسخة من كل شيء وحذف حسابك في أي وقت. تبقى البيانات المحذوفة في نسخ مشفّرة حتى 12 شهرًا.';

  @override
  String get headsUpSwitch => 'نبّهني عندما تكون النفقات أعلى من المعتاد';

  @override
  String get lockSwitch => 'القفل بالبصمة';

  @override
  String get lockHelp =>
      'يطلب بصمتك، أو رمز الهاتف، عند فتح التطبيق وبعد دقيقة من الخروج منه.';

  @override
  String get lockHelpShort => 'بصمتك، أو رمز الهاتف';

  @override
  String get lockReason => 'افتح دوانيق';

  @override
  String get lockedTitle => 'دوانيق مقفل';

  @override
  String get unlock => 'فتح القفل';

  @override
  String get lockNoneOnPhone =>
      'اضبط أولًا بصمة أو قفلًا للشاشة في إعدادات الهاتف.';

  @override
  String get shortcuts => 'بضغطة واحدة';

  @override
  String get shortcutsHelp => 'اضغط لحفظها اليوم. اضغط مطولًا للمزيد.';

  @override
  String shortcutOffer(String name) {
    return 'تسجّل «$name» كثيرًا. هل تريد حفظها بضغطة واحدة من الآن؟';
  }

  @override
  String get shortcutMake => 'إضافة اختصار';

  @override
  String get shortcutAmountOnce => 'حفظ بمبلغ آخر';

  @override
  String get shortcutAmount => 'تغيير مبلغها';

  @override
  String get shortcutPin => 'تثبيتها في الأول';

  @override
  String get shortcutUnpin => 'إلغاء التثبيت';

  @override
  String get noThanks => 'لا';

  @override
  String get changeSelected => 'تغيير';

  @override
  String get changeSelectedHelp => 'ما لا يناسب عملية يبقى فيها كما هو.';

  @override
  String changedCount(String count) {
    return 'تم تغيير: $count';
  }

  @override
  String get apply => 'تطبيق';

  @override
  String get exportCsv => 'حفظ كجدول (CSV)';

  @override
  String get wishes => 'أشياء أريدها';

  @override
  String get wishAdd => 'أضف إلى ما أريده';

  @override
  String get wishName => 'ما هو؟';

  @override
  String get wishDone => 'اشتريته';

  @override
  String wishLeft(String amount) {
    return 'يبقى بعده $amount';
  }

  @override
  String wishShort(String amount) {
    return 'ينقص $amount';
  }

  @override
  String get scheduleOffer => 'هذه تتكرر كل شهر. أضفها حتى تُحسب قبل موعدها.';

  @override
  String get calendar => 'التقويم';

  @override
  String get calendarNothing => 'لا شيء مخطط في هذا اليوم';

  @override
  String get subcategories => 'داخل البنود';

  @override
  String get noSubcategory => 'بدون بند فرعي';

  @override
  String get foreignIncome => 'دخل بعملة أجنبية';

  @override
  String get conversions => 'تحويل العملات';

  @override
  String get conversionsHelp => 'ما وصلك مقارنة بسعر السوق في كل يوم.';

  @override
  String get conversionRate => 'السعر الذي حصلت عليه';

  @override
  String get conversionMarket => 'سعر السوق';

  @override
  String get conversionLost => 'ضاع في السعر والرسوم';

  @override
  String get conversionWon => 'أفضل من السوق';

  @override
  String get prices => 'كيف تغيّرت الأسعار';

  @override
  String get pricesItem => 'الصنف';

  @override
  String get about => 'عن دوانيق';

  @override
  String version(String number) {
    return 'الإصدار $number';
  }

  @override
  String get updateCheck => 'البحث عن إصدار جديد';

  @override
  String updateGet(String number) {
    return 'تنزيل الإصدار $number';
  }

  @override
  String updateInstall(String number) {
    return 'التحديث إلى الإصدار $number';
  }

  @override
  String updateAskTitle(String number) {
    return 'التحديث إلى الإصدار $number؟';
  }

  @override
  String get updateAskText =>
      'سيُغلق دوانيق، ثم يثبّت الإصدار الجديد ويفتح من جديد. تبقى بياناتك كما هي.';

  @override
  String get updateNow => 'حدّث الآن';

  @override
  String updateDownloading(String percent) {
    return 'جارٍ تنزيل التحديث: $percent٪';
  }

  @override
  String get updateFailed =>
      'تعذّر تنزيل التحديث. حاول مرة أخرى، أو نزّله من الموقع.';

  @override
  String get updateAllow =>
      'اسمح لدوانيق بتثبيت التطبيقات، ثم اضغط تحديث مرة أخرى.';

  @override
  String get updateFromSite => 'التنزيل من الموقع';

  @override
  String get updateNone => 'لم يُعثر على إصدار أحدث';

  @override
  String get licences => 'التراخيص';

  @override
  String get foreignMoney => 'عملات أجنبية';

  @override
  String get foreignHelp => 'غير محسوبة أعلاه. قيمتها بآخر سعر:';

  @override
  String get lastsTitle => 'هتكفي لإمتى؟';

  @override
  String lastsDays(String count) {
    return 'حوالي $count يومًا بمعدل نفقاتك المعتاد';
  }

  @override
  String get lastsYear => 'أكثر من سنة بمعدل نفقاتك المعتاد';

  @override
  String get usualPerDay => 'معدل اليوم';

  @override
  String get lastsLater =>
      'يظهر هذا بعد 4 أسابيع من الاستخدام، فيها عمليات في 20 يومًا على الأقل.';

  @override
  String get affordTitle => 'أقدر أشتريه؟';

  @override
  String get price => 'السعر';

  @override
  String get leftAfter => 'المتبقي بعده';

  @override
  String get headsUpTitle => 'أعلى من المعتاد';

  @override
  String usually(String amount, String usual) {
    return '$amount، والمعتاد $usual حتى هذا اليوم';
  }

  @override
  String get swap => 'تبديل';

  @override
  String get ratesDate => 'آخر تحديث للأسعار';

  @override
  String get ratesFresh => 'محدّث';

  @override
  String get ratesOld => 'غير محدّث. اتصل بالإنترنت وحاول مرة أخرى.';

  @override
  String get ratesNone => 'لا توجد أسعار بعد';

  @override
  String get update => 'تحديث';

  @override
  String get look => 'المظهر';

  @override
  String get dark => 'داكن';

  @override
  String get light => 'فاتح';

  @override
  String get likeDevice => 'مثل الجهاز';

  @override
  String get theme => 'الثيم';

  @override
  String get black => 'أسود';

  @override
  String get grey => 'رمادي';

  @override
  String get blue => 'أزرق';

  @override
  String get green => 'أخضر';

  @override
  String get purple => 'بنفسجي';

  @override
  String get red => 'أحمر';

  @override
  String get yellow => 'أصفر';

  @override
  String get myData => 'بياناتك';

  @override
  String get categories => 'البنود';

  @override
  String get people => 'الأشخاص';

  @override
  String get backup => 'النسخة الاحتياطية';

  @override
  String get backupHelp =>
      'الملف فيه كل بياناتك وغير مشفّر. احفظه في مكان خاص.';

  @override
  String get export => 'حفظ نسخة';

  @override
  String get importFile => 'فتح نسخة';

  @override
  String get importAdd => 'أضفها';

  @override
  String get exported => 'تم حفظ النسخة';

  @override
  String get importTitle => 'إضافة هذه البيانات؟';

  @override
  String importText(String entries, String present) {
    return 'عمليات جديدة: $entries. موجود بالفعل: $present. لن يتغير شيء من بياناتك.';
  }

  @override
  String get importNothing => 'كل ما في هذا الملف موجود بالفعل';

  @override
  String get imported => 'تمت إضافة البيانات';

  @override
  String get problemFile => 'هذا الملف ليس نسخة من دوانيق، أو أنه تالف';

  @override
  String get problemFileNew => 'هذه النسخة من إصدار أحدث. حدّث التطبيق.';

  @override
  String get problemFileCurrency => 'العملة الأساسية في هذه النسخة مختلفة';

  @override
  String problemFileRows(String count) {
    return 'لم يُضف شيء: في الملف $count سطور غير صحيحة';
  }

  @override
  String get problemCurrencyFixed => 'لا يمكن تغييرها بعد أول عملية';

  @override
  String get problemCurrencyWallet => 'توجد محفظة لها رصيد افتتاحي بعملة أخرى';

  @override
  String get currencyEgp => 'جنيه مصري';

  @override
  String get currencyUsd => 'دولار أمريكي';

  @override
  String get currencySar => 'ريال سعودي';

  @override
  String get currencyAed => 'درهم إماراتي';

  @override
  String get currencyEur => 'يورو';

  @override
  String get currencyGbp => 'جنيه إسترليني';

  @override
  String get currencyKwd => 'دينار كويتي';
}
