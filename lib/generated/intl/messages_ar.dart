// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a ar locale. All the
// messages from the main program should be duplicated here with the same
// function name.

// Ignore issues from commonly used lints in this file.
// ignore_for_file:unnecessary_brace_in_string_interps, unnecessary_new
// ignore_for_file:prefer_single_quotes,comment_references, directives_ordering
// ignore_for_file:annotate_overrides,prefer_generic_function_type_aliases
// ignore_for_file:unused_import, file_names, avoid_escaping_inner_quotes
// ignore_for_file:unnecessary_string_interpolations, unnecessary_string_escapes

import 'package:intl/intl.dart';
import 'package:intl/message_lookup_by_library.dart';

final messages = new MessageLookup();

typedef String MessageIfAbsent(String messageStr, List<dynamic> args);

class MessageLookup extends MessageLookupByLibrary {
  String get localeName => 'ar';

  static String m0(count) =>
      "${Intl.plural(count, one: 'منتج واحد', two: 'منتجان', other: '${count} منتجات')}";

  static String m1(count) =>
      "${Intl.plural(count, one: 'باقة واحدة', two: 'باقتان', other: '${count} باقات')}";

  static String m2(percent) => "وفّر ${percent}";

  static String m3(count) =>
      "${Intl.plural(count, zero: '${count} منتج', one: 'منتج واحد', two: 'منتجان', few: '${count} منتجات', other: '${count} منتج')}";

  static String m4(count, max) => "${count} من ${max}";

  static String m5(count) => "رسائل جديدة (${count})";

  static String m6(count) =>
      "${Intl.plural(count, one: 'عرض نشط واحد', two: 'عرضان نشطان', other: '${count} عروض نشطة')}";

  static String m7(buy, get) => "اشترِ ${buy} واحصل على ${get} مجانًا";

  static String m8(buy, get) => "${buy}+${get} مجانًا";

  static String m9(buy, percent) =>
      "اشترِ ${buy} واحصل على خصم ${percent} على منتج المكافأة";

  static String m10(percent) => "خصم ${percent}";

  static String m11(days) =>
      "${Intl.plural(days, one: 'ينتهي خلال يوم', two: 'ينتهي خلال يومين', other: 'ينتهي خلال ${days} أيام')}";

  static String m12(type) => "لا توجد عروض من نوع «${type}»";

  static String m13(amount) => "الحد الأدنى للشراء ${amount}";

  static String m14(amount) => "خصم ${amount}";

  static String m15(value) => "وفّر ${value}";

  static String m16(amount) => "أنفق ${amount}";

  static String m17(date) => "يبدأ في ${date}";

  static String m18(date) => "حتى ${date}";

  static String m19(phone) =>
      "تم إرسال الرمز إلى ${phone}. عدّل الرقم أدناه لإعادة الإرسال إلى رقم جديد.";

  static String m20(target) =>
      "لقد أرسلنا رمزاً مكوناً من 6 أرقام إلى ${target}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "activeSubstance": MessageLookupByLibrary.simpleMessage("المواد الفعالة"),
    "activeSubstances": MessageLookupByLibrary.simpleMessage("المواد الفعالة"),
    "addAddressDeleivery": MessageLookupByLibrary.simpleMessage(
      "إضافة عنوان التوصيل",
    ),
    "addComment": MessageLookupByLibrary.simpleMessage("أضف تعليقاً (اختياري)"),
    "addNewAddress": MessageLookupByLibrary.simpleMessage("إضافة عنوان جديد"),
    "addNote": MessageLookupByLibrary.simpleMessage("إضافة ملاحظة"),
    "addNoteHint": MessageLookupByLibrary.simpleMessage("أضف ملاحظة للطلب"),
    "addToCart": MessageLookupByLibrary.simpleMessage("أضف إلى السلة"),
    "addedToCart": MessageLookupByLibrary.simpleMessage("تمت الإضافة للسلة"),
    "additionalNotes": MessageLookupByLibrary.simpleMessage("ملاحظات إضافية"),
    "address": MessageLookupByLibrary.simpleMessage("العنوان"),
    "addressDeleted": MessageLookupByLibrary.simpleMessage(
      "تم حذف العنوان بنجاح",
    ),
    "addressDetails": MessageLookupByLibrary.simpleMessage("تفاصيل العنوان"),
    "addressName": MessageLookupByLibrary.simpleMessage("اسم العنوان"),
    "addressSaved": MessageLookupByLibrary.simpleMessage(
      "تم حفظ العنوان بنجاح",
    ),
    "addressUpdated": MessageLookupByLibrary.simpleMessage(
      "تم تحديث العنوان بنجاح",
    ),
    "all": MessageLookupByLibrary.simpleMessage("الكل"),
    "allActiveSubstances": MessageLookupByLibrary.simpleMessage(
      "جميع المواد الفعالة",
    ),
    "allCategories": MessageLookupByLibrary.simpleMessage("جميع الفئات"),
    "alreadyHaveAccount": MessageLookupByLibrary.simpleMessage(
      "لديك حساب بالفعل؟",
    ),
    "apply": MessageLookupByLibrary.simpleMessage("تطبيق"),
    "applyFilter": MessageLookupByLibrary.simpleMessage("تطبيق التصفية"),
    "arabic": MessageLookupByLibrary.simpleMessage("العربية"),
    "available": MessageLookupByLibrary.simpleMessage("متوفر"),
    "availableQuantity": MessageLookupByLibrary.simpleMessage(
      "الكمية المتاحة فقط",
    ),
    "back": MessageLookupByLibrary.simpleMessage("رجوع"),
    "backToLogin": MessageLookupByLibrary.simpleMessage("العودة لتسجيل الدخول"),
    "bestDeals": MessageLookupByLibrary.simpleMessage("أفضل العروض"),
    "bestSellers": MessageLookupByLibrary.simpleMessage("الأكثر مبيعاً"),
    "boardingDescription1": MessageLookupByLibrary.simpleMessage(
      "اكتشف آلاف المنتجات واختر ما يناسبك بسرعة وسهولة من أي مكان.",
    ),
    "boardingDescription2": MessageLookupByLibrary.simpleMessage(
      "لا تفوت أقوى الخصومات والعروض الحصرية التي تتجدد كل يوم.",
    ),
    "boardingDescription3": MessageLookupByLibrary.simpleMessage(
      "ادفع بأمان واستمتع بتوصيل سريع حتى باب منزلك بدون أي متاعب.",
    ),
    "boardingTitle1": MessageLookupByLibrary.simpleMessage("تسوق أسهل"),
    "boardingTitle2": MessageLookupByLibrary.simpleMessage("عروض يومية"),
    "boardingTitle3": MessageLookupByLibrary.simpleMessage(
      "دفع آمن وتوصيل سريع",
    ),
    "brand": MessageLookupByLibrary.simpleMessage("العلامة التجارية"),
    "brands": MessageLookupByLibrary.simpleMessage("العلامات التجارية"),
    "browseDivisions": MessageLookupByLibrary.simpleMessage("تصفّح الأقسام"),
    "bundle": MessageLookupByLibrary.simpleMessage("باقة"),
    "bundleAddToCart": MessageLookupByLibrary.simpleMessage(
      "إضافة الباقة للسلة",
    ),
    "bundleAvailability": MessageLookupByLibrary.simpleMessage("التوفر المسجل"),
    "bundleAvailabilityUnknown": MessageLookupByLibrary.simpleMessage(
      "يتم تأكيد التوفر عند تسعير السلة",
    ),
    "bundleAvailableUnits": MessageLookupByLibrary.simpleMessage(
      "الوحدات المتاحة",
    ),
    "bundleCheckoutPending": MessageLookupByLibrary.simpleMessage(
      "إتمام الطلب الذي يحتوي على باقات غير متاح حاليًا. تم حفظ اختياراتك.",
    ),
    "bundleComponentQuantity": MessageLookupByLibrary.simpleMessage("الكمية"),
    "bundleComponents": MessageLookupByLibrary.simpleMessage("محتويات الباقة"),
    "bundleDecrease": MessageLookupByLibrary.simpleMessage("إزالة باقة واحدة"),
    "bundleDetailsTitle": MessageLookupByLibrary.simpleMessage("تفاصيل الباقة"),
    "bundleInCart": MessageLookupByLibrary.simpleMessage("في السلة"),
    "bundleIncrease": MessageLookupByLibrary.simpleMessage("إضافة باقة واحدة"),
    "bundleItemCount": m0,
    "bundleListFailure": MessageLookupByLibrary.simpleMessage(
      "تعذّر تحميل الباقات. تحقق من اتصالك وحاول مرة أخرى.",
    ),
    "bundleNoneBody": MessageLookupByLibrary.simpleMessage(
      "ستظهر عروض الباقات هنا عند توفرها.",
    ),
    "bundleNoneTitle": MessageLookupByLibrary.simpleMessage(
      "لا توجد باقات حاليًا",
    ),
    "bundleQuantity": MessageLookupByLibrary.simpleMessage("عدد الباقات"),
    "bundleReferencePrice": MessageLookupByLibrary.simpleMessage(
      "سعر استرشادي (غير نهائي)",
    ),
    "bundleResultCount": m1,
    "bundleSavePercent": m2,
    "bundleSavings": MessageLookupByLibrary.simpleMessage("التوفير"),
    "bundleSelectionFailed": MessageLookupByLibrary.simpleMessage(
      "تعذر تحديث الباقة. تحقق من التوفر أو حاول مرة أخرى.",
    ),
    "bundleSelectionUpdated": MessageLookupByLibrary.simpleMessage(
      "تم تحديث الباقة في السلة",
    ),
    "bundleSnapshotNotice": MessageLookupByLibrary.simpleMessage(
      "قد تكون بيانات الباقة تغيرت. السعر والتوفر بحاجة إلى تأكيد.",
    ),
    "bundleSortLabel": MessageLookupByLibrary.simpleMessage("ترتيب الباقات"),
    "bundleSortNewest": MessageLookupByLibrary.simpleMessage("الأحدث"),
    "bundleSortPrice": MessageLookupByLibrary.simpleMessage("أقل سعر"),
    "bundleSortSavings": MessageLookupByLibrary.simpleMessage("أكبر توفير"),
    "bundleUnavailable": MessageLookupByLibrary.simpleMessage(
      "غير متاح حاليًا",
    ),
    "bundlesTitle": MessageLookupByLibrary.simpleMessage("الباقات"),
    "cancel": MessageLookupByLibrary.simpleMessage("إلغاء"),
    "cancelOrder": MessageLookupByLibrary.simpleMessage("إلغاء الطلب"),
    "cancelOrderConfirm": MessageLookupByLibrary.simpleMessage(
      "هل أنت متأكد من إلغاء الطلب؟",
    ),
    "canceled": MessageLookupByLibrary.simpleMessage("ملغي"),
    "canceled_desc": MessageLookupByLibrary.simpleMessage("تم إلغاء الطلب"),
    "cart": MessageLookupByLibrary.simpleMessage("السلة"),
    "cash": MessageLookupByLibrary.simpleMessage("نقدي"),
    "categories": MessageLookupByLibrary.simpleMessage("الفئات"),
    "category": MessageLookupByLibrary.simpleMessage("الفئة"),
    "categoryProductCount": m3,
    "changeProfilePicture": MessageLookupByLibrary.simpleMessage(
      "تغيير صورة الملف الشخصي",
    ),
    "checkoutCardBlocked": MessageLookupByLibrary.simpleMessage(
      "الدفع بالبطاقة غير متاح في هذه المعاينة حتى يتوفر التحقق الموثوق من الدفع. يمكنك اختيار الدفع النقدي.",
    ),
    "checkoutCartRetained": MessageLookupByLibrary.simpleMessage(
      "تم الاحتفاظ بالسلة لتغير محتوياتها أو لتعذر تأكيد مسحها. راجع الطلب الذي تم إنشاؤه قبل طلب هذه المنتجات مرة أخرى.",
    ),
    "checkoutConfirmPrices": MessageLookupByLibrary.simpleMessage(
      "راجعت الأسعار المحدثة",
    ),
    "checkoutInternalPreview": MessageLookupByLibrary.simpleMessage(
      "معاينة داخلية لإتمام الطلب — غير متاحة في إصدار الإنتاج",
    ),
    "checkoutPaymentRecovery": MessageLookupByLibrary.simpleMessage(
      "تم إنشاء الطلب ولم يتم تأكيد الدفع. التحقق من الدفع غير متاح في هذه المعاينة. احتفظ برقم الطلب وتواصل مع الدعم ولا تنشئ طلبًا آخر.",
    ),
    "checkoutPaymentUrlMissing": MessageLookupByLibrary.simpleMessage(
      "تم إنشاء الطلب لكن رابط الدفع مفقود أو غير صالح. لم يتم تأكيد الدفع. احتفظ برقم الطلب وتواصل مع الدعم ولا ترسل الطلب مرة أخرى.",
    ),
    "checkoutReviewPrices": MessageLookupByLibrary.simpleMessage(
      "تغيرت الأسعار أو العروض. راجع الإجمالي المحدث وأكده قبل إرسال الطلب مرة أخرى.",
    ),
    "checkoutStorageFailure": MessageLookupByLibrary.simpleMessage(
      "تعذر حفظ بيانات استعادة الطلب. لم يتم إرسال أي طلب.",
    ),
    "checkoutSubmitting": MessageLookupByLibrary.simpleMessage(
      "جارٍ إنشاء طلبك. يرجى الانتظار وعدم إعادة الإرسال.",
    ),
    "checkoutUncertain": MessageLookupByLibrary.simpleMessage(
      "تعذر تأكيد نتيجة الطلب. لا ترسل الطلب مرة أخرى. راجع طلباتك أو تواصل مع الدعم للتحقق من المحاولة.",
    ),
    "chooseAnotherBranch": MessageLookupByLibrary.simpleMessage(
      "اختر فرعاً آخر",
    ),
    "chooseFromGallery": MessageLookupByLibrary.simpleMessage("اختر من المعرض"),
    "chooseFromGallery1": MessageLookupByLibrary.simpleMessage("اختر صورة"),
    "chooseFromGallery2": MessageLookupByLibrary.simpleMessage("اختر فيديو"),
    "choosePharmacyBranch": MessageLookupByLibrary.simpleMessage(
      "اختر فرع الصيدلية",
    ),
    "clickToReplacePoints": MessageLookupByLibrary.simpleMessage(
      "انقر لاستبدال النقاط",
    ),
    "cm": MessageLookupByLibrary.simpleMessage("سم"),
    "compare": MessageLookupByLibrary.simpleMessage("مقارنة"),
    "compareClear": MessageLookupByLibrary.simpleMessage("مسح الكل"),
    "compareDifferencesOnly": MessageLookupByLibrary.simpleMessage(
      "إظهار الاختلافات فقط",
    ),
    "compareLimit": MessageLookupByLibrary.simpleMessage(
      "يمكنك مقارنة 4 منتجات كحد أقصى",
    ),
    "compareNoDifferences": MessageLookupByLibrary.simpleMessage(
      "لا توجد اختلافات في التفاصيل المعروضة",
    ),
    "compareNotInterchangeable": MessageLookupByLibrary.simpleMessage(
      "تعرض هذه المقارنة تفاصيل المنتجات جنبًا إلى جنب، ولا تعني أنه يمكن استبدال أحدها بالآخر.",
    ),
    "compareProducts": MessageLookupByLibrary.simpleMessage("مقارنة المنتجات"),
    "compareRemove": MessageLookupByLibrary.simpleMessage("إزالة"),
    "compareSelectMore": MessageLookupByLibrary.simpleMessage(
      "اختر منتجين على الأقل للمقارنة",
    ),
    "compareSelectedCount": m4,
    "confirm": MessageLookupByLibrary.simpleMessage("تأكيد"),
    "confirmOrder": MessageLookupByLibrary.simpleMessage(
      "هل أنت متأكد من تقديم هذا الطلب؟",
    ),
    "confirmOrderTitle": MessageLookupByLibrary.simpleMessage("تأكيد الطلب"),
    "confirmed": MessageLookupByLibrary.simpleMessage("تم التأكيد"),
    "confirmed_desc": MessageLookupByLibrary.simpleMessage(
      "تم تأكيد طلبك وجاري تجهيزه",
    ),
    "copy": MessageLookupByLibrary.simpleMessage("نسخ"),
    "createFile": MessageLookupByLibrary.simpleMessage("إنشاء ملف التأمين"),
    "createInsuranceProfile": MessageLookupByLibrary.simpleMessage(
      "إنشاء ملف التأمين",
    ),
    "createNewAccount": MessageLookupByLibrary.simpleMessage("إنشاء حساب جديد"),
    "createNewTicket": MessageLookupByLibrary.simpleMessage(
      "إنشاء تذكرة جديدة",
    ),
    "createTicket": MessageLookupByLibrary.simpleMessage("إنشاء تذكرة"),
    "createTicketHint": MessageLookupByLibrary.simpleMessage(
      "انقر على + لإنشاء تذكرة دعم جديدة والتواصل مع فريق خدمة العملاء",
    ),
    "create_insurance_profile_button": MessageLookupByLibrary.simpleMessage(
      "إنشاء ملف التأمين",
    ),
    "currentPrice": MessageLookupByLibrary.simpleMessage("السعر الحالي"),
    "currentStatus": MessageLookupByLibrary.simpleMessage("الحالي"),
    "customCompanyName": MessageLookupByLibrary.simpleMessage("اسم الشركة"),
    "customerSupport": MessageLookupByLibrary.simpleMessage("دعم العملاء"),
    "darkMode": MessageLookupByLibrary.simpleMessage("الوضع الداكن"),
    "defaultAddress": MessageLookupByLibrary.simpleMessage("العنوان الافتراضي"),
    "defaultProductSort": MessageLookupByLibrary.simpleMessage(
      "الترتيب الافتراضي",
    ),
    "deleiverd": MessageLookupByLibrary.simpleMessage("تم التوصيل"),
    "deleiveryType": MessageLookupByLibrary.simpleMessage("طريقة التوصيل"),
    "delete": MessageLookupByLibrary.simpleMessage("حذف"),
    "deleteAddress": MessageLookupByLibrary.simpleMessage("حذف العنوان"),
    "deleteAddressConfirm": MessageLookupByLibrary.simpleMessage(
      "هل أنت متأكد من حذف هذا العنوان؟",
    ),
    "delivered_desc": MessageLookupByLibrary.simpleMessage(
      "تم توصيل طلبك بنجاح",
    ),
    "deliveryMethod": MessageLookupByLibrary.simpleMessage("طريقة التوصيل"),
    "description": MessageLookupByLibrary.simpleMessage("الوصف"),
    "details": MessageLookupByLibrary.simpleMessage("التفاصيل"),
    "dimensions": MessageLookupByLibrary.simpleMessage("الأبعاد"),
    "discount": MessageLookupByLibrary.simpleMessage("خصم"),
    "discountApplied": MessageLookupByLibrary.simpleMessage(
      "تم تطبيق الخصم بنجاح",
    ),
    "discoveryAll": MessageLookupByLibrary.simpleMessage("كل العروض"),
    "discoveryBrowse": MessageLookupByLibrary.simpleMessage("تصفّح المنتجات"),
    "discoveryDetails": MessageLookupByLibrary.simpleMessage("عرض التفاصيل"),
    "discoveryEmpty": MessageLookupByLibrary.simpleMessage(
      "لا توجد نتائج حاليًا. تفقّد هذه الصفحة لاحقًا.",
    ),
    "discoveryLoadFailed": MessageLookupByLibrary.simpleMessage(
      "تعذر تحميل الصفحة. يرجى المحاولة مرة أخرى.",
    ),
    "discoveryMore": MessageLookupByLibrary.simpleMessage("تحميل المزيد"),
    "discoveryNo": MessageLookupByLibrary.simpleMessage("لا"),
    "discoveryPaginationPending": MessageLookupByLibrary.simpleMessage(
      "النتائج الإضافية غير متاحة في هذه المعاينة حاليًا.",
    ),
    "discoveryPreviewOnly": MessageLookupByLibrary.simpleMessage(
      "العروض والباقات متاحة في المعاينة الداخلية فقط.",
    ),
    "discoveryQuoteNotice": MessageLookupByLibrary.simpleMessage(
      "يؤكد الخادم الأسعار النهائية والتوفر عند تسعير السلة.",
    ),
    "discoveryRefresh": MessageLookupByLibrary.simpleMessage("تحديث"),
    "discoveryTryAgain": MessageLookupByLibrary.simpleMessage("حاول مرة أخرى"),
    "discoveryUnavailable": MessageLookupByLibrary.simpleMessage(
      "هذا العرض غير متاح. ربما انتهى أو تمت إزالته.",
    ),
    "discoveryYes": MessageLookupByLibrary.simpleMessage("نعم"),
    "division": MessageLookupByLibrary.simpleMessage("القسم"),
    "doYouHaveDiscount": MessageLookupByLibrary.simpleMessage(
      "هل لديك كود خصم؟",
    ),
    "doYouHaveDiscountHint": MessageLookupByLibrary.simpleMessage(
      "أدخل كود الخصم",
    ),
    "doneSelected": MessageLookupByLibrary.simpleMessage("تم الاختيار ✓"),
    "dontHaveAccount": MessageLookupByLibrary.simpleMessage("ليس لديك حساب؟"),
    "dontReceiveCode": MessageLookupByLibrary.simpleMessage("لم تستلم الرمز؟"),
    "edit": MessageLookupByLibrary.simpleMessage("تعديل"),
    "editAddress": MessageLookupByLibrary.simpleMessage("تعديل العنوان"),
    "editFile": MessageLookupByLibrary.simpleMessage("تعديل ملف التأمين"),
    "editInsuranceProfile": MessageLookupByLibrary.simpleMessage(
      "تعديل ملف التأمين",
    ),
    "egp": MessageLookupByLibrary.simpleMessage("ج.م"),
    "email": MessageLookupByLibrary.simpleMessage("البريد الإلكتروني"),
    "emailValidation": MessageLookupByLibrary.simpleMessage(
      "البريد الإلكتروني غير صالح",
    ),
    "emptyBranches": MessageLookupByLibrary.simpleMessage("لا توجد فروع متاحة"),
    "emptyCartHint": MessageLookupByLibrary.simpleMessage(
      "سلة التسوق فارغة. يرجى إضافة منتجات أولاً.",
    ),
    "emptyWishHint": MessageLookupByLibrary.simpleMessage(
      "قائمة المفضلة فارغة. يرجى إضافة منتجات أولاً.",
    ),
    "english": MessageLookupByLibrary.simpleMessage("الإنجليزية"),
    "enterAddressDetails": MessageLookupByLibrary.simpleMessage(
      "أدخل تفاصيل العنوان",
    ),
    "enterCustomCompanyName": MessageLookupByLibrary.simpleMessage(
      "أدخل اسم الشركة",
    ),
    "enterEmailToReset": MessageLookupByLibrary.simpleMessage(
      "أدخل بريدك الإلكتروني المسجل وسنرسل لك رمز التحقق",
    ),
    "enterInsuranceNumber": MessageLookupByLibrary.simpleMessage(
      "أدخل رقم التأمين",
    ),
    "enterNotes": MessageLookupByLibrary.simpleMessage(
      "أدخل ملاحظات إضافية (اختياري)",
    ),
    "enterOtpCode": MessageLookupByLibrary.simpleMessage("أدخل رمز التحقق"),
    "error_bad_request": MessageLookupByLibrary.simpleMessage("طلب غير صالح"),
    "error_bad_response": MessageLookupByLibrary.simpleMessage(
      "استجابة غير صالحة من الخادم",
    ),
    "error_conflict": MessageLookupByLibrary.simpleMessage("حدث تعارض"),
    "error_fetch_data": MessageLookupByLibrary.simpleMessage(
      "خطأ أثناء الاتصال",
    ),
    "error_internal_server": MessageLookupByLibrary.simpleMessage(
      "خطأ في الخادم الداخلي",
    ),
    "error_no_internet": MessageLookupByLibrary.simpleMessage(
      "لا يوجد اتصال بالإنترنت",
    ),
    "error_not_found": MessageLookupByLibrary.simpleMessage("غير موجود"),
    "error_unauthorized": MessageLookupByLibrary.simpleMessage(
      "غير مصرح بالوصول",
    ),
    "favorites": MessageLookupByLibrary.simpleMessage("المفضلة"),
    "featured": MessageLookupByLibrary.simpleMessage("مميز"),
    "filter": MessageLookupByLibrary.simpleMessage("تصفية"),
    "forgetPassword": MessageLookupByLibrary.simpleMessage("نسيت كلمة المرور؟"),
    "forgotPasswordBody": MessageLookupByLibrary.simpleMessage(
      "أدخل بريدك الإلكتروني لإعادة تعيين كلمة المرور",
    ),
    "freeDeleivery": MessageLookupByLibrary.simpleMessage("توصيل مجاني"),
    "from": MessageLookupByLibrary.simpleMessage("من"),
    "fullName": MessageLookupByLibrary.simpleMessage("الاسم الكامل"),
    "goToCart": MessageLookupByLibrary.simpleMessage("الذهاب إلى السلة"),
    "goToHome": MessageLookupByLibrary.simpleMessage("الذهاب للرئيسية"),
    "governorate": MessageLookupByLibrary.simpleMessage("المحافظة"),
    "guest": MessageLookupByLibrary.simpleMessage("ضيف"),
    "guestLogin": MessageLookupByLibrary.simpleMessage(
      "عذراً، هذه الميزة تتطلب تسجيل الدخول. يرجى تسجيل الدخول للاستمتاع بجميع ميزات التطبيق.",
    ),
    "hideDivisions": MessageLookupByLibrary.simpleMessage("إخفاء الأقسام"),
    "hideRating": MessageLookupByLibrary.simpleMessage("إخفاء التقييم"),
    "home": MessageLookupByLibrary.simpleMessage("الرئيسية"),
    "homeDelivery": MessageLookupByLibrary.simpleMessage("توصيل للمنزل"),
    "idCard": MessageLookupByLibrary.simpleMessage("بطاقة الهوية"),
    "idCardBack": MessageLookupByLibrary.simpleMessage("ظهر بطاقة الهوية"),
    "idCardFront": MessageLookupByLibrary.simpleMessage("وجه بطاقة الهوية"),
    "id_card_back_hint": MessageLookupByLibrary.simpleMessage(
      "انقر لالتقاط ظهر بطاقة الهوية",
    ),
    "id_card_back_title": MessageLookupByLibrary.simpleMessage(
      "ظهر بطاقة الهوية",
    ),
    "id_card_front_hint": MessageLookupByLibrary.simpleMessage(
      "انقر لالتقاط وجه بطاقة الهوية",
    ),
    "id_card_front_title": MessageLookupByLibrary.simpleMessage(
      "وجه بطاقة الهوية",
    ),
    "imageSelected": MessageLookupByLibrary.simpleMessage("تم الاختيار"),
    "inProgress": MessageLookupByLibrary.simpleMessage("قيد التنفيذ"),
    "inProgress_desc": MessageLookupByLibrary.simpleMessage("جاري تجهيز طلبك"),
    "insuranceCard": MessageLookupByLibrary.simpleMessage("بطاقة التأمين"),
    "insuranceCardBack": MessageLookupByLibrary.simpleMessage(
      "ظهر بطاقة التأمين",
    ),
    "insuranceCardFront": MessageLookupByLibrary.simpleMessage(
      "وجه بطاقة التأمين",
    ),
    "insuranceCompany": MessageLookupByLibrary.simpleMessage("شركة التأمين"),
    "insuranceNumber": MessageLookupByLibrary.simpleMessage("رقم التأمين"),
    "insuranceOrders": MessageLookupByLibrary.simpleMessage("طلبات التأمين"),
    "insuranceProfile": MessageLookupByLibrary.simpleMessage("ملف التأمين"),
    "insuranceProfileCreated": MessageLookupByLibrary.simpleMessage(
      "تم إنشاء ملف التأمين بنجاح",
    ),
    "insuranceProfileUpdated": MessageLookupByLibrary.simpleMessage(
      "تم تحديث ملف التأمين بنجاح",
    ),
    "insuranceProfileValidation": MessageLookupByLibrary.simpleMessage(
      "ملف التأمين مطلوب",
    ),
    "insurance_card_back_hint": MessageLookupByLibrary.simpleMessage(
      "انقر لالتقاط ظهر بطاقة التأمين",
    ),
    "insurance_card_back_title": MessageLookupByLibrary.simpleMessage(
      "ظهر بطاقة التأمين",
    ),
    "insurance_card_front_hint": MessageLookupByLibrary.simpleMessage(
      "انقر لالتقاط وجه بطاقة التأمين",
    ),
    "insurance_card_front_title": MessageLookupByLibrary.simpleMessage(
      "وجه بطاقة التأمين",
    ),
    "insurance_card_section_title": MessageLookupByLibrary.simpleMessage(
      "بطاقة التأمين",
    ),
    "insurance_feature_coverage": MessageLookupByLibrary.simpleMessage(
      "تغطية تأمينية شاملة",
    ),
    "insurance_feature_discount": MessageLookupByLibrary.simpleMessage(
      "خصومات على الأدوية",
    ),
    "insurance_feature_tracking": MessageLookupByLibrary.simpleMessage(
      "تتبع طلباتك بسهولة",
    ),
    "invalidProductPriceRange": MessageLookupByLibrary.simpleMessage(
      "أدخل أسعارًا غير سالبة، بحيث لا يتجاوز الحد الأدنى الحد الأقصى.",
    ),
    "invoice": MessageLookupByLibrary.simpleMessage("الفاتورة"),
    "iqd": MessageLookupByLibrary.simpleMessage("ج.م"),
    "kg": MessageLookupByLibrary.simpleMessage("كجم"),
    "km": MessageLookupByLibrary.simpleMessage("كم"),
    "language": MessageLookupByLibrary.simpleMessage("اللغة"),
    "languageHint": MessageLookupByLibrary.simpleMessage(
      "اختر لغة التطبيق المفضلة لديك",
    ),
    "lightMode": MessageLookupByLibrary.simpleMessage("الوضع الفاتح"),
    "loadOlderMessages": MessageLookupByLibrary.simpleMessage("رسائل أقدم"),
    "loading": MessageLookupByLibrary.simpleMessage("جاري التحميل"),
    "loadingText": MessageLookupByLibrary.simpleMessage("جاري التحميل..."),
    "locationOnMap": MessageLookupByLibrary.simpleMessage("الموقع على الخريطة"),
    "locationPickedSuccessFully": MessageLookupByLibrary.simpleMessage(
      "تم حفظ العنوان بنجاح",
    ),
    "locationValidation": MessageLookupByLibrary.simpleMessage(
      "يرجى إضافة عنوان التوصيل",
    ),
    "logOut": MessageLookupByLibrary.simpleMessage("تسجيل الخروج"),
    "login": MessageLookupByLibrary.simpleMessage("تسجيل الدخول"),
    "loginAsGuest": MessageLookupByLibrary.simpleMessage("المتابعة كضيف"),
    "loginBody": MessageLookupByLibrary.simpleMessage(
      "أدخل رقم هاتفك لتسجيل الدخول",
    ),
    "loginTitle": MessageLookupByLibrary.simpleMessage("مرحباً بعودتك!"),
    "loginViaApple": MessageLookupByLibrary.simpleMessage(
      "تسجيل الدخول بواسطة آبل",
    ),
    "loginViaGoogle": MessageLookupByLibrary.simpleMessage(
      "تسجيل الدخول بواسطة جوجل",
    ),
    "logoutBody": MessageLookupByLibrary.simpleMessage(
      "هل أنت متأكد من تسجيل الخروج؟",
    ),
    "makeDefault": MessageLookupByLibrary.simpleMessage("تعيين كافتراضي"),
    "maxPrice": MessageLookupByLibrary.simpleMessage("أعلى سعر"),
    "messagesLoadFailed": MessageLookupByLibrary.simpleMessage(
      "تعذر تحميل الرسائل",
    ),
    "minPrice": MessageLookupByLibrary.simpleMessage("أقل سعر"),
    "mode": MessageLookupByLibrary.simpleMessage("الوضع"),
    "more": MessageLookupByLibrary.simpleMessage("المزيد"),
    "myAddresses": MessageLookupByLibrary.simpleMessage("عناويني"),
    "myOrders": MessageLookupByLibrary.simpleMessage("طلباتي"),
    "myPoints": MessageLookupByLibrary.simpleMessage("نقاطي"),
    "nationalId": MessageLookupByLibrary.simpleMessage("الرقم القومي"),
    "nearest": MessageLookupByLibrary.simpleMessage("الأقرب"),
    "newArrivals": MessageLookupByLibrary.simpleMessage("وصل حديثاً"),
    "newPassword": MessageLookupByLibrary.simpleMessage("كلمة المرور الجديدة"),
    "newTicketMessages": m5,
    "noCart": MessageLookupByLibrary.simpleMessage("السلة فارغة"),
    "noCategories": MessageLookupByLibrary.simpleMessage("لا توجد أقسام متاحة"),
    "noData": MessageLookupByLibrary.simpleMessage(
      "لا توجد بيانات، يرجى المحاولة لاحقاً",
    ),
    "noDescription": MessageLookupByLibrary.simpleMessage("لا يوجد وصف متاح"),
    "noInsuranceProfile": MessageLookupByLibrary.simpleMessage(
      "لا يوجد ملف تأمين",
    ),
    "noInsuranceProfileHint": MessageLookupByLibrary.simpleMessage(
      "أنشئ ملف التأمين الخاص بك الآن للاستفادة من خدمات التأمين الصحي والحصول على خصومات حصرية",
    ),
    "noLocation": MessageLookupByLibrary.simpleMessage("لا توجد عناوين محفوظة"),
    "noNotificationBody": MessageLookupByLibrary.simpleMessage(
      "ستظهر إشعاراتك هنا عند استلامها",
    ),
    "noNotificationTitle": MessageLookupByLibrary.simpleMessage(
      "لا توجد إشعارات",
    ),
    "noOrdersFound": MessageLookupByLibrary.simpleMessage("لا توجد طلبات"),
    "noProductsBody": MessageLookupByLibrary.simpleMessage(
      "لم يتم العثور على منتجات مطابقة",
    ),
    "noProductsTitle": MessageLookupByLibrary.simpleMessage("لا توجد منتجات"),
    "noTicketsBody": MessageLookupByLibrary.simpleMessage(
      "لم تقم بإنشاء أي تذاكر دعم بعد. انقر على الزر أدناه للتواصل مع فريق الدعم",
    ),
    "noTicketsTitle": MessageLookupByLibrary.simpleMessage("لا توجد تذاكر دعم"),
    "noWithList": MessageLookupByLibrary.simpleMessage("قائمة المفضلة فارغة"),
    "no_insurance_profile_description": MessageLookupByLibrary.simpleMessage(
      "أنشئ ملف التأمين الخاص بك الآن للاستفادة من خدمات التأمين الصحي والحصول على خصومات حصرية",
    ),
    "no_insurance_profile_title": MessageLookupByLibrary.simpleMessage(
      "لا يوجد ملف تأمين",
    ),
    "notAvailable": MessageLookupByLibrary.simpleMessage("غير متوفر"),
    "notifications": MessageLookupByLibrary.simpleMessage("الإشعارات"),
    "notifyWhenAvailable": MessageLookupByLibrary.simpleMessage(
      "أعلمني عند التوفر",
    ),
    "notifyWhenAvailableSuccess": MessageLookupByLibrary.simpleMessage(
      "سنعلمك عند توفر المنتج",
    ),
    "offerActiveCount": m6,
    "offerAllProducts": MessageLookupByLibrary.simpleMessage(
      "ينطبق على جميع المنتجات",
    ),
    "offerBuyDiscount": MessageLookupByLibrary.simpleMessage("المكافآت"),
    "offerBuyFreeTitle": m7,
    "offerBuyFreeValue": m8,
    "offerBuyGet": MessageLookupByLibrary.simpleMessage("اشترِ واحصل"),
    "offerBuyProducts": MessageLookupByLibrary.simpleMessage("منتجات الشراء"),
    "offerBuyQuantity": MessageLookupByLibrary.simpleMessage("كمية الشراء"),
    "offerBuyRewardTitle": m9,
    "offerClearFilter": MessageLookupByLibrary.simpleMessage("إلغاء الفلتر"),
    "offerConditions": MessageLookupByLibrary.simpleMessage("شروط العرض"),
    "offerCoupons": MessageLookupByLibrary.simpleMessage(
      "يمكن دمجه مع الكوبونات",
    ),
    "offerCustomerLimit": MessageLookupByLibrary.simpleMessage("الحد لكل عميل"),
    "offerDirectDiscount": MessageLookupByLibrary.simpleMessage("خصم مباشر"),
    "offerDiscountAmount": MessageLookupByLibrary.simpleMessage("مبلغ الخصم"),
    "offerDiscountPercentage": MessageLookupByLibrary.simpleMessage(
      "نسبة الخصم",
    ),
    "offerDiscountProducts": MessageLookupByLibrary.simpleMessage(
      "المنتجات المخفضة",
    ),
    "offerDiscountValue": m10,
    "offerEligibleProducts": MessageLookupByLibrary.simpleMessage(
      "منتجات العرض",
    ),
    "offerEnds": MessageLookupByLibrary.simpleMessage("ينتهي"),
    "offerEndsSoon": m11,
    "offerExclusive": MessageLookupByLibrary.simpleMessage("عرض حصري"),
    "offerExpired": MessageLookupByLibrary.simpleMessage("منتهي"),
    "offerFilteredBody": MessageLookupByLibrary.simpleMessage(
      "جرّب نوعًا آخر أو استعرض كل العروض.",
    ),
    "offerFilteredTitle": m12,
    "offerGetQuantity": MessageLookupByLibrary.simpleMessage("كمية المكافأة"),
    "offerIncludedProducts": MessageLookupByLibrary.simpleMessage(
      "المنتجات المشمولة",
    ),
    "offerListFailure": MessageLookupByLibrary.simpleMessage(
      "تعذّر تحميل العروض. تحقق من اتصالك وحاول مرة أخرى.",
    ),
    "offerMinimum": m13,
    "offerMoneyOff": m14,
    "offerNoneBody": MessageLookupByLibrary.simpleMessage(
      "نضيف عروضًا جديدة باستمرار. تحقق مرة أخرى قريبًا.",
    ),
    "offerNoneTitle": MessageLookupByLibrary.simpleMessage(
      "لا توجد عروض حاليًا",
    ),
    "offerOrderLimit": MessageLookupByLibrary.simpleMessage(
      "الحد الأقصى للتطبيقات لكل طلب",
    ),
    "offerRewardDiscount": MessageLookupByLibrary.simpleMessage("خصم المكافأة"),
    "offerRewardProducts": MessageLookupByLibrary.simpleMessage(
      "منتجات المكافأة",
    ),
    "offerSameProducts": MessageLookupByLibrary.simpleMessage(
      "المكافأة من نفس المنتجات",
    ),
    "offerSaveValue": m15,
    "offerShopNow": MessageLookupByLibrary.simpleMessage("تسوّق الآن"),
    "offerSpendReward": MessageLookupByLibrary.simpleMessage("أنفق واحصل"),
    "offerSpendThreshold": MessageLookupByLibrary.simpleMessage("حد الإنفاق"),
    "offerSpendTitle": m16,
    "offerStarts": MessageLookupByLibrary.simpleMessage("يبدأ"),
    "offerStartsDate": m17,
    "offerUntilDate": m18,
    "offersTitle": MessageLookupByLibrary.simpleMessage("العروض"),
    "or": MessageLookupByLibrary.simpleMessage("أو"),
    "orderCanceled": MessageLookupByLibrary.simpleMessage("تم إلغاء الطلب"),
    "orderCheckoutTitle": MessageLookupByLibrary.simpleMessage(
      "مراجعة الطلب وإرساله",
    ),
    "orderConfirmed": MessageLookupByLibrary.simpleMessage(
      "تم تأكيد طلبك وجاري تجهيزه",
    ),
    "orderDelivered": MessageLookupByLibrary.simpleMessage("تم توصيل طلبك"),
    "orderDeliveryDetails": MessageLookupByLibrary.simpleMessage(
      "التوصيل والدفع",
    ),
    "orderDetails": MessageLookupByLibrary.simpleMessage("تفاصيل الطلب"),
    "orderDetailsLatest": MessageLookupByLibrary.simpleMessage(
      "أحدث تفاصيل الطلب",
    ),
    "orderDetailsSaved": MessageLookupByLibrary.simpleMessage(
      "تفاصيل الطلب المحفوظة",
    ),
    "orderOnTheWay": MessageLookupByLibrary.simpleMessage("طلبك في الطريق"),
    "orderPaymentStatus": MessageLookupByLibrary.simpleMessage("حالة الدفع"),
    "orderPlacedSuccess": MessageLookupByLibrary.simpleMessage(
      "تم تقديم الطلب بنجاح",
    ),
    "orderPlacedSuccess2": MessageLookupByLibrary.simpleMessage(
      "شكراً لك! تم استلام طلبك وسيتم معالجته قريباً",
    ),
    "orderReceiptTitle": MessageLookupByLibrary.simpleMessage("إيصال الطلب"),
    "orderReturned": MessageLookupByLibrary.simpleMessage("تم إرجاع الطلب"),
    "orderThanks": MessageLookupByLibrary.simpleMessage("شكرًا لك"),
    "orderWithYourInsurance": MessageLookupByLibrary.simpleMessage(
      "اطلب بتأمينك",
    ),
    "orders": MessageLookupByLibrary.simpleMessage("الطلبات"),
    "otherCompany": MessageLookupByLibrary.simpleMessage("أخرى"),
    "otpBody": MessageLookupByLibrary.simpleMessage(
      "لقد أرسلنا رمزاً مكوناً من 6 أرقام إلى بريدك الإلكتروني",
    ),
    "otpBodyPhone": m19,
    "otpSentTo": m20,
    "otpTitle": MessageLookupByLibrary.simpleMessage("أدخل رمز التحقق (OTP)"),
    "ourBranches": MessageLookupByLibrary.simpleMessage("فروعنا"),
    "ourServices": MessageLookupByLibrary.simpleMessage("خدماتنا"),
    "outForDeleivery": MessageLookupByLibrary.simpleMessage("خرج للتوصيل"),
    "outForDelivery_desc": MessageLookupByLibrary.simpleMessage(
      "طلبك في الطريق",
    ),
    "outOfStock": MessageLookupByLibrary.simpleMessage("نفذ من المخزون"),
    "outOfStock1": MessageLookupByLibrary.simpleMessage(
      "أحد المنتجات غير متوفر في المخزون",
    ),
    "password": MessageLookupByLibrary.simpleMessage("كلمة المرور"),
    "passwordConfirmation": MessageLookupByLibrary.simpleMessage(
      "تأكيد كلمة المرور",
    ),
    "passwordLengthValidation": MessageLookupByLibrary.simpleMessage(
      "يجب أن تكون كلمة المرور 6 أحرف على الأقل",
    ),
    "passwordValidation": MessageLookupByLibrary.simpleMessage(
      "كلمة المرور والتأكيد غير متطابقين",
    ),
    "paymentSuccess": MessageLookupByLibrary.simpleMessage("تم الدفع بنجاح"),
    "paymentSuccessMessage": MessageLookupByLibrary.simpleMessage(
      "تم إتمام عملية الدفع بنجاح وتم تقديم طلبك.",
    ),
    "paymentType": MessageLookupByLibrary.simpleMessage("طريقة الدفع"),
    "paymentValidation": MessageLookupByLibrary.simpleMessage(
      "يرجى اختيار طريقة الدفع",
    ),
    "personalInfo": MessageLookupByLibrary.simpleMessage("المعلومات الشخصية"),
    "pharmacyAddress": MessageLookupByLibrary.simpleMessage("عنوان الصيدلية"),
    "pharmacyPickup": MessageLookupByLibrary.simpleMessage(
      "استلام من الصيدلية",
    ),
    "phoneNumber": MessageLookupByLibrary.simpleMessage("رقم الهاتف"),
    "pickImage": MessageLookupByLibrary.simpleMessage("اختر صورة"),
    "pickVideo": MessageLookupByLibrary.simpleMessage("اختر فيديو"),
    "placeOrder": MessageLookupByLibrary.simpleMessage("تأكيد الطلب"),
    "pleaseSelectAddress": MessageLookupByLibrary.simpleMessage(
      "من فضلك قم بإختيار عنوان التوصيل اولا",
    ),
    "pleaseSelectRating": MessageLookupByLibrary.simpleMessage(
      "يرجى اختيار تقييم",
    ),
    "point": MessageLookupByLibrary.simpleMessage("نقطة"),
    "pointHint": MessageLookupByLibrary.simpleMessage(
      "استخدم هذا الرمز لاستبدال نقاطك",
    ),
    "preparingOrder": MessageLookupByLibrary.simpleMessage("جاري تجهيز طلبك"),
    "prescription": MessageLookupByLibrary.simpleMessage("روشتة"),
    "prescriptionBody": MessageLookupByLibrary.simpleMessage(
      "ارفع روشتتك وسنجهز طلبك",
    ),
    "prescriptionNote": MessageLookupByLibrary.simpleMessage("ملاحظات الروشتة"),
    "prescriptionNoteHint": MessageLookupByLibrary.simpleMessage(
      "أضف أي ملاحظات إضافية للصيدلي",
    ),
    "prescriptionOrder": MessageLookupByLibrary.simpleMessage("طلب روشتة"),
    "prescriptionOrders": MessageLookupByLibrary.simpleMessage(
      "طلبات الروشتات",
    ),
    "prescriptionRequired": MessageLookupByLibrary.simpleMessage(
      "يرجى رفع صورة الروشتة",
    ),
    "prescriptionSubmitted": MessageLookupByLibrary.simpleMessage(
      "تم إرسال طلبك بنجاح",
    ),
    "prescriptionTitle": MessageLookupByLibrary.simpleMessage(
      "اطلب أدويتك بسهولة",
    ),
    "priceRange": MessageLookupByLibrary.simpleMessage("نطاق السعر"),
    "privacyPolicy": MessageLookupByLibrary.simpleMessage("سياسة الخصوصية"),
    "productAddedToCartSuccess": MessageLookupByLibrary.simpleMessage(
      "تمت إضافة المنتج إلى السلة بنجاح",
    ),
    "productDetails": MessageLookupByLibrary.simpleMessage("تفاصيل المنتج"),
    "productInfo": MessageLookupByLibrary.simpleMessage("معلومات المنتج"),
    "products": MessageLookupByLibrary.simpleMessage("المنتجات"),
    "profile": MessageLookupByLibrary.simpleMessage("الملف الشخصي"),
    "profileImage": MessageLookupByLibrary.simpleMessage("صورة الملف الشخصي"),
    "profileUpdated": MessageLookupByLibrary.simpleMessage(
      "تم تحديث الملف الشخصي بنجاح",
    ),
    "promotionDetailsTitle": MessageLookupByLibrary.simpleMessage(
      "تفاصيل العرض",
    ),
    "quoteAddressNeeded": MessageLookupByLibrary.simpleMessage(
      "اختر عنوان التوصيل لتأكيد تكلفة الشحن.",
    ),
    "quoteCouponDiscount": MessageLookupByLibrary.simpleMessage("خصم القسيمة"),
    "quoteFailure": MessageLookupByLibrary.simpleMessage(
      "تعذر تحديث الأسعار. يرجى إعادة المحاولة.",
    ),
    "quoteGuest": MessageLookupByLibrary.simpleMessage(
      "سجّل الدخول لحساب أسعار العروض الحالية.",
    ),
    "quoteHintBuy": MessageLookupByLibrary.simpleMessage(
      "أضف المزيد من المنتجات المشمولة للحصول على العرض",
    ),
    "quoteHintLimit": MessageLookupByLibrary.simpleMessage(
      "لقد وصلت إلى الحد الأقصى لهذا العرض.",
    ),
    "quoteHintReward": MessageLookupByLibrary.simpleMessage(
      "أضف منتجات الهدية",
    ),
    "quoteHintSpend": MessageLookupByLibrary.simpleMessage(
      "أنفق مبلغًا إضافيًا للحصول على العرض",
    ),
    "quotePickupUnsupported": MessageLookupByLibrary.simpleMessage(
      "تسعير الاستلام من الفرع غير مدعوم في مواصفات واجهة التسعير الحالية.",
    ),
    "quotePreviewCheckoutBlocked": MessageLookupByLibrary.simpleMessage(
      "معاينة الأسعار فقط. إتمام الطلب غير متاح حتى اكتمال ربط مسار الطلب الجديد.",
    ),
    "quotePromotionDiscount": MessageLookupByLibrary.simpleMessage(
      "خصومات العروض",
    ),
    "quoteRateLimited": MessageLookupByLibrary.simpleMessage(
      "تم تقييد طلبات التسعير مؤقتًا. يرجى الانتظار قبل إعادة المحاولة.",
    ),
    "quoteRetry": MessageLookupByLibrary.simpleMessage("إعادة محاولة التسعير"),
    "quoteStale": MessageLookupByLibrary.simpleMessage(
      "هذه الأسعار غير محدثة وغير مؤكدة.",
    ),
    "quoteSubtotal": MessageLookupByLibrary.simpleMessage(
      "المجموع قبل الخصومات",
    ),
    "quoteUpdating": MessageLookupByLibrary.simpleMessage(
      "جارٍ تحديث الأسعار…",
    ),
    "rateProduct": MessageLookupByLibrary.simpleMessage("تقييم المنتج"),
    "rated": MessageLookupByLibrary.simpleMessage("تم التقييم"),
    "ratingError": MessageLookupByLibrary.simpleMessage("خطأ في إرسال التقييم"),
    "realtimeConnecting": MessageLookupByLibrary.simpleMessage(
      "جارٍ إعادة الاتصال",
    ),
    "realtimeDelayed": MessageLookupByLibrary.simpleMessage(
      "قد تتأخر التحديثات",
    ),
    "realtimeLive": MessageLookupByLibrary.simpleMessage("تحديثات مباشرة"),
    "recommendedProducts": MessageLookupByLibrary.simpleMessage("موصى به"),
    "region": MessageLookupByLibrary.simpleMessage("المنطقة"),
    "register": MessageLookupByLibrary.simpleMessage("تسجيل"),
    "registerBody": MessageLookupByLibrary.simpleMessage(
      "خطوات بسيطة وسريعة لبدء رحلتك معنا",
    ),
    "registerTitle": MessageLookupByLibrary.simpleMessage(
      "سعداء بانضمامك إلينا!",
    ),
    "resendCode": MessageLookupByLibrary.simpleMessage("إعادة الإرسال"),
    "reset": MessageLookupByLibrary.simpleMessage("إعادة تعيين"),
    "resetPassword": MessageLookupByLibrary.simpleMessage(
      "إعادة تعيين كلمة المرور",
    ),
    "resetPasswordBody": MessageLookupByLibrary.simpleMessage(
      "أدخل رمز التحقق وكلمة المرور الجديدة",
    ),
    "returns": MessageLookupByLibrary.simpleMessage("مرتجع"),
    "returns_desc": MessageLookupByLibrary.simpleMessage("تم إرجاع الطلب"),
    "reviewingOrder": MessageLookupByLibrary.simpleMessage("جاري مراجعة طلبك"),
    "saveChanges": MessageLookupByLibrary.simpleMessage("حفظ التغييرات"),
    "saveLocation": MessageLookupByLibrary.simpleMessage("حفظ العنوان"),
    "searchHint": MessageLookupByLibrary.simpleMessage("بحث ... "),
    "seeAll": MessageLookupByLibrary.simpleMessage("عرض الكل"),
    "seeMore": MessageLookupByLibrary.simpleMessage("عرض المزيد"),
    "selectInsuranceCompany": MessageLookupByLibrary.simpleMessage(
      "اختر شركة التأمين",
    ),
    "selectProvince": MessageLookupByLibrary.simpleMessage("اختر المحافظة"),
    "selectRegion": MessageLookupByLibrary.simpleMessage("اختر المنطقة"),
    "selectSortMethod": MessageLookupByLibrary.simpleMessage(
      "اختر طريقة الترتيب",
    ),
    "sendCode": MessageLookupByLibrary.simpleMessage("إرسال الرمز"),
    "settings": MessageLookupByLibrary.simpleMessage("الإعدادات"),
    "shippingCost": MessageLookupByLibrary.simpleMessage("تكلفة الشحن"),
    "shopAllProducts": MessageLookupByLibrary.simpleMessage(
      "تسوّق كل المنتجات",
    ),
    "showLess": MessageLookupByLibrary.simpleMessage("عرض أقل"),
    "showMore": MessageLookupByLibrary.simpleMessage("عرض المزيد"),
    "similarProducts": MessageLookupByLibrary.simpleMessage("منتجات مشابهة"),
    "similarProductsNote": MessageLookupByLibrary.simpleMessage(
      "للتصفح فقط، ولا يعني عرضها أنه يمكن استبدال أحدها بالآخر.",
    ),
    "sku": MessageLookupByLibrary.simpleMessage("رمز المنتج"),
    "somethingWentWrong": MessageLookupByLibrary.simpleMessage("حدث خطأ ما"),
    "sortBy": MessageLookupByLibrary.simpleMessage("ترتيب حسب"),
    "sortNewest": MessageLookupByLibrary.simpleMessage("الأحدث"),
    "sortOldest": MessageLookupByLibrary.simpleMessage("الأقدم"),
    "sortPopular": MessageLookupByLibrary.simpleMessage("الأكثر شعبية"),
    "sortPriceAsc": MessageLookupByLibrary.simpleMessage(
      "السعر: من الأقل للأعلى",
    ),
    "sortPriceDesc": MessageLookupByLibrary.simpleMessage(
      "السعر: من الأعلى للأقل",
    ),
    "specialOptions": MessageLookupByLibrary.simpleMessage("خيارات خاصة"),
    "startConversation": MessageLookupByLibrary.simpleMessage("بدء المحادثة"),
    "startConversationHint": MessageLookupByLibrary.simpleMessage(
      "اكتب رسالتك للتواصل مع فريق الدعم",
    ),
    "startNow": MessageLookupByLibrary.simpleMessage("ابدأ الآن"),
    "stock": MessageLookupByLibrary.simpleMessage("المخزون"),
    "subCategory": MessageLookupByLibrary.simpleMessage("الفئة الفرعية"),
    "submitPrescription": MessageLookupByLibrary.simpleMessage("إرسال الطلب"),
    "submitRating": MessageLookupByLibrary.simpleMessage("إرسال التقييم"),
    "supportTeam": MessageLookupByLibrary.simpleMessage("فريق الدعم"),
    "supportTickets": MessageLookupByLibrary.simpleMessage("تذاكر الدعم"),
    "tapToCapture": MessageLookupByLibrary.simpleMessage("انقر لالتقاط"),
    "termsAndCon": MessageLookupByLibrary.simpleMessage("الشروط والأحكام"),
    "thankYouForRating": MessageLookupByLibrary.simpleMessage("شكراً لتقييمك!"),
    "thereIsError": MessageLookupByLibrary.simpleMessage("حدث خطأ"),
    "ticketClosed": MessageLookupByLibrary.simpleMessage("مغلقة"),
    "ticketClosedReply": MessageLookupByLibrary.simpleMessage(
      "هذه التذكرة مغلقة",
    ),
    "ticketInProgress": MessageLookupByLibrary.simpleMessage("قيد المعالجة"),
    "ticketMessage": MessageLookupByLibrary.simpleMessage("تفاصيل المشكلة"),
    "ticketMessageHint": MessageLookupByLibrary.simpleMessage(
      "اشرح المشكلة بالتفصيل...",
    ),
    "ticketOpen": MessageLookupByLibrary.simpleMessage("مفتوحة"),
    "ticketPending": MessageLookupByLibrary.simpleMessage("معلقة"),
    "ticketTitle": MessageLookupByLibrary.simpleMessage("عنوان التذكرة"),
    "ticketTitleHint": MessageLookupByLibrary.simpleMessage(
      "اكتب عنواناً مختصراً للمشكلة",
    ),
    "ticketToday": MessageLookupByLibrary.simpleMessage("اليوم"),
    "ticketYesterday": MessageLookupByLibrary.simpleMessage("أمس"),
    "to": MessageLookupByLibrary.simpleMessage("إلى"),
    "total": MessageLookupByLibrary.simpleMessage("الإجمالي"),
    "totalPrice": MessageLookupByLibrary.simpleMessage("السعر الإجمالي"),
    "trackOnMap": MessageLookupByLibrary.simpleMessage("تتبع على الخريطة"),
    "trackOrder": MessageLookupByLibrary.simpleMessage("تتبع الطلب"),
    "tryAgain": MessageLookupByLibrary.simpleMessage("إعادة المحاولة"),
    "typeMessage": MessageLookupByLibrary.simpleMessage("اكتب رسالتك..."),
    "underReview": MessageLookupByLibrary.simpleMessage("قيد المراجعة"),
    "underReview_desc": MessageLookupByLibrary.simpleMessage(
      "طلبك قيد المراجعة",
    ),
    "updateBody": MessageLookupByLibrary.simpleMessage(
      "تم إصدار نسخة جديدة من التطبيق تتضمن تحسينات وإصلاحات مهمة.",
    ),
    "updateBody1": MessageLookupByLibrary.simpleMessage(
      "أداء أسرع وتحسينات في الواجهة.",
    ),
    "updateBody2": MessageLookupByLibrary.simpleMessage("إصلاح الأخطاء."),
    "updateBody3": MessageLookupByLibrary.simpleMessage("حدث الآن"),
    "updateProfile": MessageLookupByLibrary.simpleMessage("تحديث الملف الشخصي"),
    "updateTitle": MessageLookupByLibrary.simpleMessage("تحديث متاح"),
    "uploadPrescription": MessageLookupByLibrary.simpleMessage("رفع الروشتة"),
    "uploadPrescriptionHint": MessageLookupByLibrary.simpleMessage(
      "انقر لالتقاط صورة أو اختر من المعرض",
    ),
    "validation": MessageLookupByLibrary.simpleMessage("هذا الحقل مطلوب"),
    "viewConversation": MessageLookupByLibrary.simpleMessage("عرض المحادثة"),
    "visa": MessageLookupByLibrary.simpleMessage("بطاقة دفع بنكية"),
    "weight": MessageLookupByLibrary.simpleMessage("الوزن"),
    "welcome": MessageLookupByLibrary.simpleMessage("مرحباً"),
    "youHave": MessageLookupByLibrary.simpleMessage("لديك"),
    "youWillWin": MessageLookupByLibrary.simpleMessage("ستحصل على"),
    "youWillWin2": MessageLookupByLibrary.simpleMessage("نقاط"),
  };
}
