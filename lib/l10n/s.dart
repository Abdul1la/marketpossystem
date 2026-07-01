import 'package:flutter/widgets.dart';

import 'app_localizations.dart';
import '../features/auth/domain/user_role.dart';
import '../features/shared/models/domain_enums.dart';

class S {
  const S._(this.localeName, this._l);

  final String localeName;
  final AppLocalizations? _l;

  static S _current = const S._('en', null);

  static const SDelegate delegate = SDelegate();

  static S of(BuildContext context) {
    final localizations = Localizations.of<S>(context, S);
    assert(localizations != null, 'No S localization found in context.');
    return localizations!;
  }

  static S get current => _current;

  bool get isArabic => localeName.startsWith('ar');

  String tr(String key, [Map<String, String> args = const {}]) {
    final l = _l;
    if (l == null) {
      return _interpolate(_fallbackEn[key] ?? key, args);
    }
    switch (key) {
      case 'app.title':
        return l.app_title;
      case 'common.retry':
        return l.common_retry;
      case 'common.cancel':
        return l.common_cancel;
      case 'common.save':
        return l.common_save;
      case 'common.create':
        return l.common_create;
      case 'common.edit':
        return l.common_edit;
      case 'common.delete':
        return l.common_delete;
      case 'common.close':
        return l.common_close;
      case 'common.view':
        return l.common_view;
      case 'common.actions':
        return l.common_actions;
      case 'common.status':
        return l.common_status;
      case 'common.search':
        return l.common_search;
      case 'common.notes':
        return l.common_notes;
      case 'common.required':
        return l.common_required;
      case 'common.active':
        return l.common_active;
      case 'common.inactive':
        return l.common_inactive;
      case 'common.all':
        return l.common_all;
      case 'common.none':
        return l.common_none;
      case 'common.optional':
        return l.common_optional;
      case 'common.confirm':
        return l.common_confirm;
      case 'common.type_confirm':
        return l.common_type_confirm;
      case 'common.please_type_confirm':
        return l.common_please_type_confirm;
      case 'common.discard_unsaved_title':
        return l.common_discard_unsaved_title;
      case 'common.discard_unsaved_message':
        return l.common_discard_unsaved_message;
      case 'common.keep_editing':
        return l.common_keep_editing;
      case 'common.discard':
        return l.common_discard;
      case 'common.show_inactive':
        return l.common_show_inactive;
      case 'common.show_resolved':
        return l.common_show_resolved;
      case 'common.save_and_new':
        return l.common_save_and_new;
      case 'common.date':
        return l.common_date;
      case 'common.name':
        return l.common_name;
      case 'common.address':
        return l.common_address;
      case 'common.phone':
        return l.common_phone;
      case 'common.role':
        return l.common_role;
      case 'common.full_name':
        return l.common_full_name;
      case 'common.username':
        return l.common_username;
      case 'common.password':
        return l.common_password;
      case 'common.filter_category':
        return l.common_filter_category;
      case 'common.image':
        return l.common_image;
      case 'common.qty':
        return l.common_qty;
      case 'common.total':
        return l.common_total;
      case 'common.type':
        return l.common_type;
      case 'common.message':
        return l.common_message;
      case 'common.created':
        return l.common_created;
      case 'common.resolved':
        return l.common_resolved;
      case 'common.product':
        return l.common_product;
      case 'common.invoice':
        return l.common_invoice;
      case 'common.supplier':
        return l.common_supplier;
      case 'common.payment':
        return l.common_payment;
      case 'common.created_at':
        return l.common_created_at;
      case 'common.reason':
        return l.common_reason;
      case 'common.language':
        return l.common_language;
      case 'common.english':
        return l.common_english;
      case 'common.arabic':
        return l.common_arabic;
      case 'common.low_stock':
        return l.common_low_stock;
      case 'common.expiry_soon':
        return l.common_expiry_soon;
      case 'role.admin':
        return l.role_admin;
      case 'role.manager':
        return l.role_manager;
      case 'role.cashier':
        return l.role_cashier;
      case 'sale_status.paid':
        return l.sale_status_paid;
      case 'sale_status.voided':
        return l.sale_status_voided;
      case 'purchase_status.posted':
        return l.purchase_status_posted;
      case 'purchase_status.canceled':
        return l.purchase_status_canceled;
      case 'alert_type.low_stock':
        return l.alert_type_low_stock;
      case 'alert_type.expiry_soon':
        return l.alert_type_expiry_soon;
      case 'alert_type.expired':
        return l.alert_type_expired;
      case 'payment.cash':
        return l.payment_cash;
      case 'payment.card':
        return l.payment_card;
      case 'payment.mixed':
        return l.payment_mixed;
      case 'shell.initializing_db':
        return l.shell_initializing_db;
      case 'shell.brand':
        return l.shell_brand;
      case 'shell.logout':
        return l.shell_logout;
      case 'shell.local_offline_mode':
        return l.shell_local_offline_mode;
      case 'shell.global_search':
        return l.shell_global_search;
      case 'shell.home_prefix':
        return l.shell_home_prefix(args['title'] ?? '');
      case 'nav.group.operations':
        return l.nav_group_operations;
      case 'nav.group.inventory':
        return l.nav_group_inventory;
      case 'nav.group.administration':
        return l.nav_group_administration;
      case 'nav.pos':
        return l.nav_pos;
      case 'nav.sales_history':
        return l.nav_sales_history;
      case 'nav.products':
        return l.nav_products;
      case 'nav.vegetables':
        return l.nav_vegetables;
      case 'nav.categories':
        return l.nav_categories;
      case 'nav.suppliers':
        return l.nav_suppliers;
      case 'nav.purchases':
        return l.nav_purchases;
      case 'nav.receipts':
        return l.nav_receipts;
      case 'nav.alerts':
        return l.nav_alerts;
      case 'nav.users':
        return l.nav_users;
      case 'nav.settings':
        return l.nav_settings;
      case 'nav.receipt_setup':
        return l.nav_receipt_setup;
      case 'topbar.warehouse':
        return l.topbar_warehouse;
      case 'section.pos.label':
        return l.section_pos_label;
      case 'section.pos.subtitle':
        return l.section_pos_subtitle;
      case 'section.warehouse.label':
        return l.section_warehouse_label;
      case 'section.warehouse.subtitle':
        return l.section_warehouse_subtitle;
      case 'launch.open_module':
        return l.launch_open_module;
      case 'warehouse.low_stock_count':
        return l.warehouse_low_stock_count(args['count'] ?? '');
      case 'warehouse.purchase_orders':
        return l.warehouse_purchase_orders;
      case 'warehouse.pending_count':
        return l.warehouse_pending_count(args['count'] ?? '');
      case 'warehouse.stock_value':
        return l.warehouse_stock_value;
      case 'login.welcome_back':
        return l.login_welcome_back;
      case 'login.sign_in_hint':
        return l.login_sign_in_hint;
      case 'login.sign_in':
        return l.login_sign_in;
      case 'login.username_required':
        return l.login_username_required;
      case 'login.password_required':
        return l.login_password_required;
      case 'login.demo_accounts':
        return l.login_demo_accounts;
      case 'login.demo_accounts_values':
        return l.login_demo_accounts_values;
      case 'login.hero_title':
        return l.login_hero_title;
      case 'login.hero_subtitle':
        return l.login_hero_subtitle;
      case 'settings.title':
        return l.settings_title;
      case 'settings.last_update':
        return l.settings_last_update(args['value'] ?? '');
      case 'settings.market_name':
        return l.settings_market_name;
      case 'settings.receipt_footer':
        return l.settings_receipt_footer;
      case 'settings.language':
        return l.settings_language;
      case 'settings.receipt_setup_title':
        return l.settings_receipt_setup_title;
      case 'settings.receipt_setup_subtitle':
        return l.settings_receipt_setup_subtitle;
      case 'settings.receipt_saved':
        return l.settings_receipt_saved;
      case 'settings.save_receipt_setup':
        return l.settings_save_receipt_setup;
      case 'settings.receipt_preview':
        return l.settings_receipt_preview;
      case 'settings.market_name_placeholder':
        return l.settings_market_name_placeholder;
      case 'settings.invoice_preview':
        return l.settings_invoice_preview;
      case 'settings.sample_product':
        return l.settings_sample_product;
      case 'settings.sample_item_line':
        return l.settings_sample_item_line;
      case 'settings.sample_total_amount':
        return l.settings_sample_total_amount;
      case 'settings.receipt_footer_placeholder':
        return l.settings_receipt_footer_placeholder;
      case 'users.title':
        return l.users_title;
      case 'users.subtitle':
        return l.users_subtitle;
      case 'users.search_hint':
        return l.users_search_hint;
      case 'users.create_user':
        return l.users_create_user;
      case 'users.edit_user':
        return l.users_edit_user;
      case 'users.no_users':
        return l.users_no_users;
      case 'users.no_users_message':
        return l.users_no_users_message;
      case 'users.delete_user':
        return l.users_delete_user;
      case 'users.delete_user_message':
        return l.users_delete_user_message(args['username'] ?? '');
      case 'users.deleted':
        return l.users_deleted;
      case 'users.password_keep':
        return l.users_password_keep;
      case 'users.password_required':
        return l.users_password_required;
      case 'categories.title':
        return l.categories_title;
      case 'categories.subtitle':
        return l.categories_subtitle;
      case 'categories.search_hint':
        return l.categories_search_hint;
      case 'categories.no_categories':
        return l.categories_no_categories;
      case 'categories.no_categories_message':
        return l.categories_no_categories_message;
      case 'categories.description':
        return l.categories_description;
      case 'categories.create':
        return l.categories_create;
      case 'categories.edit':
        return l.categories_edit;
      case 'categories.delete_title':
        return l.categories_delete_title;
      case 'categories.delete_message':
        return l.categories_delete_message(args['name'] ?? '');
      case 'categories.deleted':
        return l.categories_deleted;
      case 'suppliers.title':
        return l.suppliers_title;
      case 'suppliers.subtitle':
        return l.suppliers_subtitle;
      case 'suppliers.search_hint':
        return l.suppliers_search_hint;
      case 'suppliers.no_suppliers':
        return l.suppliers_no_suppliers;
      case 'suppliers.no_suppliers_message':
        return l.suppliers_no_suppliers_message;
      case 'suppliers.create':
        return l.suppliers_create;
      case 'suppliers.edit':
        return l.suppliers_edit;
      case 'suppliers.delete_title':
        return l.suppliers_delete_title;
      case 'suppliers.delete_message':
        return l.suppliers_delete_message(args['name'] ?? '');
      case 'suppliers.deleted':
        return l.suppliers_deleted;
      case 'products.today_sales':
        return l.products_today_sales;
      case 'products.warehouse_linked':
        return l.products_warehouse_linked;
      case 'products.invoices_today':
        return l.products_invoices_today;
      case 'products.from_pos':
        return l.products_from_pos;
      case 'products.average_basket':
        return l.products_average_basket;
      case 'products.sales_invoices':
        return l.products_sales_invoices;
      case 'products.vegetables':
        return l.products_vegetables;
      case 'products.vegetables_required_subtitle':
        return l.products_vegetables_required_subtitle;
      case 'products.create_vegetables_first':
        return l.products_create_vegetables_first;
      case 'products.create_vegetables_message':
        return l.products_create_vegetables_message;
      case 'products.create_vegetables':
        return l.products_create_vegetables;
      case 'products.vegetables_created':
        return l.products_vegetables_created;
      case 'products.vegetables_inventory':
        return l.products_vegetables_inventory;
      case 'products.vegetables_inventory_subtitle':
        return l.products_vegetables_inventory_subtitle;
      case 'products.title':
        return l.products_title;
      case 'products.subtitle':
        return l.products_subtitle;
      case 'products.search_hint':
        return l.products_search_hint;
      case 'products.status_filter':
        return l.products_status_filter;
      case 'products.no_products':
        return l.products_no_products;
      case 'products.no_products_message':
        return l.products_no_products_message;
      case 'products.no_vegetables':
        return l.products_no_vegetables;
      case 'products.no_vegetables_message':
        return l.products_no_vegetables_message;
      case 'products.barcode':
        return l.products_barcode;
      case 'products.buy':
        return l.products_buy;
      case 'products.sell':
        return l.products_sell;
      case 'products.min':
        return l.products_min;
      case 'products.delete_title':
        return l.products_delete_title;
      case 'products.delete_message':
        return l.products_delete_message(args['name'] ?? '');
      case 'products.deleted':
        return l.products_deleted;
      case 'products.saved':
        return l.products_saved;
      case 'products.create':
        return l.products_create;
      case 'products.edit':
        return l.products_edit;
      case 'products.purchase_price':
        return l.products_purchase_price;
      case 'products.sale_price':
        return l.products_sale_price;
      case 'products.sale_price_kg':
        return l.products_sale_price_kg;
      case 'products.product_image':
        return l.products_product_image;
      case 'products.browse':
        return l.products_browse;
      case 'products.min_qty':
        return l.products_min_qty;
      case 'products.min_qty_kg':
        return l.products_min_qty_kg;
      case 'products.current_qty':
        return l.products_current_qty;
      case 'products.current_qty_manual':
        return l.products_current_qty_manual;
      case 'products.current_qty_kg':
        return l.products_current_qty_kg;
      case 'products.current_qty_kg_manual':
        return l.products_current_qty_kg_manual;
      case 'products.expiry_date':
        return l.products_expiry_date;
      case 'products.manual_adjust':
        return l.products_manual_adjust;
      case 'products.manual_adjust_subtitle':
        return l.products_manual_adjust_subtitle;
      case 'products.invalid_number':
        return l.products_invalid_number;
      case 'products.must_be_positive':
        return l.products_must_be_positive;
      case 'products.create_vegetables_first_short':
        return l.products_create_vegetables_first_short;
      case 'purchases.title':
        return l.purchases_title;
      case 'purchases.subtitle':
        return l.purchases_subtitle;
      case 'purchases.search_hint':
        return l.purchases_search_hint;
      case 'purchases.no_purchases':
        return l.purchases_no_purchases;
      case 'purchases.no_purchases_message':
        return l.purchases_no_purchases_message;
      case 'purchases.create':
        return l.purchases_create;
      case 'purchases.invoice_no':
        return l.purchases_invoice_no;
      case 'purchases.items':
        return l.purchases_items;
      case 'purchases.add_item':
        return l.purchases_add_item;
      case 'purchases.add_line_item':
        return l.purchases_add_line_item;
      case 'purchases.unit_cost':
        return l.purchases_unit_cost;
      case 'purchases.stock_impact':
        return l.purchases_stock_impact;
      case 'purchases.view':
        return l.purchases_view;
      case 'purchases.cancel_purchase':
        return l.purchases_cancel_purchase;
      case 'purchases.cancel_purchase_message':
        return l.purchases_cancel_purchase_message;
      case 'purchases.cancel_failed':
        return l.purchases_cancel_failed;
      case 'sales.title':
        return l.sales_title;
      case 'sales.subtitle':
        return l.sales_subtitle;
      case 'sales.search_hint':
        return l.sales_search_hint;
      case 'sales.no_sales':
        return l.sales_no_sales;
      case 'sales.no_sales_message':
        return l.sales_no_sales_message;
      case 'sales.cashier':
        return l.sales_cashier;
      case 'sales.amounts':
        return l.sales_amounts;
      case 'sales.actions':
        return l.sales_actions;
      case 'sales.amount_summary':
        return l.sales_amount_summary(
          args['gross'] ?? '',
          args['returned'] ?? '',
          args['net'] ?? '',
        );
      case 'sales.void_sale':
        return l.sales_void_sale;
      case 'sales.void_sale_message':
        return l.sales_void_sale_message;
      case 'sales.void_reason':
        return l.sales_void_reason;
      case 'sales.required_audit':
        return l.sales_required_audit;
      case 'sales.return_items':
        return l.sales_return_items(args['invoice'] ?? '');
      case 'sales.sold_qty':
        return l.sales_sold_qty(args['value'] ?? '');
      case 'sales.remain_qty':
        return l.sales_remain_qty(args['value'] ?? '');
      case 'sales.return':
        return l.sales_return;
      case 'sales.invalid':
        return l.sales_invalid;
      case 'sales.max':
        return l.sales_max(args['value'] ?? '');
      case 'sales.reason_required':
        return l.sales_reason_required;
      case 'sales.return_success':
        return l.sales_return_success;
      case 'sales.process_return':
        return l.sales_process_return;
      case 'alerts.title':
        return l.alerts_title;
      case 'alerts.subtitle':
        return l.alerts_subtitle;
      case 'alerts.search_hint':
        return l.alerts_search_hint;
      case 'alerts.no_alerts':
        return l.alerts_no_alerts;
      case 'alerts.no_alerts_message':
        return l.alerts_no_alerts_message;
      case 'alerts.unknown_product':
        return l.alerts_unknown_product;
      case 'pos.cart_items_count':
        return l.pos_cart_items_count;
      case 'pos.current_cart_qty':
        return l.pos_current_cart_qty;
      case 'pos.cart_total':
        return l.pos_cart_total;
      case 'pos.live_cart_amount':
        return l.pos_live_cart_amount;
      case 'pos.selected_payment':
        return l.pos_selected_payment;
      case 'pos.checkout_mode':
        return l.pos_checkout_mode;
      case 'pos.title':
        return l.pos_title;
      case 'pos.subtitle_default':
        return l.pos_subtitle_default;
      case 'pos.subtitle_vegetables':
        return l.pos_subtitle_vegetables;
      case 'pos.search_hint':
        return l.pos_search_hint;
      case 'pos.create_vegetables_first':
        return l.pos_create_vegetables_first;
      case 'pos.all_items':
        return l.pos_all_items;
      case 'pos.vegetables':
        return l.pos_vegetables;
      case 'pos.current_cart':
        return l.pos_current_cart;
      case 'pos.current_cart_subtitle':
        return l.pos_current_cart_subtitle;
      case 'pos.quick_add_qty':
        return l.pos_quick_add_qty;
      case 'pos.quick_add_hint':
        return l.pos_quick_add_hint;
      case 'pos.add':
        return l.pos_add;
      case 'pos.adds_kg_last':
        return l.pos_adds_kg_last;
      case 'pos.adds_last':
        return l.pos_adds_last;
      case 'pos.no_items':
        return l.pos_no_items;
      case 'pos.no_items_message':
        return l.pos_no_items_message;
      case 'pos.remove_item':
        return l.pos_remove_item;
      case 'pos.notes_hint':
        return l.pos_notes_hint;
      case 'pos.preview_invoice':
        return l.pos_preview_invoice;
      case 'pos.confirm_sale':
        return l.pos_confirm_sale;
      case 'pos.cannot_add_stock':
        return l.pos_cannot_add_stock(args['name'] ?? '', args['value'] ?? '');
      case 'pos.valid_qty':
        return l.pos_valid_qty;
      case 'pos.no_last_item':
        return l.pos_no_last_item;
      case 'pos.last_item_not_found':
        return l.pos_last_item_not_found;
      case 'pos.invoice_label':
        return l.pos_invoice_label(args['value'] ?? '');
      case 'pos.date_label':
        return l.pos_date_label(args['value'] ?? '');
      case 'receipts.daily':
        return l.receipts_daily;
      case 'receipts.monthly':
        return l.receipts_monthly;
      case 'receipts.daily_net':
        return l.receipts_daily_net;
      case 'receipts.daily_returns':
        return l.receipts_daily_returns;
      case 'receipts.daily_avg':
        return l.receipts_daily_avg;
      case 'receipts.monthly_net':
        return l.receipts_monthly_net;
      case 'receipts.monthly_returns':
        return l.receipts_monthly_returns;
      case 'receipts.monthly_avg':
        return l.receipts_monthly_avg;
      case 'receipts.invoices_count':
        return l.receipts_invoices_count(args['count'] ?? '');
      case 'receipts.gross':
        return l.receipts_gross(args['value'] ?? '');
      case 'receipts.net_per_invoice':
        return l.receipts_net_per_invoice;
      case 'receipts.daily_list':
        return l.receipts_daily_list;
      case 'receipts.daily_list_subtitle':
        return l.receipts_daily_list_subtitle;
      case 'receipts.no_daily':
        return l.receipts_no_daily;
      case 'receipts.no_daily_message':
        return l.receipts_no_daily_message;
      case 'receipts.net':
        return l.receipts_net(args['value'] ?? '');
      case 'receipts.gross_returned':
        return l.receipts_gross_returned(
          args['gross'] ?? '',
          args['returned'] ?? '',
        );
      case 'receipts.monthly_summary':
        return l.receipts_monthly_summary;
      case 'receipts.monthly_summary_subtitle':
        return l.receipts_monthly_summary_subtitle;
      case 'receipts.days_count':
        return l.receipts_days_count(args['count'] ?? '');
      case 'receipts.no_monthly':
        return l.receipts_no_monthly;
      case 'receipts.no_monthly_message':
        return l.receipts_no_monthly_message;
      case 'product.low_stock_badge':
        return l.product_low_stock_badge;
      case 'product.in_stock':
        return l.product_in_stock(args['value'] ?? '');
      case 'product.per_kg':
        return l.product_per_kg(args['value'] ?? '');
      case 'unit.kg':
        return l.unit_kg;
      case 'errors.init_db':
        return l.errors_init_db;
      case 'errors.invalid_credentials':
        return l.errors_invalid_credentials;
      case 'errors.unique_barcode':
        return l.errors_unique_barcode;
      case 'errors.unique_username':
        return l.errors_unique_username;
      case 'errors.db_generic':
        return l.errors_db_generic(args['error'] ?? '');
      case 'errors.delete_referenced_product':
        return l.errors_delete_referenced_product;
      case 'errors.delete_category_linked':
        return l.errors_delete_category_linked;
      case 'errors.delete_supplier_linked':
        return l.errors_delete_supplier_linked;
      case 'errors.delete_last_admin':
        return l.errors_delete_last_admin;
      case 'errors.only_paid_return':
        return l.errors_only_paid_return;
      case 'errors.return_items_required':
        return l.errors_return_items_required;
      case 'errors.return_qty_positive':
        return l.errors_return_qty_positive;
      case 'errors.return_qty_exceeds':
        return l.errors_return_qty_exceeds(args['name'] ?? '');
      case 'alerts.low_stock_message':
        return l.alerts_low_stock_message(args['name'] ?? '');
      case 'receipt.print_offline':
        return l.receipt_print_offline;
      case 'receipt.print_sent':
        return l.receipt_print_sent(args['name'] ?? '');
      case 'receipt.invoice':
        return l.receipt_invoice(args['value'] ?? '');
      case 'receipt.date':
        return l.receipt_date(args['value'] ?? '');
      case 'receipt.payment':
        return l.receipt_payment(args['value'] ?? '');
      case 'receipt.total':
        return l.receipt_total;
      case 'receipt.notes':
        return l.receipt_notes(args['value'] ?? '');
      default:
        if (isArabic && _fallbackAr.containsKey(key)) {
          return _interpolate(_fallbackAr[key]!, args);
        }
        return _interpolate(_fallbackEn[key] ?? key, args);
    }
  }

  // Arabic text for keys added after the generated localizations were created.
  static const Map<String, String> _fallbackAr = {
    'pos.print_and_close': 'طباعة وإغلاق',
    'settings.store_logo': 'شعار المتجر',
    'settings.choose_logo': 'اختيار شعار',
    'settings.remove_logo': 'إزالة الشعار',
    'settings.logo_hint': 'يظهر أعلى الإيصال',
    'receipt.no_printer': 'لا توجد طابعة متصلة',
    'common.print': 'طباعة',
    'products.print_label': 'طباعة ملصق الباركود',
    'products.print_label_title': 'طباعة ملصقات الباركود',
    'products.copies': 'عدد الملصقات',
  };

  String _interpolate(String base, Map<String, String> args) {
    if (args.isEmpty) return base;
    var value = base;
    for (final entry in args.entries) {
      value = value.replaceAll('{${entry.key}}', entry.value);
    }
    return value;
  }

  String get appTitle => tr('app.title');

  String roleLabel(UserRole role) {
    switch (role) {
      case UserRole.admin:
        return tr('role.admin');
      case UserRole.manager:
        return tr('role.manager');
      case UserRole.cashier:
        return tr('role.cashier');
    }
  }

  String saleStatusLabel(SaleStatus status) {
    switch (status) {
      case SaleStatus.paid:
        return tr('sale_status.paid');
      case SaleStatus.voided:
        return tr('sale_status.voided');
    }
  }

  String purchaseStatusLabel(PurchaseStatus status) {
    switch (status) {
      case PurchaseStatus.posted:
        return tr('purchase_status.posted');
      case PurchaseStatus.canceled:
        return tr('purchase_status.canceled');
    }
  }

  String alertTypeLabel(AlertType type) {
    switch (type) {
      case AlertType.lowStock:
        return tr('alert_type.low_stock');
      case AlertType.expirySoon:
        return tr('alert_type.expiry_soon');
      case AlertType.expired:
        return tr('alert_type.expired');
    }
  }

  String paymentMethodLabel(String raw) {
    switch (raw) {
      case 'Cash':
        return tr('payment.cash');
      case 'Card':
        return tr('payment.card');
      case 'Mixed':
        return tr('payment.mixed');
      default:
        return raw;
    }
  }

  static const Map<String, String> _fallbackEn = {
    'app.title': 'Market POS System',
    'common.retry': 'Retry',
    'common.cancel': 'Cancel',
    'common.save': 'Save',
    'common.create': 'Create',
    'common.edit': 'Edit',
    'common.delete': 'Delete',
    'common.close': 'Close',
    'pos.print_and_close': 'Print & Close',
    'settings.store_logo': 'Store logo',
    'settings.choose_logo': 'Choose logo',
    'settings.remove_logo': 'Remove logo',
    'settings.logo_hint': 'Shown at the top of receipts',
    'receipt.no_printer': 'No printer connected',
    'common.print': 'Print',
    'products.print_label': 'Print barcode label',
    'products.print_label_title': 'Print barcode labels',
    'products.copies': 'Number of labels',
    'common.view': 'View',
    'common.actions': 'Actions',
    'common.status': 'Status',
    'common.search': 'Search',
    'common.notes': 'Notes',
    'common.required': 'Required',
    'common.active': 'Active',
    'common.inactive': 'Inactive',
    'common.all': 'All',
    'common.none': 'None',
    'common.optional': 'Optional',
    'common.confirm': 'Confirm',
    'common.type_confirm': 'Type CONFIRM',
    'common.please_type_confirm': 'Please type CONFIRM',
    'common.discard_unsaved_title': 'Discard unsaved changes?',
    'common.discard_unsaved_message': 'You have unsaved edits in this form.',
    'common.keep_editing': 'Keep Editing',
    'common.discard': 'Discard',
    'common.show_inactive': 'Show inactive',
    'common.show_resolved': 'Show resolved',
    'common.save_and_new': 'Save & New',
    'common.date': 'Date',
    'common.name': 'Name',
    'common.address': 'Address',
    'common.phone': 'Phone',
    'common.role': 'Role',
    'common.full_name': 'Full Name',
    'common.username': 'Username',
    'common.password': 'Password',
    'common.filter_category': 'Category',
    'common.image': 'Image',
    'common.qty': 'Qty',
    'common.total': 'Total',
    'common.type': 'Type',
    'common.message': 'Message',
    'common.created': 'Created',
    'common.resolved': 'Resolved',
    'common.product': 'Product',
    'common.invoice': 'Invoice',
    'common.supplier': 'Supplier',
    'common.payment': 'Payment',
    'common.created_at': 'Created',
    'common.reason': 'Reason',
    'common.language': 'Language',
    'common.english': 'English',
    'common.arabic': 'Arabic',
    'common.low_stock': 'Low stock',
    'common.expiry_soon': 'Expiry soon',
    'role.admin': 'Admin',
    'role.manager': 'Manager',
    'role.cashier': 'Cashier',
    'sale_status.paid': 'PAID',
    'sale_status.voided': 'VOIDED',
    'purchase_status.posted': 'POSTED',
    'purchase_status.canceled': 'CANCELED',
    'alert_type.low_stock': 'LOW_STOCK',
    'alert_type.expiry_soon': 'EXPIRY_SOON',
    'alert_type.expired': 'EXPIRED',
    'payment.cash': 'Cash',
    'payment.card': 'Card',
    'payment.mixed': 'Mixed',
    'shell.initializing_db': 'Initializing local database...',
    'shell.brand': 'Market POS',
    'shell.logout': 'Logout',
    'shell.local_offline_mode': 'Local Offline Mode',
    'shell.global_search': 'Global search',
    'shell.home_prefix': 'Home / {title}',
    'nav.group.operations': 'Operations',
    'nav.group.inventory': 'Inventory',
    'nav.group.administration': 'Administration',
    'nav.pos': 'POS',
    'nav.sales_history': 'Sales History',
    'nav.products': 'Products',
    'nav.vegetables': 'Vegetables',
    'nav.categories': 'Categories',
    'nav.suppliers': 'Suppliers',
    'nav.purchases': 'Purchases',
    'nav.receipts': 'Receipts',
    'nav.alerts': 'Alerts',
    'nav.users': 'Users',
    'nav.settings': 'Settings',
    'nav.receipt_setup': 'Receipt Setup',
    'topbar.warehouse': 'Warehouse',
    'section.pos.label': 'POS / Cashier',
    'section.pos.subtitle':
        'Sell products, checkout invoices, and print receipts.',
    'section.warehouse.label': 'Warehouse / Inventory',
    'section.warehouse.subtitle':
        'Track stock, purchases, suppliers, and alerts.',
    'launch.open_module': 'Open Module',
    'warehouse.low_stock_count': '{count} low stock',
    'warehouse.purchase_orders': 'Purchase Orders',
    'warehouse.pending_count': '{count} pending',
    'warehouse.stock_value': 'Stock Value',
    'login.welcome_back': 'Welcome back',
    'login.sign_in_hint': 'Sign in to your role account to continue.',
    'login.sign_in': 'Sign In',
    'login.username_required': 'Username is required',
    'login.password_required': 'Password is required',
    'login.demo_accounts': 'Demo accounts',
    'login.demo_accounts_values':
        'Admin: admin / admin123\\nManager: manager / manager123\\nCashier: cashier / cashier123',
    'login.hero_title': 'Supercharge\\nYour Sales',
    'login.hero_subtitle':
        'A modern, lightning-fast point of sale system designed to help you manage your inventory, process sales securely, and run your business seamlessly.',
    'settings.title': 'Settings',
    'settings.last_update': 'Last update: {value}',
    'settings.market_name': 'Market Name *',
    'settings.receipt_footer': 'Receipt Footer',
    'settings.language': 'Language',
    'settings.receipt_setup_title': 'Receipt Setup',
    'settings.receipt_setup_subtitle':
        'Edit receipt header/footer and preview live.',
    'settings.receipt_saved': 'Receipt information saved',
    'settings.save_receipt_setup': 'Save Receipt Setup',
    'settings.receipt_preview': 'Receipt Preview',
    'settings.market_name_placeholder': 'Market Name',
    'settings.invoice_preview': 'Invoice: PREVIEW',
    'settings.sample_product': 'Sample Product',
    'settings.sample_item_line': '1 x IQD 500',
    'settings.sample_total_amount': 'IQD 500',
    'settings.receipt_footer_placeholder': 'Receipt footer',
    'users.title': 'Users',
    'users.subtitle': 'Manage user accounts, roles and activation status.',
    'users.search_hint': 'Search users',
    'users.create_user': 'Create User',
    'users.edit_user': 'Edit User',
    'users.no_users': 'No users',
    'users.no_users_message':
        'Create users for admins, managers, and cashiers.',
    'users.delete_user': 'Delete User',
    'users.delete_user_message': 'Delete "{username}" permanently?',
    'users.deleted': 'User deleted',
    'users.password_keep': 'Password (leave empty to keep)',
    'users.password_required': 'Password *',
    'categories.title': 'Categories',
    'categories.subtitle': 'Create and maintain product categories.',
    'categories.search_hint': 'Search category',
    'categories.no_categories': 'No categories',
    'categories.no_categories_message': 'Add your first category.',
    'categories.description': 'Description',
    'categories.create': 'Create Category',
    'categories.edit': 'Edit Category',
    'categories.delete_title': 'Delete Category',
    'categories.delete_message': 'Delete "{name}" permanently?',
    'categories.deleted': 'Category deleted',
    'suppliers.title': 'Suppliers',
    'suppliers.subtitle': 'Manage supplier contact details and status.',
    'suppliers.search_hint': 'Search supplier',
    'suppliers.no_suppliers': 'No suppliers',
    'suppliers.no_suppliers_message':
        'Add at least one supplier for purchases.',
    'suppliers.create': 'Create Supplier',
    'suppliers.edit': 'Edit Supplier',
    'suppliers.delete_title': 'Delete Supplier',
    'suppliers.delete_message': 'Delete "{name}" permanently?',
    'suppliers.deleted': 'Supplier deleted',
    'products.today_sales': 'Today Sales',
    'products.warehouse_linked': 'Warehouse linked',
    'products.invoices_today': 'Invoices Today',
    'products.from_pos': 'From POS',
    'products.average_basket': 'Average Basket',
    'products.sales_invoices': 'Sales / Invoices',
    'products.vegetables': 'Vegetables',
    'products.vegetables_required_subtitle':
        'Vegetables category is required before adding items.',
    'products.create_vegetables_first': 'Create Vegetables category first',
    'products.create_vegetables_message':
        'Create it here directly, then start adding vegetables items.',
    'products.create_vegetables': 'Create Vegetables Category',
    'products.vegetables_created': 'Vegetables category created',
    'products.vegetables_inventory': 'Vegetables Inventory',
    'products.vegetables_inventory_subtitle':
        'Manage vegetables items and stock.',
    'products.title': 'Products',
    'products.subtitle': 'Manage product catalog, pricing, stock and expiry.',
    'products.search_hint': 'Search name or barcode',
    'products.status_filter': 'Status',
    'products.no_products': 'No products',
    'products.no_products_message': 'Try changing filters or create a product.',
    'products.no_vegetables': 'No vegetables',
    'products.no_vegetables_message': 'Create your first vegetable item.',
    'products.barcode': 'Barcode',
    'products.buy': 'Buy',
    'products.sell': 'Sell',
    'products.min': 'Min',
    'products.delete_title': 'Delete Product',
    'products.delete_message':
        'This will remove "{name}" from product list. Continue?',
    'products.deleted': 'Product deleted',
    'products.saved': 'Product saved',
    'products.create': 'Create Product',
    'products.edit': 'Edit Product',
    'products.purchase_price': 'Purchase Price *',
    'products.sale_price': 'Sale Price *',
    'products.sale_price_kg': 'Sale Price (per kg) *',
    'products.product_image': 'Product Image (optional)',
    'products.browse': 'Browse',
    'products.min_qty': 'Min Qty *',
    'products.min_qty_kg': 'Min Qty (kg) *',
    'products.current_qty': 'Current Qty',
    'products.current_qty_manual': 'Current Qty (manual) *',
    'products.current_qty_kg': 'Current Qty (kg)',
    'products.current_qty_kg_manual': 'Current Qty (kg, manual) *',
    'products.expiry_date': 'Expiry Date',
    'products.manual_adjust': 'Manual stock adjustment',
    'products.manual_adjust_subtitle':
        'Enable only for controlled inventory correction.',
    'products.invalid_number': 'Invalid number',
    'products.must_be_positive': 'Must be zero or positive',
    'products.create_vegetables_first_short':
        'Create category "Vegetables" first.',
    'purchases.title': 'Purchases',
    'purchases.subtitle': 'Create purchase invoices and manage posting status.',
    'purchases.search_hint': 'Search invoice',
    'purchases.no_purchases': 'No purchases',
    'purchases.no_purchases_message':
        'Create a purchase invoice to increase stock.',
    'purchases.create': 'Create Purchase',
    'purchases.invoice_no': 'Invoice No *',
    'purchases.items': 'Items',
    'purchases.add_item': 'Add Item',
    'purchases.add_line_item': 'Add at least one line item.',
    'purchases.unit_cost': 'Unit Cost',
    'purchases.stock_impact':
        'Stock impact: POSTED adds stock, CANCELED does not add stock.',
    'purchases.view': 'View',
    'purchases.cancel_purchase': 'Cancel Purchase',
    'purchases.cancel_purchase_message':
        'Type CONFIRM to cancel and reverse stock impact.',
    'purchases.cancel_failed':
        'Cannot cancel: some product quantities are already consumed.',
    'sales.title': 'Sales History',
    'sales.subtitle': 'Review invoices and void when needed.',
    'sales.search_hint': 'Search invoice or cashier',
    'sales.no_sales': 'No sales found',
    'sales.no_sales_message': 'Complete at least one sale from POS.',
    'sales.cashier': 'Cashier',
    'sales.amounts': 'Amounts',
    'sales.actions': 'Actions',
    'sales.amount_summary': 'G {gross}  |  R {returned}  |  N {net}',
    'sales.void_sale': 'Void Sale',
    'sales.void_sale_message': 'Type CONFIRM to void this invoice.',
    'sales.void_reason': 'Void reason',
    'sales.required_audit': 'Required for audit',
    'sales.return_items': 'Return Items - {invoice}',
    'sales.sold_qty': 'Sold {value}',
    'sales.remain_qty': 'Remain {value}',
    'sales.return': 'Return',
    'sales.invalid': 'Invalid',
    'sales.max': 'Max {value}',
    'sales.reason_required': 'Reason *',
    'sales.return_success': 'Return processed successfully',
    'sales.process_return': 'Process Return',
    'alerts.title': 'Inventory Alerts',
    'alerts.subtitle': 'Track low stock and expiry warnings.',
    'alerts.search_hint': 'Search alerts',
    'alerts.no_alerts': 'No alerts',
    'alerts.no_alerts_message': 'Everything is currently under control.',
    'alerts.unknown_product': 'Unknown product',
    'pos.cart_items_count': 'Cart Items Count',
    'pos.current_cart_qty': 'Current cart quantity',
    'pos.cart_total': 'Cart Total (IQD)',
    'pos.live_cart_amount': 'Live cart amount',
    'pos.selected_payment': 'Selected Payment Method',
    'pos.checkout_mode': 'Checkout mode',
    'pos.title': 'POS',
    'pos.subtitle_default':
        'Scan and checkout quickly with colorful product tiles.',
    'pos.subtitle_vegetables':
        'Vegetables mode: showing only vegetables items.',
    'pos.search_hint': 'Scan barcode or search name',
    'pos.create_vegetables_first':
        'Create category "Vegetables" first to use Vegetables mode.',
    'pos.all_items': 'All Items',
    'pos.vegetables': 'Vegetables',
    'pos.current_cart': 'Current Cart',
    'pos.current_cart_subtitle': 'Manage quantity and checkout.',
    'pos.quick_add_qty': 'Quick add quantity',
    'pos.quick_add_hint': 'Type kg quantity (example: 1 or 1.5)',
    'pos.add': 'Add',
    'pos.adds_kg_last': 'Adds kg to last added item',
    'pos.adds_last': 'Adds to last added item',
    'pos.no_items': 'No items yet',
    'pos.no_items_message': 'Add products from left panel to begin checkout.',
    'pos.remove_item': 'Remove item',
    'pos.notes_hint': 'Optional',
    'pos.preview_invoice': 'Preview Invoice',
    'pos.confirm_sale': 'Confirm Sale',
    'pos.cannot_add_stock':
        'Cannot add more than stock for {name} (available to add: {value}).',
    'pos.valid_qty': 'Enter a valid quantity (for example: 1 or 1.5).',
    'pos.no_last_item': 'No last item yet. Scan or add one product first.',
    'pos.last_item_not_found': 'Last item not found. Add a product again.',
    'pos.invoice_label': 'Invoice: {value}',
    'pos.date_label': 'Date: {value}',
    'receipts.daily': 'Daily receipts',
    'receipts.monthly': 'Monthly receipts',
    'receipts.daily_net': 'Daily Net',
    'receipts.daily_returns': 'Daily Returns',
    'receipts.daily_avg': 'Daily Avg Basket',
    'receipts.monthly_net': 'Monthly Net',
    'receipts.monthly_returns': 'Monthly Returns',
    'receipts.monthly_avg': 'Monthly Avg Basket',
    'receipts.invoices_count': '{count} invoices',
    'receipts.gross': 'Gross {value}',
    'receipts.net_per_invoice': 'Net / invoices',
    'receipts.daily_list': 'Daily Invoice List',
    'receipts.daily_list_subtitle':
        'Readable list with cashier and return effect.',
    'receipts.no_daily': 'No daily receipts',
    'receipts.no_daily_message': 'No invoices for selected day.',
    'receipts.net': 'Net {value}',
    'receipts.gross_returned': 'Gross {gross}  â¢  Returned {returned}',
    'receipts.monthly_summary': 'Monthly Summary by Day',
    'receipts.monthly_summary_subtitle':
        'Each day with invoice count, gross, returned, and net.',
    'receipts.days_count': '{count} days',
    'receipts.no_monthly': 'No monthly receipts',
    'receipts.no_monthly_message': 'No invoices for selected month.',
    'product.low_stock_badge': 'LOW STOCK',
    'product.in_stock': 'In Stock: {value}',
    'product.per_kg': '{value} /kg',
    'unit.kg': 'kg',
    'errors.init_db': 'Failed to initialize local database.',
    'errors.invalid_credentials': 'Invalid credentials or inactive account.',
    'errors.unique_barcode': 'Barcode already exists.',
    'errors.unique_username': 'Username already exists.',
    'errors.db_generic': 'Database error: {error}',
    'errors.delete_referenced_product':
        'Cannot delete: Product is referenced in database records.',
    'errors.delete_category_linked':
        'Cannot delete category: products are linked to it.',
    'errors.delete_supplier_linked':
        'Cannot delete supplier: purchase records are linked to it.',
    'errors.delete_last_admin': 'Cannot delete the last admin user.',
    'errors.only_paid_return': 'Only paid invoices can process returns.',
    'errors.return_items_required': 'Add at least one item quantity to return.',
    'errors.return_qty_positive': 'Return quantity must be greater than zero.',
    'errors.return_qty_exceeds':
        'Return quantity exceeds sold quantity for {name}.',
    'alerts.low_stock_message': '{name} is below minimum quantity.',
    'receipt.print_offline': 'Printer offline or not connected.',
    'receipt.print_sent': 'Receipt sent to printer: {name}',
    'receipt.invoice': 'Invoice: {value}',
    'receipt.date': 'Date: {value}',
    'receipt.payment': 'Payment: {value}',
    'receipt.total': 'TOTAL',
    'receipt.notes': 'Notes: {value}',
  };
}

class SDelegate extends LocalizationsDelegate<S> {
  const SDelegate();

  List<Locale> get supportedLocales => AppLocalizations.supportedLocales;

  @override
  bool isSupported(Locale locale) =>
      supportedLocales.any((item) => item.languageCode == locale.languageCode);

  @override
  Future<S> load(Locale locale) async {
    final localizations = await AppLocalizations.delegate.load(locale);
    final loaded = S._(locale.languageCode, localizations);
    S._current = loaded;
    return loaded;
  }

  @override
  bool shouldReload(SDelegate old) => false;
}

