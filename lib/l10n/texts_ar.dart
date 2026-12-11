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
  String get add => 'تسجيل';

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
  String get category => 'الفئة';

  @override
  String get subcategory => 'الفئة الفرعية';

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
  String get newCategory => 'فئة جديدة';

  @override
  String get newSubcategory => 'فئة فرعية جديدة';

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
  String get search => 'بحث في الملاحظات والفئات والأشخاص';

  @override
  String get noResults => 'لا توجد نتائج';

  @override
  String get edit => 'تعديل';

  @override
  String get cannotEdit => 'هذه المجموعة يمكن حذفها فقط من هنا.';

  @override
  String get unsorted => 'بدون فئة';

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
  String get problemRate => 'اكتب سعر الصرف';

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
}
