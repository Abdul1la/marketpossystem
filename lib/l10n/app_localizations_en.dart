// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get app_title => 'Market POS System';

  @override
  String get common_retry => 'Retry';

  @override
  String get common_cancel => 'Cancel';

  @override
  String get common_save => 'Save';

  @override
  String get common_create => 'Create';

  @override
  String get common_edit => 'Edit';

  @override
  String get common_delete => 'Delete';

  @override
  String get common_close => 'Close';

  @override
  String get common_view => 'View';

  @override
  String get common_actions => 'Actions';

  @override
  String get common_status => 'Status';

  @override
  String get common_search => 'Search';

  @override
  String get common_notes => 'Notes';

  @override
  String get common_required => 'Required';

  @override
  String get common_active => 'Active';

  @override
  String get common_inactive => 'Inactive';

  @override
  String get common_all => 'All';

  @override
  String get common_none => 'None';

  @override
  String get common_optional => 'Optional';

  @override
  String get common_confirm => 'Confirm';

  @override
  String get common_type_confirm => 'Type CONFIRM';

  @override
  String get common_please_type_confirm => 'Please type CONFIRM';

  @override
  String get common_discard_unsaved_title => 'Discard unsaved changes?';

  @override
  String get common_discard_unsaved_message =>
      'You have unsaved edits in this form.';

  @override
  String get common_keep_editing => 'Keep Editing';

  @override
  String get common_discard => 'Discard';

  @override
  String get common_show_inactive => 'Show inactive';

  @override
  String get common_show_resolved => 'Show resolved';

  @override
  String get common_save_and_new => 'Save & New';

  @override
  String get common_date => 'Date';

  @override
  String get common_name => 'Name';

  @override
  String get common_address => 'Address';

  @override
  String get common_phone => 'Phone';

  @override
  String get common_role => 'Role';

  @override
  String get common_full_name => 'Full Name';

  @override
  String get common_username => 'Username';

  @override
  String get common_password => 'Password';

  @override
  String get common_filter_category => 'Category';

  @override
  String get common_image => 'Image';

  @override
  String get common_qty => 'Qty';

  @override
  String get common_total => 'Total';

  @override
  String get common_type => 'Type';

  @override
  String get common_message => 'Message';

  @override
  String get common_created => 'Created';

  @override
  String get common_resolved => 'Resolved';

  @override
  String get common_product => 'Product';

  @override
  String get common_invoice => 'Invoice';

  @override
  String get common_supplier => 'Supplier';

  @override
  String get common_payment => 'Payment';

  @override
  String get common_created_at => 'Created';

  @override
  String get common_reason => 'Reason';

  @override
  String get common_language => 'Language';

  @override
  String get common_english => 'English';

  @override
  String get common_arabic => 'Arabic';

  @override
  String get common_low_stock => 'Low stock';

  @override
  String get common_expiry_soon => 'Expiry soon';

  @override
  String get role_admin => 'Admin';

  @override
  String get role_manager => 'Manager';

  @override
  String get role_cashier => 'Cashier';

  @override
  String get sale_status_paid => 'PAID';

  @override
  String get sale_status_voided => 'VOIDED';

  @override
  String get purchase_status_posted => 'POSTED';

  @override
  String get purchase_status_canceled => 'CANCELED';

  @override
  String get alert_type_low_stock => 'LOW_STOCK';

  @override
  String get alert_type_expiry_soon => 'EXPIRY_SOON';

  @override
  String get alert_type_expired => 'EXPIRED';

  @override
  String get payment_cash => 'Cash';

  @override
  String get payment_card => 'Card';

  @override
  String get payment_mixed => 'Mixed';

  @override
  String get shell_initializing_db => 'Initializing local database...';

  @override
  String get shell_brand => 'Market POS';

  @override
  String get shell_logout => 'Logout';

  @override
  String get shell_local_offline_mode => 'Local Offline Mode';

  @override
  String get shell_global_search => 'Global search';

  @override
  String shell_home_prefix(String title) {
    return 'Home / $title';
  }

  @override
  String get nav_group_operations => 'Operations';

  @override
  String get nav_group_inventory => 'Inventory';

  @override
  String get nav_group_administration => 'Administration';

  @override
  String get nav_pos => 'POS';

  @override
  String get nav_sales_history => 'Sales History';

  @override
  String get nav_products => 'Products';

  @override
  String get nav_vegetables => 'Vegetables';

  @override
  String get nav_categories => 'Categories';

  @override
  String get nav_suppliers => 'Suppliers';

  @override
  String get nav_purchases => 'Purchases';

  @override
  String get nav_receipts => 'Receipts';

  @override
  String get nav_alerts => 'Alerts';

  @override
  String get nav_users => 'Users';

  @override
  String get nav_settings => 'Settings';

  @override
  String get nav_receipt_setup => 'Receipt Setup';

  @override
  String get topbar_warehouse => 'Warehouse';

  @override
  String get section_pos_label => 'POS / Cashier';

  @override
  String get section_pos_subtitle =>
      'Sell products, checkout invoices, and print receipts.';

  @override
  String get section_warehouse_label => 'Warehouse / Inventory';

  @override
  String get section_warehouse_subtitle =>
      'Track stock, purchases, suppliers, and alerts.';

  @override
  String get launch_open_module => 'Open Module';

  @override
  String warehouse_low_stock_count(String count) {
    return '$count low stock';
  }

  @override
  String get warehouse_purchase_orders => 'Purchase Orders';

  @override
  String warehouse_pending_count(String count) {
    return '$count pending';
  }

  @override
  String get warehouse_stock_value => 'Stock Value';

  @override
  String get login_welcome_back => 'Welcome back';

  @override
  String get login_sign_in_hint => 'Sign in to your role account to continue.';

  @override
  String get login_sign_in => 'Sign In';

  @override
  String get login_username_required => 'Username is required';

  @override
  String get login_password_required => 'Password is required';

  @override
  String get login_demo_accounts => 'Demo accounts';

  @override
  String get login_demo_accounts_values =>
      'Admin: admin / admin123\\nManager: manager / manager123\\nCashier: cashier / cashier123';

  @override
  String get login_hero_title => 'Supercharge\\nYour Sales';

  @override
  String get login_hero_subtitle =>
      'A modern, lightning-fast point of sale system designed to help you manage your inventory, process sales securely, and run your business seamlessly.';

  @override
  String get settings_title => 'Settings';

  @override
  String settings_last_update(String value) {
    return 'Last update: $value';
  }

  @override
  String get settings_market_name => 'Market Name *';

  @override
  String get settings_receipt_footer => 'Receipt Footer';

  @override
  String get settings_language => 'Language';

  @override
  String get settings_receipt_setup_title => 'Receipt Setup';

  @override
  String get settings_receipt_setup_subtitle =>
      'Edit receipt header/footer and preview live.';

  @override
  String get settings_receipt_saved => 'Receipt information saved';

  @override
  String get settings_save_receipt_setup => 'Save Receipt Setup';

  @override
  String get settings_receipt_preview => 'Receipt Preview';

  @override
  String get settings_market_name_placeholder => 'Market Name';

  @override
  String get settings_invoice_preview => 'Invoice: PREVIEW';

  @override
  String get settings_sample_product => 'Sample Product';

  @override
  String get settings_sample_item_line => '1 x IQD 500';

  @override
  String get settings_sample_total_amount => 'IQD 500';

  @override
  String get settings_receipt_footer_placeholder => 'Receipt footer';

  @override
  String get users_title => 'Users';

  @override
  String get users_subtitle =>
      'Manage user accounts, roles and activation status.';

  @override
  String get users_search_hint => 'Search users';

  @override
  String get users_create_user => 'Create User';

  @override
  String get users_edit_user => 'Edit User';

  @override
  String get users_no_users => 'No users';

  @override
  String get users_no_users_message =>
      'Create users for admins, managers, and cashiers.';

  @override
  String get users_delete_user => 'Delete User';

  @override
  String users_delete_user_message(String username) {
    return 'Delete \"$username\" permanently?';
  }

  @override
  String get users_deleted => 'User deleted';

  @override
  String get users_password_keep => 'Password (leave empty to keep)';

  @override
  String get users_password_required => 'Password *';

  @override
  String get categories_title => 'Categories';

  @override
  String get categories_subtitle => 'Create and maintain product categories.';

  @override
  String get categories_search_hint => 'Search category';

  @override
  String get categories_no_categories => 'No categories';

  @override
  String get categories_no_categories_message => 'Add your first category.';

  @override
  String get categories_description => 'Description';

  @override
  String get categories_create => 'Create Category';

  @override
  String get categories_edit => 'Edit Category';

  @override
  String get categories_delete_title => 'Delete Category';

  @override
  String categories_delete_message(String name) {
    return 'Delete \"$name\" permanently?';
  }

  @override
  String get categories_deleted => 'Category deleted';

  @override
  String get suppliers_title => 'Suppliers';

  @override
  String get suppliers_subtitle =>
      'Manage supplier contact details and status.';

  @override
  String get suppliers_search_hint => 'Search supplier';

  @override
  String get suppliers_no_suppliers => 'No suppliers';

  @override
  String get suppliers_no_suppliers_message =>
      'Add at least one supplier for purchases.';

  @override
  String get suppliers_create => 'Create Supplier';

  @override
  String get suppliers_edit => 'Edit Supplier';

  @override
  String get suppliers_delete_title => 'Delete Supplier';

  @override
  String suppliers_delete_message(String name) {
    return 'Delete \"$name\" permanently?';
  }

  @override
  String get suppliers_deleted => 'Supplier deleted';

  @override
  String get products_today_sales => 'Today Sales';

  @override
  String get products_warehouse_linked => 'Warehouse linked';

  @override
  String get products_invoices_today => 'Invoices Today';

  @override
  String get products_from_pos => 'From POS';

  @override
  String get products_average_basket => 'Average Basket';

  @override
  String get products_sales_invoices => 'Sales / Invoices';

  @override
  String get products_vegetables => 'Vegetables';

  @override
  String get products_vegetables_required_subtitle =>
      'Vegetables category is required before adding items.';

  @override
  String get products_create_vegetables_first =>
      'Create Vegetables category first';

  @override
  String get products_create_vegetables_message =>
      'Create it here directly, then start adding vegetables items.';

  @override
  String get products_create_vegetables => 'Create Vegetables Category';

  @override
  String get products_vegetables_created => 'Vegetables category created';

  @override
  String get products_vegetables_inventory => 'Vegetables Inventory';

  @override
  String get products_vegetables_inventory_subtitle =>
      'Manage vegetables items and stock.';

  @override
  String get products_title => 'Products';

  @override
  String get products_subtitle =>
      'Manage product catalog, pricing, stock and expiry.';

  @override
  String get products_search_hint => 'Search name or barcode';

  @override
  String get products_status_filter => 'Status';

  @override
  String get products_no_products => 'No products';

  @override
  String get products_no_products_message =>
      'Try changing filters or create a product.';

  @override
  String get products_no_vegetables => 'No vegetables';

  @override
  String get products_no_vegetables_message =>
      'Create your first vegetable item.';

  @override
  String get products_barcode => 'Barcode';

  @override
  String get products_buy => 'Buy';

  @override
  String get products_sell => 'Sell';

  @override
  String get products_min => 'Min';

  @override
  String get products_delete_title => 'Delete Product';

  @override
  String products_delete_message(String name) {
    return 'This will remove \"$name\" from product list. Continue?';
  }

  @override
  String get products_deleted => 'Product deleted';

  @override
  String get products_saved => 'Product saved';

  @override
  String get products_create => 'Create Product';

  @override
  String get products_edit => 'Edit Product';

  @override
  String get products_purchase_price => 'Purchase Price *';

  @override
  String get products_sale_price => 'Sale Price *';

  @override
  String get products_sale_price_kg => 'Sale Price (per kg) *';

  @override
  String get products_product_image => 'Product Image (optional)';

  @override
  String get products_browse => 'Browse';

  @override
  String get products_min_qty => 'Min Qty *';

  @override
  String get products_min_qty_kg => 'Min Qty (kg) *';

  @override
  String get products_current_qty => 'Current Qty';

  @override
  String get products_current_qty_manual => 'Current Qty (manual) *';

  @override
  String get products_current_qty_kg => 'Current Qty (kg)';

  @override
  String get products_current_qty_kg_manual => 'Current Qty (kg, manual) *';

  @override
  String get products_expiry_date => 'Expiry Date';

  @override
  String get products_manual_adjust => 'Manual stock adjustment';

  @override
  String get products_manual_adjust_subtitle =>
      'Enable only for controlled inventory correction.';

  @override
  String get products_invalid_number => 'Invalid number';

  @override
  String get products_must_be_positive => 'Must be zero or positive';

  @override
  String get products_create_vegetables_first_short =>
      'Create category \"Vegetables\" first.';

  @override
  String get purchases_title => 'Purchases';

  @override
  String get purchases_subtitle =>
      'Create purchase invoices and manage posting status.';

  @override
  String get purchases_search_hint => 'Search invoice';

  @override
  String get purchases_no_purchases => 'No purchases';

  @override
  String get purchases_no_purchases_message =>
      'Create a purchase invoice to increase stock.';

  @override
  String get purchases_create => 'Create Purchase';

  @override
  String get purchases_invoice_no => 'Invoice No *';

  @override
  String get purchases_items => 'Items';

  @override
  String get purchases_add_item => 'Add Item';

  @override
  String get purchases_add_line_item => 'Add at least one line item.';

  @override
  String get purchases_unit_cost => 'Unit Cost';

  @override
  String get purchases_stock_impact =>
      'Stock impact: POSTED adds stock, CANCELED does not add stock.';

  @override
  String get purchases_view => 'View';

  @override
  String get purchases_cancel_purchase => 'Cancel Purchase';

  @override
  String get purchases_cancel_purchase_message =>
      'Type CONFIRM to cancel and reverse stock impact.';

  @override
  String get purchases_cancel_failed =>
      'Cannot cancel: some product quantities are already consumed.';

  @override
  String get sales_title => 'Sales History';

  @override
  String get sales_subtitle => 'Review invoices and void when needed.';

  @override
  String get sales_search_hint => 'Search invoice or cashier';

  @override
  String get sales_no_sales => 'No sales found';

  @override
  String get sales_no_sales_message => 'Complete at least one sale from POS.';

  @override
  String get sales_cashier => 'Cashier';

  @override
  String get sales_amounts => 'Amounts';

  @override
  String get sales_actions => 'Actions';

  @override
  String sales_amount_summary(String gross, String returned, String net) {
    return 'G $gross  |  R $returned  |  N $net';
  }

  @override
  String get sales_void_sale => 'Void Sale';

  @override
  String get sales_void_sale_message => 'Type CONFIRM to void this invoice.';

  @override
  String get sales_void_reason => 'Void reason';

  @override
  String get sales_required_audit => 'Required for audit';

  @override
  String sales_return_items(String invoice) {
    return 'Return Items - $invoice';
  }

  @override
  String sales_sold_qty(String value) {
    return 'Sold $value';
  }

  @override
  String sales_remain_qty(String value) {
    return 'Remain $value';
  }

  @override
  String get sales_return => 'Return';

  @override
  String get sales_invalid => 'Invalid';

  @override
  String sales_max(String value) {
    return 'Max $value';
  }

  @override
  String get sales_reason_required => 'Reason *';

  @override
  String get sales_return_success => 'Return processed successfully';

  @override
  String get sales_process_return => 'Process Return';

  @override
  String get alerts_title => 'Inventory Alerts';

  @override
  String get alerts_subtitle => 'Track low stock and expiry warnings.';

  @override
  String get alerts_search_hint => 'Search alerts';

  @override
  String get alerts_no_alerts => 'No alerts';

  @override
  String get alerts_no_alerts_message =>
      'Everything is currently under control.';

  @override
  String get alerts_unknown_product => 'Unknown product';

  @override
  String get pos_cart_items_count => 'Cart Items Count';

  @override
  String get pos_current_cart_qty => 'Current cart quantity';

  @override
  String get pos_cart_total => 'Cart Total (IQD)';

  @override
  String get pos_live_cart_amount => 'Live cart amount';

  @override
  String get pos_selected_payment => 'Selected Payment Method';

  @override
  String get pos_checkout_mode => 'Checkout mode';

  @override
  String get pos_title => 'POS';

  @override
  String get pos_subtitle_default =>
      'Scan and checkout quickly with colorful product tiles.';

  @override
  String get pos_subtitle_vegetables =>
      'Vegetables mode: showing only vegetables items.';

  @override
  String get pos_search_hint => 'Scan barcode or search name';

  @override
  String get pos_create_vegetables_first =>
      'Create category \"Vegetables\" first to use Vegetables mode.';

  @override
  String get pos_all_items => 'All Items';

  @override
  String get pos_vegetables => 'Vegetables';

  @override
  String get pos_current_cart => 'Current Cart';

  @override
  String get pos_current_cart_subtitle => 'Manage quantity and checkout.';

  @override
  String get pos_quick_add_qty => 'Quick add quantity';

  @override
  String get pos_quick_add_hint => 'Type kg quantity (example: 1 or 1.5)';

  @override
  String get pos_add => 'Add';

  @override
  String get pos_adds_kg_last => 'Adds kg to last added item';

  @override
  String get pos_adds_last => 'Adds to last added item';

  @override
  String get pos_no_items => 'No items yet';

  @override
  String get pos_no_items_message =>
      'Add products from left panel to begin checkout.';

  @override
  String get pos_remove_item => 'Remove item';

  @override
  String get pos_notes_hint => 'Optional';

  @override
  String get pos_preview_invoice => 'Preview Invoice';

  @override
  String get pos_confirm_sale => 'Confirm Sale';

  @override
  String pos_cannot_add_stock(String name, String value) {
    return 'Cannot add more than stock for $name (available to add: $value).';
  }

  @override
  String get pos_valid_qty => 'Enter a valid quantity (for example: 1 or 1.5).';

  @override
  String get pos_no_last_item =>
      'No last item yet. Scan or add one product first.';

  @override
  String get pos_last_item_not_found =>
      'Last item not found. Add a product again.';

  @override
  String pos_invoice_label(String value) {
    return 'Invoice: $value';
  }

  @override
  String pos_date_label(String value) {
    return 'Date: $value';
  }

  @override
  String get receipts_daily => 'Daily receipts';

  @override
  String get receipts_monthly => 'Monthly receipts';

  @override
  String get receipts_daily_net => 'Daily Net';

  @override
  String get receipts_daily_returns => 'Daily Returns';

  @override
  String get receipts_daily_avg => 'Daily Avg Basket';

  @override
  String get receipts_monthly_net => 'Monthly Net';

  @override
  String get receipts_monthly_returns => 'Monthly Returns';

  @override
  String get receipts_monthly_avg => 'Monthly Avg Basket';

  @override
  String receipts_invoices_count(String count) {
    return '$count invoices';
  }

  @override
  String receipts_gross(String value) {
    return 'Gross $value';
  }

  @override
  String get receipts_net_per_invoice => 'Net / invoices';

  @override
  String get receipts_daily_list => 'Daily Invoice List';

  @override
  String get receipts_daily_list_subtitle =>
      'Readable list with cashier and return effect.';

  @override
  String get receipts_no_daily => 'No daily receipts';

  @override
  String get receipts_no_daily_message => 'No invoices for selected day.';

  @override
  String receipts_net(String value) {
    return 'Net $value';
  }

  @override
  String receipts_gross_returned(String gross, String returned) {
    return 'Gross $gross  â¢  Returned $returned';
  }

  @override
  String get receipts_monthly_summary => 'Monthly Summary by Day';

  @override
  String get receipts_monthly_summary_subtitle =>
      'Each day with invoice count, gross, returned, and net.';

  @override
  String receipts_days_count(String count) {
    return '$count days';
  }

  @override
  String get receipts_no_monthly => 'No monthly receipts';

  @override
  String get receipts_no_monthly_message => 'No invoices for selected month.';

  @override
  String get product_low_stock_badge => 'LOW STOCK';

  @override
  String product_in_stock(String value) {
    return 'In Stock: $value';
  }

  @override
  String product_per_kg(String value) {
    return '$value /kg';
  }

  @override
  String get unit_kg => 'kg';

  @override
  String get errors_init_db => 'Failed to initialize local database.';

  @override
  String get errors_invalid_credentials =>
      'Invalid credentials or inactive account.';

  @override
  String get errors_unique_barcode => 'Barcode already exists.';

  @override
  String get errors_unique_username => 'Username already exists.';

  @override
  String errors_db_generic(String error) {
    return 'Database error: $error';
  }

  @override
  String get errors_delete_referenced_product =>
      'Cannot delete: Product is referenced in database records.';

  @override
  String get errors_delete_category_linked =>
      'Cannot delete category: products are linked to it.';

  @override
  String get errors_delete_supplier_linked =>
      'Cannot delete supplier: purchase records are linked to it.';

  @override
  String get errors_delete_last_admin => 'Cannot delete the last admin user.';

  @override
  String get errors_only_paid_return =>
      'Only paid invoices can process returns.';

  @override
  String get errors_return_items_required =>
      'Add at least one item quantity to return.';

  @override
  String get errors_return_qty_positive =>
      'Return quantity must be greater than zero.';

  @override
  String errors_return_qty_exceeds(String name) {
    return 'Return quantity exceeds sold quantity for $name.';
  }

  @override
  String alerts_low_stock_message(String name) {
    return '$name is below minimum quantity.';
  }

  @override
  String get receipt_print_offline => 'Printer offline or not connected.';

  @override
  String receipt_print_sent(String name) {
    return 'Receipt sent to printer: $name';
  }

  @override
  String receipt_invoice(String value) {
    return 'Invoice: $value';
  }

  @override
  String receipt_date(String value) {
    return 'Date: $value';
  }

  @override
  String receipt_payment(String value) {
    return 'Payment: $value';
  }

  @override
  String get receipt_total => 'TOTAL';

  @override
  String receipt_notes(String value) {
    return 'Notes: $value';
  }
}
