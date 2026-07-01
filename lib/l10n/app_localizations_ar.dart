// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get app_title => 'نظام نقاط البيع';

  @override
  String get common_retry => 'إعادة المحاولة';

  @override
  String get common_cancel => 'إلغاء';

  @override
  String get common_save => 'حفظ';

  @override
  String get common_create => 'إنشاء';

  @override
  String get common_edit => 'تعديل';

  @override
  String get common_delete => 'حذف';

  @override
  String get common_close => 'إغلاق';

  @override
  String get common_view => 'عرض';

  @override
  String get common_actions => 'الإجراءات';

  @override
  String get common_status => 'الحالة';

  @override
  String get common_search => 'بحث';

  @override
  String get common_notes => 'ملاحظات';

  @override
  String get common_required => 'مطلوب';

  @override
  String get common_active => 'نشط';

  @override
  String get common_inactive => 'غير نشط';

  @override
  String get common_all => 'الكل';

  @override
  String get common_none => 'لا شيء';

  @override
  String get common_optional => 'اختياري';

  @override
  String get common_confirm => 'تأكيد';

  @override
  String get common_type_confirm => 'اكتب CONFIRM';

  @override
  String get common_please_type_confirm => 'يرجى كتابة CONFIRM';

  @override
  String get common_discard_unsaved_title => 'تجاهل التغييرات غير المحفوظة؟';

  @override
  String get common_discard_unsaved_message => 'لديك تعديلات غير محفوظة.';

  @override
  String get common_keep_editing => 'متابعة التعديل';

  @override
  String get common_discard => 'تجاهل';

  @override
  String get common_show_inactive => 'عرض غير النشط';

  @override
  String get common_show_resolved => 'عرض المعالج';

  @override
  String get common_save_and_new => 'حفظ وإضافة جديد';

  @override
  String get common_date => 'التاريخ';

  @override
  String get common_name => 'الاسم';

  @override
  String get common_address => 'العنوان';

  @override
  String get common_phone => 'الهاتف';

  @override
  String get common_role => 'الدور';

  @override
  String get common_full_name => 'الاسم الكامل';

  @override
  String get common_username => 'اسم المستخدم';

  @override
  String get common_password => 'كلمة المرور';

  @override
  String get common_filter_category => 'الفئة';

  @override
  String get common_image => 'الصورة';

  @override
  String get common_qty => 'الكمية';

  @override
  String get common_total => 'المجموع';

  @override
  String get common_type => 'النوع';

  @override
  String get common_message => 'الرسالة';

  @override
  String get common_created => 'تاريخ الإنشاء';

  @override
  String get common_resolved => 'تمت معالجته';

  @override
  String get common_product => 'المنتج';

  @override
  String get common_invoice => 'الفاتورة';

  @override
  String get common_supplier => 'المورّد';

  @override
  String get common_payment => 'الدفع';

  @override
  String get common_created_at => 'تاريخ الإنشاء';

  @override
  String get common_reason => 'السبب';

  @override
  String get common_language => 'اللغة';

  @override
  String get common_english => 'الإنجليزية';

  @override
  String get common_arabic => 'العربية';

  @override
  String get common_low_stock => 'مخزون منخفض';

  @override
  String get common_expiry_soon => 'قريب الانتهاء';

  @override
  String get role_admin => 'مدير النظام';

  @override
  String get role_manager => 'مدير';

  @override
  String get role_cashier => 'كاشير';

  @override
  String get sale_status_paid => 'مدفوع';

  @override
  String get sale_status_voided => 'ملغى';

  @override
  String get purchase_status_posted => 'مرحّل';

  @override
  String get purchase_status_canceled => 'ملغى';

  @override
  String get alert_type_low_stock => 'مخزون منخفض';

  @override
  String get alert_type_expiry_soon => 'قريب الانتهاء';

  @override
  String get alert_type_expired => 'منتهي';

  @override
  String get payment_cash => 'نقدًا';

  @override
  String get payment_card => 'بطاقة';

  @override
  String get payment_mixed => 'مختلط';

  @override
  String get shell_initializing_db => 'جاري تجهيز قاعدة البيانات المحلية...';

  @override
  String get shell_brand => 'نقاط البيع';

  @override
  String get shell_logout => 'تسجيل الخروج';

  @override
  String get shell_local_offline_mode => 'وضع عمل محلي';

  @override
  String get shell_global_search => 'بحث عام';

  @override
  String shell_home_prefix(String title) {
    return 'الرئيسية / $title';
  }

  @override
  String get nav_group_operations => 'العمليات';

  @override
  String get nav_group_inventory => 'المخزن';

  @override
  String get nav_group_administration => 'الإدارة';

  @override
  String get nav_pos => 'نقطة البيع';

  @override
  String get nav_sales_history => 'سجل المبيعات';

  @override
  String get nav_products => 'المنتجات';

  @override
  String get nav_vegetables => 'الخضروات';

  @override
  String get nav_categories => 'الفئات';

  @override
  String get nav_suppliers => 'الموردون';

  @override
  String get nav_purchases => 'المشتريات';

  @override
  String get nav_receipts => 'الإيصالات';

  @override
  String get nav_alerts => 'التنبيهات';

  @override
  String get nav_users => 'المستخدمون';

  @override
  String get nav_settings => 'الإعدادات';

  @override
  String get nav_receipt_setup => 'إعداد الإيصال';

  @override
  String get topbar_warehouse => 'المخزن';

  @override
  String get section_pos_label => 'نقطة البيع / الكاشير';

  @override
  String get section_pos_subtitle =>
      'بيع المنتجات وتسوية الفواتير وطباعة الإيصالات.';

  @override
  String get section_warehouse_label => 'المستودع / المخزون';

  @override
  String get section_warehouse_subtitle =>
      'تتبع المخزون والمشتريات والموردين والتنبيهات.';

  @override
  String get launch_open_module => 'فتح الوحدة';

  @override
  String warehouse_low_stock_count(String count) {
    return '$count منخفض المخزون';
  }

  @override
  String get warehouse_purchase_orders => 'طلبات الشراء';

  @override
  String warehouse_pending_count(String count) {
    return '$count معلق';
  }

  @override
  String get warehouse_stock_value => 'قيمة المخزون';

  @override
  String get login_welcome_back => 'مرحبًا بعودتك';

  @override
  String get login_sign_in_hint => 'سجّل دخولك إلى حسابك للمتابعة.';

  @override
  String get login_sign_in => 'تسجيل الدخول';

  @override
  String get login_username_required => 'اسم المستخدم مطلوب';

  @override
  String get login_password_required => 'كلمة المرور مطلوبة';

  @override
  String get login_demo_accounts => 'الحسابات التجريبية';

  @override
  String get login_demo_accounts_values =>
      'المدير: admin / admin123\\nالمشرف: manager / manager123\\nالكاشير: cashier / cashier123';

  @override
  String get login_hero_title => 'عزّز\\nمبيعاتك';

  @override
  String get login_hero_subtitle =>
      'نظام نقطة بيع حديث وسريع، مصمم لمساعدتك في إدارة مخزونك ومعالجة المبيعات بأمان وتشغيل عملك بسلاسة.';

  @override
  String get settings_title => 'الإعدادات';

  @override
  String settings_last_update(String value) {
    return 'آخر تحديث: $value';
  }

  @override
  String get settings_market_name => 'اسم السوق *';

  @override
  String get settings_receipt_footer => 'تذييل الإيصال';

  @override
  String get settings_language => 'اللغة';

  @override
  String get settings_receipt_setup_title => 'إعداد الإيصال';

  @override
  String get settings_receipt_setup_subtitle =>
      'تعديل رأس وتذييل الإيصال ومعاينته مباشرة.';

  @override
  String get settings_receipt_saved => 'تم حفظ معلومات الإيصال';

  @override
  String get settings_save_receipt_setup => 'حفظ إعداد الإيصال';

  @override
  String get settings_receipt_preview => 'معاينة الإيصال';

  @override
  String get settings_market_name_placeholder => 'اسم السوق';

  @override
  String get settings_invoice_preview => 'الفاتورة: معاينة';

  @override
  String get settings_sample_product => 'منتج تجريبي';

  @override
  String get settings_sample_item_line => '1 × د.ع 500';

  @override
  String get settings_sample_total_amount => 'د.ع 500';

  @override
  String get settings_receipt_footer_placeholder => 'تذييل الإيصال';

  @override
  String get users_title => 'المستخدمون';

  @override
  String get users_subtitle =>
      'إدارة حسابات المستخدمين والأدوار وحالة التفعيل.';

  @override
  String get users_search_hint => 'البحث عن مستخدم';

  @override
  String get users_create_user => 'إنشاء مستخدم';

  @override
  String get users_edit_user => 'تعديل مستخدم';

  @override
  String get users_no_users => 'لا يوجد مستخدمون';

  @override
  String get users_no_users_message =>
      'أنشئ مستخدمين للمديرين والمشرفين والكاشير.';

  @override
  String get users_delete_user => 'حذف مستخدم';

  @override
  String users_delete_user_message(String username) {
    return 'حذف \"$username\" نهائيًا؟';
  }

  @override
  String get users_deleted => 'تم حذف المستخدم';

  @override
  String get users_password_keep => 'كلمة المرور (اتركها فارغة للإبقاء عليها)';

  @override
  String get users_password_required => 'كلمة المرور *';

  @override
  String get categories_title => 'الفئات';

  @override
  String get categories_subtitle => 'إنشاء وإدارة فئات المنتجات.';

  @override
  String get categories_search_hint => 'البحث عن فئة';

  @override
  String get categories_no_categories => 'لا توجد فئات';

  @override
  String get categories_no_categories_message => 'أضف فئتك الأولى.';

  @override
  String get categories_description => 'الوصف';

  @override
  String get categories_create => 'إنشاء فئة';

  @override
  String get categories_edit => 'تعديل فئة';

  @override
  String get categories_delete_title => 'حذف الفئة';

  @override
  String categories_delete_message(String name) {
    return 'حذف \"$name\" نهائيًا؟';
  }

  @override
  String get categories_deleted => 'تم حذف الفئة';

  @override
  String get suppliers_title => 'الموردون';

  @override
  String get suppliers_subtitle => 'إدارة بيانات الاتصال والحالة للموردين.';

  @override
  String get suppliers_search_hint => 'البحث عن مورد';

  @override
  String get suppliers_no_suppliers => 'لا يوجد موردون';

  @override
  String get suppliers_no_suppliers_message =>
      'أضف موردًا واحدًا على الأقل للمشتريات.';

  @override
  String get suppliers_create => 'إنشاء مورد';

  @override
  String get suppliers_edit => 'تعديل مورد';

  @override
  String get suppliers_delete_title => 'حذف المورد';

  @override
  String suppliers_delete_message(String name) {
    return 'حذف \"$name\" نهائيًا؟';
  }

  @override
  String get suppliers_deleted => 'تم حذف المورد';

  @override
  String get products_today_sales => 'مبيعات اليوم';

  @override
  String get products_warehouse_linked => 'مرتبط بالمستودع';

  @override
  String get products_invoices_today => 'فواتير اليوم';

  @override
  String get products_from_pos => 'من نقطة البيع';

  @override
  String get products_average_basket => 'متوسط السلة';

  @override
  String get products_sales_invoices => 'المبيعات / الفواتير';

  @override
  String get products_vegetables => 'الخضروات';

  @override
  String get products_vegetables_required_subtitle =>
      'فئة الخضروات مطلوبة قبل إضافة العناصر.';

  @override
  String get products_create_vegetables_first => 'أنشئ فئة الخضروات أولًا';

  @override
  String get products_create_vegetables_message =>
      'أنشئها مباشرة هنا، ثم ابدأ بإضافة عناصر الخضروات.';

  @override
  String get products_create_vegetables => 'إنشاء فئة الخضروات';

  @override
  String get products_vegetables_created => 'تم إنشاء فئة الخضروات';

  @override
  String get products_vegetables_inventory => 'مخزون الخضروات';

  @override
  String get products_vegetables_inventory_subtitle =>
      'إدارة عناصر الخضروات والمخزون.';

  @override
  String get products_title => 'المنتجات';

  @override
  String get products_subtitle =>
      'إدارة كتالوج المنتجات والتسعير والمخزون وتاريخ الانتهاء.';

  @override
  String get products_search_hint => 'البحث بالاسم أو الباركود';

  @override
  String get products_status_filter => 'الحالة';

  @override
  String get products_no_products => 'لا توجد منتجات';

  @override
  String get products_no_products_message =>
      'جرّب تغيير الفلاتر أو أنشئ منتجًا.';

  @override
  String get products_no_vegetables => 'لا توجد خضروات';

  @override
  String get products_no_vegetables_message => 'أنشئ أول عنصر خضروات.';

  @override
  String get products_barcode => 'الباركود';

  @override
  String get products_buy => 'شراء';

  @override
  String get products_sell => 'بيع';

  @override
  String get products_min => 'الحد الأدنى';

  @override
  String get products_delete_title => 'حذف المنتج';

  @override
  String products_delete_message(String name) {
    return 'سيتم حذف \"$name\" من قائمة المنتجات. المتابعة؟';
  }

  @override
  String get products_deleted => 'تم حذف المنتج';

  @override
  String get products_saved => 'تم حفظ المنتج';

  @override
  String get products_create => 'إنشاء منتج';

  @override
  String get products_edit => 'تعديل منتج';

  @override
  String get products_purchase_price => 'سعر الشراء *';

  @override
  String get products_sale_price => 'سعر البيع *';

  @override
  String get products_sale_price_kg => 'سعر البيع (لكل كغم) *';

  @override
  String get products_product_image => 'صورة المنتج (اختياري)';

  @override
  String get products_browse => 'تصفح';

  @override
  String get products_min_qty => 'الحد الأدنى للكمية *';

  @override
  String get products_min_qty_kg => 'الحد الأدنى للكمية (كغم) *';

  @override
  String get products_current_qty => 'الكمية الحالية';

  @override
  String get products_current_qty_manual => 'الكمية الحالية (يدوي) *';

  @override
  String get products_current_qty_kg => 'الكمية الحالية (كغم)';

  @override
  String get products_current_qty_kg_manual => 'الكمية الحالية (كغم، يدوي) *';

  @override
  String get products_expiry_date => 'تاريخ الانتهاء';

  @override
  String get products_manual_adjust => 'تعديل المخزون يدويًا';

  @override
  String get products_manual_adjust_subtitle =>
      'فعّل فقط لتصحيح المخزون المتحكم به.';

  @override
  String get products_invalid_number => 'رقم غير صالح';

  @override
  String get products_must_be_positive => 'يجب أن يكون صفرًا أو موجبًا';

  @override
  String get products_create_vegetables_first_short =>
      'أنشئ فئة \"الخضروات\" أولًا.';

  @override
  String get purchases_title => 'المشتريات';

  @override
  String get purchases_subtitle => 'إنشاء فواتير الشراء وإدارة حالة الترحيل.';

  @override
  String get purchases_search_hint => 'البحث عن فاتورة';

  @override
  String get purchases_no_purchases => 'لا توجد مشتريات';

  @override
  String get purchases_no_purchases_message =>
      'أنشئ فاتورة شراء لزيادة المخزون.';

  @override
  String get purchases_create => 'إنشاء مشتريات';

  @override
  String get purchases_invoice_no => 'رقم الفاتورة *';

  @override
  String get purchases_items => 'العناصر';

  @override
  String get purchases_add_item => 'إضافة عنصر';

  @override
  String get purchases_add_line_item => 'أضف عنصرًا واحدًا على الأقل.';

  @override
  String get purchases_unit_cost => 'تكلفة الوحدة';

  @override
  String get purchases_stock_impact =>
      'تأثير المخزون: POSTED يضيف مخزونًا، CANCELED لا يضيف مخزونًا.';

  @override
  String get purchases_view => 'عرض';

  @override
  String get purchases_cancel_purchase => 'إلغاء الشراء';

  @override
  String get purchases_cancel_purchase_message =>
      'اكتب CONFIRM لإلغاء وعكس تأثير المخزون.';

  @override
  String get purchases_cancel_failed =>
      'تعذر الإلغاء: بعض كميات المنتجات مستهلكة بالفعل.';

  @override
  String get sales_title => 'سجل المبيعات';

  @override
  String get sales_subtitle => 'مراجعة الفواتير وإلغاؤها عند الحاجة.';

  @override
  String get sales_search_hint => 'البحث عن فاتورة أو كاشير';

  @override
  String get sales_no_sales => 'لا توجد مبيعات';

  @override
  String get sales_no_sales_message =>
      'أتمّ عملية بيع واحدة على الأقل من نقطة البيع.';

  @override
  String get sales_cashier => 'الكاشير';

  @override
  String get sales_amounts => 'المبالغ';

  @override
  String get sales_actions => 'الإجراءات';

  @override
  String sales_amount_summary(String gross, String returned, String net) {
    return 'الإجمالي $gross  |  المرتجع $returned  |  الصافي $net';
  }

  @override
  String get sales_void_sale => 'إلغاء البيع';

  @override
  String get sales_void_sale_message => 'اكتب CONFIRM لإلغاء هذه الفاتورة.';

  @override
  String get sales_void_reason => 'سبب الإلغاء';

  @override
  String get sales_required_audit => 'مطلوب للتدقيق';

  @override
  String sales_return_items(String invoice) {
    return 'إرجاع العناصر - $invoice';
  }

  @override
  String sales_sold_qty(String value) {
    return 'مباع $value';
  }

  @override
  String sales_remain_qty(String value) {
    return 'متبقٍ $value';
  }

  @override
  String get sales_return => 'إرجاع';

  @override
  String get sales_invalid => 'غير صالح';

  @override
  String sales_max(String value) {
    return 'الحد الأقصى $value';
  }

  @override
  String get sales_reason_required => 'السبب *';

  @override
  String get sales_return_success => 'تمت معالجة الإرجاع بنجاح';

  @override
  String get sales_process_return => 'معالجة الإرجاع';

  @override
  String get alerts_title => 'تنبيهات المخزون';

  @override
  String get alerts_subtitle => 'تتبع تحذيرات انخفاض المخزون وانتهاء الصلاحية.';

  @override
  String get alerts_search_hint => 'البحث عن تنبيه';

  @override
  String get alerts_no_alerts => 'لا توجد تنبيهات';

  @override
  String get alerts_no_alerts_message => 'كل شيء تحت السيطرة حاليًا.';

  @override
  String get alerts_unknown_product => 'منتج غير معروف';

  @override
  String get pos_cart_items_count => 'عدد عناصر السلة';

  @override
  String get pos_current_cart_qty => 'كمية السلة الحالية';

  @override
  String get pos_cart_total => 'إجمالي السلة (د.ع)';

  @override
  String get pos_live_cart_amount => 'مبلغ السلة المباشر';

  @override
  String get pos_selected_payment => 'طريقة الدفع المختارة';

  @override
  String get pos_checkout_mode => 'وضع الدفع';

  @override
  String get pos_title => 'نقطة البيع';

  @override
  String get pos_subtitle_default => 'امسح وادفع بسرعة مع البلاطات الملونة.';

  @override
  String get pos_subtitle_vegetables => 'وضع الخضروات: عرض عناصر الخضروات فقط.';

  @override
  String get pos_search_hint => 'مسح الباركود أو البحث بالاسم';

  @override
  String get pos_create_vegetables_first =>
      'أنشئ فئة \"الخضروات\" أولًا لاستخدام وضع الخضروات.';

  @override
  String get pos_all_items => 'جميع العناصر';

  @override
  String get pos_vegetables => 'الخضروات';

  @override
  String get pos_current_cart => 'السلة الحالية';

  @override
  String get pos_current_cart_subtitle => 'إدارة الكمية والدفع.';

  @override
  String get pos_quick_add_qty => 'إضافة كمية سريعة';

  @override
  String get pos_quick_add_hint => 'اكتب كمية كغم (مثال: 1 أو 1.5)';

  @override
  String get pos_add => 'إضافة';

  @override
  String get pos_adds_kg_last => 'يضيف كغم للعنصر الأخير المضاف';

  @override
  String get pos_adds_last => 'يضيف للعنصر الأخير المضاف';

  @override
  String get pos_no_items => 'لا توجد عناصر بعد';

  @override
  String get pos_no_items_message => 'أضف منتجات من اللوحة اليسرى لبدء الدفع.';

  @override
  String get pos_remove_item => 'إزالة العنصر';

  @override
  String get pos_notes_hint => 'اختياري';

  @override
  String get pos_preview_invoice => 'معاينة الفاتورة';

  @override
  String get pos_confirm_sale => 'تأكيد البيع';

  @override
  String pos_cannot_add_stock(String name, String value) {
    return 'لا يمكن إضافة أكثر من المخزون لـ $name (متاح للإضافة: $value).';
  }

  @override
  String get pos_valid_qty => 'أدخل كمية صالحة (مثال: 1 أو 1.5).';

  @override
  String get pos_no_last_item =>
      'لا يوجد عنصر أخير بعد. امسح أو أضف منتجًا أولًا.';

  @override
  String get pos_last_item_not_found =>
      'لم يُعثر على العنصر الأخير. أضف منتجًا مرة أخرى.';

  @override
  String pos_invoice_label(String value) {
    return 'الفاتورة: $value';
  }

  @override
  String pos_date_label(String value) {
    return 'التاريخ: $value';
  }

  @override
  String get receipts_daily => 'الإيصالات اليومية';

  @override
  String get receipts_monthly => 'الإيصالات الشهرية';

  @override
  String get receipts_daily_net => 'الصافي اليومي';

  @override
  String get receipts_daily_returns => 'المرتجعات اليومية';

  @override
  String get receipts_daily_avg => 'متوسط السلة اليومي';

  @override
  String get receipts_monthly_net => 'الصافي الشهري';

  @override
  String get receipts_monthly_returns => 'المرتجعات الشهرية';

  @override
  String get receipts_monthly_avg => 'متوسط السلة الشهري';

  @override
  String receipts_invoices_count(String count) {
    return '$count فاتورة';
  }

  @override
  String receipts_gross(String value) {
    return 'الإجمالي $value';
  }

  @override
  String get receipts_net_per_invoice => 'الصافي / الفواتير';

  @override
  String get receipts_daily_list => 'قائمة الفواتير اليومية';

  @override
  String get receipts_daily_list_subtitle =>
      'قائمة مقروءة مع الكاشير وتأثير الإرجاع.';

  @override
  String get receipts_no_daily => 'لا توجد إيصالات يومية';

  @override
  String get receipts_no_daily_message => 'لا توجد فواتير لليوم المحدد.';

  @override
  String receipts_net(String value) {
    return 'الصافي $value';
  }

  @override
  String receipts_gross_returned(String gross, String returned) {
    return 'الإجمالي $gross  •  المرتجع $returned';
  }

  @override
  String get receipts_monthly_summary => 'الملخص الشهري حسب اليوم';

  @override
  String get receipts_monthly_summary_subtitle =>
      'كل يوم مع عدد الفواتير والإجمالي والمرتجع والصافي.';

  @override
  String receipts_days_count(String count) {
    return '$count أيام';
  }

  @override
  String get receipts_no_monthly => 'لا توجد إيصالات شهرية';

  @override
  String get receipts_no_monthly_message => 'لا توجد فواتير للشهر المحدد.';

  @override
  String get product_low_stock_badge => 'مخزون منخفض';

  @override
  String product_in_stock(String value) {
    return 'في المخزون: $value';
  }

  @override
  String product_per_kg(String value) {
    return '$value /كغم';
  }

  @override
  String get unit_kg => 'كغم';

  @override
  String get errors_init_db => 'فشل تهيئة قاعدة البيانات المحلية.';

  @override
  String get errors_invalid_credentials =>
      'بيانات اعتماد غير صالحة أو حساب غير نشط.';

  @override
  String get errors_unique_barcode => 'الباركود موجود بالفعل.';

  @override
  String get errors_unique_username => 'اسم المستخدم موجود بالفعل.';

  @override
  String errors_db_generic(String error) {
    return 'خطأ في قاعدة البيانات: $error';
  }

  @override
  String get errors_delete_referenced_product =>
      'تعذر الحذف: المنتج مرجع في سجلات قاعدة البيانات.';

  @override
  String get errors_delete_category_linked =>
      'تعذر حذف الفئة: توجد منتجات مرتبطة بها.';

  @override
  String get errors_delete_supplier_linked =>
      'تعذر حذف المورد: توجد سجلات مشتريات مرتبطة به.';

  @override
  String get errors_delete_last_admin => 'تعذر حذف آخر مستخدم مدير.';

  @override
  String get errors_only_paid_return =>
      'يمكن معالجة الإرجاع للفواتير المدفوعة فقط.';

  @override
  String get errors_return_items_required =>
      'أضف كمية عنصر واحد على الأقل للإرجاع.';

  @override
  String get errors_return_qty_positive =>
      'يجب أن تكون كمية الإرجاع أكبر من الصفر.';

  @override
  String errors_return_qty_exceeds(String name) {
    return 'كمية الإرجاع تتجاوز الكمية المباعة لـ $name.';
  }

  @override
  String alerts_low_stock_message(String name) {
    return '$name أقل من الحد الأدنى للكمية.';
  }

  @override
  String get receipt_print_offline => 'الطابعة غير متصلة أو غير موصولة.';

  @override
  String receipt_print_sent(String name) {
    return 'تم إرسال الإيصال إلى الطابعة: $name';
  }

  @override
  String receipt_invoice(String value) {
    return 'الفاتورة: $value';
  }

  @override
  String receipt_date(String value) {
    return 'التاريخ: $value';
  }

  @override
  String receipt_payment(String value) {
    return 'الدفع: $value';
  }

  @override
  String get receipt_total => 'المجموع';

  @override
  String receipt_notes(String value) {
    return 'ملاحظات: $value';
  }
}
