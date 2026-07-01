import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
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
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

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

  /// No description provided for @app_title.
  ///
  /// In en, this message translates to:
  /// **'Market POS System'**
  String get app_title;

  /// No description provided for @common_retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get common_retry;

  /// No description provided for @common_cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get common_cancel;

  /// No description provided for @common_save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get common_save;

  /// No description provided for @common_create.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get common_create;

  /// No description provided for @common_edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get common_edit;

  /// No description provided for @common_delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get common_delete;

  /// No description provided for @common_close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get common_close;

  /// No description provided for @common_view.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get common_view;

  /// No description provided for @common_actions.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get common_actions;

  /// No description provided for @common_status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get common_status;

  /// No description provided for @common_search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get common_search;

  /// No description provided for @common_notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get common_notes;

  /// No description provided for @common_required.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get common_required;

  /// No description provided for @common_active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get common_active;

  /// No description provided for @common_inactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get common_inactive;

  /// No description provided for @common_all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get common_all;

  /// No description provided for @common_none.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get common_none;

  /// No description provided for @common_optional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get common_optional;

  /// No description provided for @common_confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get common_confirm;

  /// No description provided for @common_type_confirm.
  ///
  /// In en, this message translates to:
  /// **'Type CONFIRM'**
  String get common_type_confirm;

  /// No description provided for @common_please_type_confirm.
  ///
  /// In en, this message translates to:
  /// **'Please type CONFIRM'**
  String get common_please_type_confirm;

  /// No description provided for @common_discard_unsaved_title.
  ///
  /// In en, this message translates to:
  /// **'Discard unsaved changes?'**
  String get common_discard_unsaved_title;

  /// No description provided for @common_discard_unsaved_message.
  ///
  /// In en, this message translates to:
  /// **'You have unsaved edits in this form.'**
  String get common_discard_unsaved_message;

  /// No description provided for @common_keep_editing.
  ///
  /// In en, this message translates to:
  /// **'Keep Editing'**
  String get common_keep_editing;

  /// No description provided for @common_discard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get common_discard;

  /// No description provided for @common_show_inactive.
  ///
  /// In en, this message translates to:
  /// **'Show inactive'**
  String get common_show_inactive;

  /// No description provided for @common_show_resolved.
  ///
  /// In en, this message translates to:
  /// **'Show resolved'**
  String get common_show_resolved;

  /// No description provided for @common_save_and_new.
  ///
  /// In en, this message translates to:
  /// **'Save & New'**
  String get common_save_and_new;

  /// No description provided for @common_date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get common_date;

  /// No description provided for @common_name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get common_name;

  /// No description provided for @common_address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get common_address;

  /// No description provided for @common_phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get common_phone;

  /// No description provided for @common_role.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get common_role;

  /// No description provided for @common_full_name.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get common_full_name;

  /// No description provided for @common_username.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get common_username;

  /// No description provided for @common_password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get common_password;

  /// No description provided for @common_filter_category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get common_filter_category;

  /// No description provided for @common_image.
  ///
  /// In en, this message translates to:
  /// **'Image'**
  String get common_image;

  /// No description provided for @common_qty.
  ///
  /// In en, this message translates to:
  /// **'Qty'**
  String get common_qty;

  /// No description provided for @common_total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get common_total;

  /// No description provided for @common_type.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get common_type;

  /// No description provided for @common_message.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get common_message;

  /// No description provided for @common_created.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get common_created;

  /// No description provided for @common_resolved.
  ///
  /// In en, this message translates to:
  /// **'Resolved'**
  String get common_resolved;

  /// No description provided for @common_product.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get common_product;

  /// No description provided for @common_invoice.
  ///
  /// In en, this message translates to:
  /// **'Invoice'**
  String get common_invoice;

  /// No description provided for @common_supplier.
  ///
  /// In en, this message translates to:
  /// **'Supplier'**
  String get common_supplier;

  /// No description provided for @common_payment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get common_payment;

  /// No description provided for @common_created_at.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get common_created_at;

  /// No description provided for @common_reason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get common_reason;

  /// No description provided for @common_language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get common_language;

  /// No description provided for @common_english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get common_english;

  /// No description provided for @common_arabic.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get common_arabic;

  /// No description provided for @common_low_stock.
  ///
  /// In en, this message translates to:
  /// **'Low stock'**
  String get common_low_stock;

  /// No description provided for @common_expiry_soon.
  ///
  /// In en, this message translates to:
  /// **'Expiry soon'**
  String get common_expiry_soon;

  /// No description provided for @role_admin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get role_admin;

  /// No description provided for @role_manager.
  ///
  /// In en, this message translates to:
  /// **'Manager'**
  String get role_manager;

  /// No description provided for @role_cashier.
  ///
  /// In en, this message translates to:
  /// **'Cashier'**
  String get role_cashier;

  /// No description provided for @sale_status_paid.
  ///
  /// In en, this message translates to:
  /// **'PAID'**
  String get sale_status_paid;

  /// No description provided for @sale_status_voided.
  ///
  /// In en, this message translates to:
  /// **'VOIDED'**
  String get sale_status_voided;

  /// No description provided for @purchase_status_posted.
  ///
  /// In en, this message translates to:
  /// **'POSTED'**
  String get purchase_status_posted;

  /// No description provided for @purchase_status_canceled.
  ///
  /// In en, this message translates to:
  /// **'CANCELED'**
  String get purchase_status_canceled;

  /// No description provided for @alert_type_low_stock.
  ///
  /// In en, this message translates to:
  /// **'LOW_STOCK'**
  String get alert_type_low_stock;

  /// No description provided for @alert_type_expiry_soon.
  ///
  /// In en, this message translates to:
  /// **'EXPIRY_SOON'**
  String get alert_type_expiry_soon;

  /// No description provided for @alert_type_expired.
  ///
  /// In en, this message translates to:
  /// **'EXPIRED'**
  String get alert_type_expired;

  /// No description provided for @payment_cash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get payment_cash;

  /// No description provided for @payment_card.
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get payment_card;

  /// No description provided for @payment_mixed.
  ///
  /// In en, this message translates to:
  /// **'Mixed'**
  String get payment_mixed;

  /// No description provided for @shell_initializing_db.
  ///
  /// In en, this message translates to:
  /// **'Initializing local database...'**
  String get shell_initializing_db;

  /// No description provided for @shell_brand.
  ///
  /// In en, this message translates to:
  /// **'Market POS'**
  String get shell_brand;

  /// No description provided for @shell_logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get shell_logout;

  /// No description provided for @shell_local_offline_mode.
  ///
  /// In en, this message translates to:
  /// **'Local Offline Mode'**
  String get shell_local_offline_mode;

  /// No description provided for @shell_global_search.
  ///
  /// In en, this message translates to:
  /// **'Global search'**
  String get shell_global_search;

  /// No description provided for @shell_home_prefix.
  ///
  /// In en, this message translates to:
  /// **'Home / {title}'**
  String shell_home_prefix(String title);

  /// No description provided for @nav_group_operations.
  ///
  /// In en, this message translates to:
  /// **'Operations'**
  String get nav_group_operations;

  /// No description provided for @nav_group_inventory.
  ///
  /// In en, this message translates to:
  /// **'Inventory'**
  String get nav_group_inventory;

  /// No description provided for @nav_group_administration.
  ///
  /// In en, this message translates to:
  /// **'Administration'**
  String get nav_group_administration;

  /// No description provided for @nav_pos.
  ///
  /// In en, this message translates to:
  /// **'POS'**
  String get nav_pos;

  /// No description provided for @nav_sales_history.
  ///
  /// In en, this message translates to:
  /// **'Sales History'**
  String get nav_sales_history;

  /// No description provided for @nav_products.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get nav_products;

  /// No description provided for @nav_vegetables.
  ///
  /// In en, this message translates to:
  /// **'Vegetables'**
  String get nav_vegetables;

  /// No description provided for @nav_categories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get nav_categories;

  /// No description provided for @nav_suppliers.
  ///
  /// In en, this message translates to:
  /// **'Suppliers'**
  String get nav_suppliers;

  /// No description provided for @nav_purchases.
  ///
  /// In en, this message translates to:
  /// **'Purchases'**
  String get nav_purchases;

  /// No description provided for @nav_receipts.
  ///
  /// In en, this message translates to:
  /// **'Receipts'**
  String get nav_receipts;

  /// No description provided for @nav_alerts.
  ///
  /// In en, this message translates to:
  /// **'Alerts'**
  String get nav_alerts;

  /// No description provided for @nav_users.
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get nav_users;

  /// No description provided for @nav_settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get nav_settings;

  /// No description provided for @nav_receipt_setup.
  ///
  /// In en, this message translates to:
  /// **'Receipt Setup'**
  String get nav_receipt_setup;

  /// No description provided for @topbar_warehouse.
  ///
  /// In en, this message translates to:
  /// **'Warehouse'**
  String get topbar_warehouse;

  /// No description provided for @section_pos_label.
  ///
  /// In en, this message translates to:
  /// **'POS / Cashier'**
  String get section_pos_label;

  /// No description provided for @section_pos_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Sell products, checkout invoices, and print receipts.'**
  String get section_pos_subtitle;

  /// No description provided for @section_warehouse_label.
  ///
  /// In en, this message translates to:
  /// **'Warehouse / Inventory'**
  String get section_warehouse_label;

  /// No description provided for @section_warehouse_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Track stock, purchases, suppliers, and alerts.'**
  String get section_warehouse_subtitle;

  /// No description provided for @launch_open_module.
  ///
  /// In en, this message translates to:
  /// **'Open Module'**
  String get launch_open_module;

  /// No description provided for @warehouse_low_stock_count.
  ///
  /// In en, this message translates to:
  /// **'{count} low stock'**
  String warehouse_low_stock_count(String count);

  /// No description provided for @warehouse_purchase_orders.
  ///
  /// In en, this message translates to:
  /// **'Purchase Orders'**
  String get warehouse_purchase_orders;

  /// No description provided for @warehouse_pending_count.
  ///
  /// In en, this message translates to:
  /// **'{count} pending'**
  String warehouse_pending_count(String count);

  /// No description provided for @warehouse_stock_value.
  ///
  /// In en, this message translates to:
  /// **'Stock Value'**
  String get warehouse_stock_value;

  /// No description provided for @login_welcome_back.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get login_welcome_back;

  /// No description provided for @login_sign_in_hint.
  ///
  /// In en, this message translates to:
  /// **'Sign in to your role account to continue.'**
  String get login_sign_in_hint;

  /// No description provided for @login_sign_in.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get login_sign_in;

  /// No description provided for @login_username_required.
  ///
  /// In en, this message translates to:
  /// **'Username is required'**
  String get login_username_required;

  /// No description provided for @login_password_required.
  ///
  /// In en, this message translates to:
  /// **'Password is required'**
  String get login_password_required;

  /// No description provided for @login_demo_accounts.
  ///
  /// In en, this message translates to:
  /// **'Demo accounts'**
  String get login_demo_accounts;

  /// No description provided for @login_demo_accounts_values.
  ///
  /// In en, this message translates to:
  /// **'Admin: admin / admin123\\nManager: manager / manager123\\nCashier: cashier / cashier123'**
  String get login_demo_accounts_values;

  /// No description provided for @login_hero_title.
  ///
  /// In en, this message translates to:
  /// **'Supercharge\\nYour Sales'**
  String get login_hero_title;

  /// No description provided for @login_hero_subtitle.
  ///
  /// In en, this message translates to:
  /// **'A modern, lightning-fast point of sale system designed to help you manage your inventory, process sales securely, and run your business seamlessly.'**
  String get login_hero_subtitle;

  /// No description provided for @settings_title.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings_title;

  /// No description provided for @settings_last_update.
  ///
  /// In en, this message translates to:
  /// **'Last update: {value}'**
  String settings_last_update(String value);

  /// No description provided for @settings_market_name.
  ///
  /// In en, this message translates to:
  /// **'Market Name *'**
  String get settings_market_name;

  /// No description provided for @settings_receipt_footer.
  ///
  /// In en, this message translates to:
  /// **'Receipt Footer'**
  String get settings_receipt_footer;

  /// No description provided for @settings_language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settings_language;

  /// No description provided for @settings_receipt_setup_title.
  ///
  /// In en, this message translates to:
  /// **'Receipt Setup'**
  String get settings_receipt_setup_title;

  /// No description provided for @settings_receipt_setup_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Edit receipt header/footer and preview live.'**
  String get settings_receipt_setup_subtitle;

  /// No description provided for @settings_receipt_saved.
  ///
  /// In en, this message translates to:
  /// **'Receipt information saved'**
  String get settings_receipt_saved;

  /// No description provided for @settings_save_receipt_setup.
  ///
  /// In en, this message translates to:
  /// **'Save Receipt Setup'**
  String get settings_save_receipt_setup;

  /// No description provided for @settings_receipt_preview.
  ///
  /// In en, this message translates to:
  /// **'Receipt Preview'**
  String get settings_receipt_preview;

  /// No description provided for @settings_market_name_placeholder.
  ///
  /// In en, this message translates to:
  /// **'Market Name'**
  String get settings_market_name_placeholder;

  /// No description provided for @settings_invoice_preview.
  ///
  /// In en, this message translates to:
  /// **'Invoice: PREVIEW'**
  String get settings_invoice_preview;

  /// No description provided for @settings_sample_product.
  ///
  /// In en, this message translates to:
  /// **'Sample Product'**
  String get settings_sample_product;

  /// No description provided for @settings_sample_item_line.
  ///
  /// In en, this message translates to:
  /// **'1 x IQD 500'**
  String get settings_sample_item_line;

  /// No description provided for @settings_sample_total_amount.
  ///
  /// In en, this message translates to:
  /// **'IQD 500'**
  String get settings_sample_total_amount;

  /// No description provided for @settings_receipt_footer_placeholder.
  ///
  /// In en, this message translates to:
  /// **'Receipt footer'**
  String get settings_receipt_footer_placeholder;

  /// No description provided for @users_title.
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get users_title;

  /// No description provided for @users_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage user accounts, roles and activation status.'**
  String get users_subtitle;

  /// No description provided for @users_search_hint.
  ///
  /// In en, this message translates to:
  /// **'Search users'**
  String get users_search_hint;

  /// No description provided for @users_create_user.
  ///
  /// In en, this message translates to:
  /// **'Create User'**
  String get users_create_user;

  /// No description provided for @users_edit_user.
  ///
  /// In en, this message translates to:
  /// **'Edit User'**
  String get users_edit_user;

  /// No description provided for @users_no_users.
  ///
  /// In en, this message translates to:
  /// **'No users'**
  String get users_no_users;

  /// No description provided for @users_no_users_message.
  ///
  /// In en, this message translates to:
  /// **'Create users for admins, managers, and cashiers.'**
  String get users_no_users_message;

  /// No description provided for @users_delete_user.
  ///
  /// In en, this message translates to:
  /// **'Delete User'**
  String get users_delete_user;

  /// No description provided for @users_delete_user_message.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{username}\" permanently?'**
  String users_delete_user_message(String username);

  /// No description provided for @users_deleted.
  ///
  /// In en, this message translates to:
  /// **'User deleted'**
  String get users_deleted;

  /// No description provided for @users_password_keep.
  ///
  /// In en, this message translates to:
  /// **'Password (leave empty to keep)'**
  String get users_password_keep;

  /// No description provided for @users_password_required.
  ///
  /// In en, this message translates to:
  /// **'Password *'**
  String get users_password_required;

  /// No description provided for @categories_title.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categories_title;

  /// No description provided for @categories_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Create and maintain product categories.'**
  String get categories_subtitle;

  /// No description provided for @categories_search_hint.
  ///
  /// In en, this message translates to:
  /// **'Search category'**
  String get categories_search_hint;

  /// No description provided for @categories_no_categories.
  ///
  /// In en, this message translates to:
  /// **'No categories'**
  String get categories_no_categories;

  /// No description provided for @categories_no_categories_message.
  ///
  /// In en, this message translates to:
  /// **'Add your first category.'**
  String get categories_no_categories_message;

  /// No description provided for @categories_description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get categories_description;

  /// No description provided for @categories_create.
  ///
  /// In en, this message translates to:
  /// **'Create Category'**
  String get categories_create;

  /// No description provided for @categories_edit.
  ///
  /// In en, this message translates to:
  /// **'Edit Category'**
  String get categories_edit;

  /// No description provided for @categories_delete_title.
  ///
  /// In en, this message translates to:
  /// **'Delete Category'**
  String get categories_delete_title;

  /// No description provided for @categories_delete_message.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\" permanently?'**
  String categories_delete_message(String name);

  /// No description provided for @categories_deleted.
  ///
  /// In en, this message translates to:
  /// **'Category deleted'**
  String get categories_deleted;

  /// No description provided for @suppliers_title.
  ///
  /// In en, this message translates to:
  /// **'Suppliers'**
  String get suppliers_title;

  /// No description provided for @suppliers_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage supplier contact details and status.'**
  String get suppliers_subtitle;

  /// No description provided for @suppliers_search_hint.
  ///
  /// In en, this message translates to:
  /// **'Search supplier'**
  String get suppliers_search_hint;

  /// No description provided for @suppliers_no_suppliers.
  ///
  /// In en, this message translates to:
  /// **'No suppliers'**
  String get suppliers_no_suppliers;

  /// No description provided for @suppliers_no_suppliers_message.
  ///
  /// In en, this message translates to:
  /// **'Add at least one supplier for purchases.'**
  String get suppliers_no_suppliers_message;

  /// No description provided for @suppliers_create.
  ///
  /// In en, this message translates to:
  /// **'Create Supplier'**
  String get suppliers_create;

  /// No description provided for @suppliers_edit.
  ///
  /// In en, this message translates to:
  /// **'Edit Supplier'**
  String get suppliers_edit;

  /// No description provided for @suppliers_delete_title.
  ///
  /// In en, this message translates to:
  /// **'Delete Supplier'**
  String get suppliers_delete_title;

  /// No description provided for @suppliers_delete_message.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\" permanently?'**
  String suppliers_delete_message(String name);

  /// No description provided for @suppliers_deleted.
  ///
  /// In en, this message translates to:
  /// **'Supplier deleted'**
  String get suppliers_deleted;

  /// No description provided for @products_today_sales.
  ///
  /// In en, this message translates to:
  /// **'Today Sales'**
  String get products_today_sales;

  /// No description provided for @products_warehouse_linked.
  ///
  /// In en, this message translates to:
  /// **'Warehouse linked'**
  String get products_warehouse_linked;

  /// No description provided for @products_invoices_today.
  ///
  /// In en, this message translates to:
  /// **'Invoices Today'**
  String get products_invoices_today;

  /// No description provided for @products_from_pos.
  ///
  /// In en, this message translates to:
  /// **'From POS'**
  String get products_from_pos;

  /// No description provided for @products_average_basket.
  ///
  /// In en, this message translates to:
  /// **'Average Basket'**
  String get products_average_basket;

  /// No description provided for @products_sales_invoices.
  ///
  /// In en, this message translates to:
  /// **'Sales / Invoices'**
  String get products_sales_invoices;

  /// No description provided for @products_vegetables.
  ///
  /// In en, this message translates to:
  /// **'Vegetables'**
  String get products_vegetables;

  /// No description provided for @products_vegetables_required_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Vegetables category is required before adding items.'**
  String get products_vegetables_required_subtitle;

  /// No description provided for @products_create_vegetables_first.
  ///
  /// In en, this message translates to:
  /// **'Create Vegetables category first'**
  String get products_create_vegetables_first;

  /// No description provided for @products_create_vegetables_message.
  ///
  /// In en, this message translates to:
  /// **'Create it here directly, then start adding vegetables items.'**
  String get products_create_vegetables_message;

  /// No description provided for @products_create_vegetables.
  ///
  /// In en, this message translates to:
  /// **'Create Vegetables Category'**
  String get products_create_vegetables;

  /// No description provided for @products_vegetables_created.
  ///
  /// In en, this message translates to:
  /// **'Vegetables category created'**
  String get products_vegetables_created;

  /// No description provided for @products_vegetables_inventory.
  ///
  /// In en, this message translates to:
  /// **'Vegetables Inventory'**
  String get products_vegetables_inventory;

  /// No description provided for @products_vegetables_inventory_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage vegetables items and stock.'**
  String get products_vegetables_inventory_subtitle;

  /// No description provided for @products_title.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get products_title;

  /// No description provided for @products_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage product catalog, pricing, stock and expiry.'**
  String get products_subtitle;

  /// No description provided for @products_search_hint.
  ///
  /// In en, this message translates to:
  /// **'Search name or barcode'**
  String get products_search_hint;

  /// No description provided for @products_status_filter.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get products_status_filter;

  /// No description provided for @products_no_products.
  ///
  /// In en, this message translates to:
  /// **'No products'**
  String get products_no_products;

  /// No description provided for @products_no_products_message.
  ///
  /// In en, this message translates to:
  /// **'Try changing filters or create a product.'**
  String get products_no_products_message;

  /// No description provided for @products_no_vegetables.
  ///
  /// In en, this message translates to:
  /// **'No vegetables'**
  String get products_no_vegetables;

  /// No description provided for @products_no_vegetables_message.
  ///
  /// In en, this message translates to:
  /// **'Create your first vegetable item.'**
  String get products_no_vegetables_message;

  /// No description provided for @products_barcode.
  ///
  /// In en, this message translates to:
  /// **'Barcode'**
  String get products_barcode;

  /// No description provided for @products_buy.
  ///
  /// In en, this message translates to:
  /// **'Buy'**
  String get products_buy;

  /// No description provided for @products_sell.
  ///
  /// In en, this message translates to:
  /// **'Sell'**
  String get products_sell;

  /// No description provided for @products_min.
  ///
  /// In en, this message translates to:
  /// **'Min'**
  String get products_min;

  /// No description provided for @products_delete_title.
  ///
  /// In en, this message translates to:
  /// **'Delete Product'**
  String get products_delete_title;

  /// No description provided for @products_delete_message.
  ///
  /// In en, this message translates to:
  /// **'This will remove \"{name}\" from product list. Continue?'**
  String products_delete_message(String name);

  /// No description provided for @products_deleted.
  ///
  /// In en, this message translates to:
  /// **'Product deleted'**
  String get products_deleted;

  /// No description provided for @products_saved.
  ///
  /// In en, this message translates to:
  /// **'Product saved'**
  String get products_saved;

  /// No description provided for @products_create.
  ///
  /// In en, this message translates to:
  /// **'Create Product'**
  String get products_create;

  /// No description provided for @products_edit.
  ///
  /// In en, this message translates to:
  /// **'Edit Product'**
  String get products_edit;

  /// No description provided for @products_purchase_price.
  ///
  /// In en, this message translates to:
  /// **'Purchase Price *'**
  String get products_purchase_price;

  /// No description provided for @products_sale_price.
  ///
  /// In en, this message translates to:
  /// **'Sale Price *'**
  String get products_sale_price;

  /// No description provided for @products_sale_price_kg.
  ///
  /// In en, this message translates to:
  /// **'Sale Price (per kg) *'**
  String get products_sale_price_kg;

  /// No description provided for @products_product_image.
  ///
  /// In en, this message translates to:
  /// **'Product Image (optional)'**
  String get products_product_image;

  /// No description provided for @products_browse.
  ///
  /// In en, this message translates to:
  /// **'Browse'**
  String get products_browse;

  /// No description provided for @products_min_qty.
  ///
  /// In en, this message translates to:
  /// **'Min Qty *'**
  String get products_min_qty;

  /// No description provided for @products_min_qty_kg.
  ///
  /// In en, this message translates to:
  /// **'Min Qty (kg) *'**
  String get products_min_qty_kg;

  /// No description provided for @products_current_qty.
  ///
  /// In en, this message translates to:
  /// **'Current Qty'**
  String get products_current_qty;

  /// No description provided for @products_current_qty_manual.
  ///
  /// In en, this message translates to:
  /// **'Current Qty (manual) *'**
  String get products_current_qty_manual;

  /// No description provided for @products_current_qty_kg.
  ///
  /// In en, this message translates to:
  /// **'Current Qty (kg)'**
  String get products_current_qty_kg;

  /// No description provided for @products_current_qty_kg_manual.
  ///
  /// In en, this message translates to:
  /// **'Current Qty (kg, manual) *'**
  String get products_current_qty_kg_manual;

  /// No description provided for @products_expiry_date.
  ///
  /// In en, this message translates to:
  /// **'Expiry Date'**
  String get products_expiry_date;

  /// No description provided for @products_manual_adjust.
  ///
  /// In en, this message translates to:
  /// **'Manual stock adjustment'**
  String get products_manual_adjust;

  /// No description provided for @products_manual_adjust_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Enable only for controlled inventory correction.'**
  String get products_manual_adjust_subtitle;

  /// No description provided for @products_invalid_number.
  ///
  /// In en, this message translates to:
  /// **'Invalid number'**
  String get products_invalid_number;

  /// No description provided for @products_must_be_positive.
  ///
  /// In en, this message translates to:
  /// **'Must be zero or positive'**
  String get products_must_be_positive;

  /// No description provided for @products_create_vegetables_first_short.
  ///
  /// In en, this message translates to:
  /// **'Create category \"Vegetables\" first.'**
  String get products_create_vegetables_first_short;

  /// No description provided for @purchases_title.
  ///
  /// In en, this message translates to:
  /// **'Purchases'**
  String get purchases_title;

  /// No description provided for @purchases_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Create purchase invoices and manage posting status.'**
  String get purchases_subtitle;

  /// No description provided for @purchases_search_hint.
  ///
  /// In en, this message translates to:
  /// **'Search invoice'**
  String get purchases_search_hint;

  /// No description provided for @purchases_no_purchases.
  ///
  /// In en, this message translates to:
  /// **'No purchases'**
  String get purchases_no_purchases;

  /// No description provided for @purchases_no_purchases_message.
  ///
  /// In en, this message translates to:
  /// **'Create a purchase invoice to increase stock.'**
  String get purchases_no_purchases_message;

  /// No description provided for @purchases_create.
  ///
  /// In en, this message translates to:
  /// **'Create Purchase'**
  String get purchases_create;

  /// No description provided for @purchases_invoice_no.
  ///
  /// In en, this message translates to:
  /// **'Invoice No *'**
  String get purchases_invoice_no;

  /// No description provided for @purchases_items.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get purchases_items;

  /// No description provided for @purchases_add_item.
  ///
  /// In en, this message translates to:
  /// **'Add Item'**
  String get purchases_add_item;

  /// No description provided for @purchases_add_line_item.
  ///
  /// In en, this message translates to:
  /// **'Add at least one line item.'**
  String get purchases_add_line_item;

  /// No description provided for @purchases_unit_cost.
  ///
  /// In en, this message translates to:
  /// **'Unit Cost'**
  String get purchases_unit_cost;

  /// No description provided for @purchases_stock_impact.
  ///
  /// In en, this message translates to:
  /// **'Stock impact: POSTED adds stock, CANCELED does not add stock.'**
  String get purchases_stock_impact;

  /// No description provided for @purchases_view.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get purchases_view;

  /// No description provided for @purchases_cancel_purchase.
  ///
  /// In en, this message translates to:
  /// **'Cancel Purchase'**
  String get purchases_cancel_purchase;

  /// No description provided for @purchases_cancel_purchase_message.
  ///
  /// In en, this message translates to:
  /// **'Type CONFIRM to cancel and reverse stock impact.'**
  String get purchases_cancel_purchase_message;

  /// No description provided for @purchases_cancel_failed.
  ///
  /// In en, this message translates to:
  /// **'Cannot cancel: some product quantities are already consumed.'**
  String get purchases_cancel_failed;

  /// No description provided for @sales_title.
  ///
  /// In en, this message translates to:
  /// **'Sales History'**
  String get sales_title;

  /// No description provided for @sales_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Review invoices and void when needed.'**
  String get sales_subtitle;

  /// No description provided for @sales_search_hint.
  ///
  /// In en, this message translates to:
  /// **'Search invoice or cashier'**
  String get sales_search_hint;

  /// No description provided for @sales_no_sales.
  ///
  /// In en, this message translates to:
  /// **'No sales found'**
  String get sales_no_sales;

  /// No description provided for @sales_no_sales_message.
  ///
  /// In en, this message translates to:
  /// **'Complete at least one sale from POS.'**
  String get sales_no_sales_message;

  /// No description provided for @sales_cashier.
  ///
  /// In en, this message translates to:
  /// **'Cashier'**
  String get sales_cashier;

  /// No description provided for @sales_amounts.
  ///
  /// In en, this message translates to:
  /// **'Amounts'**
  String get sales_amounts;

  /// No description provided for @sales_actions.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get sales_actions;

  /// No description provided for @sales_amount_summary.
  ///
  /// In en, this message translates to:
  /// **'G {gross}  |  R {returned}  |  N {net}'**
  String sales_amount_summary(String gross, String returned, String net);

  /// No description provided for @sales_void_sale.
  ///
  /// In en, this message translates to:
  /// **'Void Sale'**
  String get sales_void_sale;

  /// No description provided for @sales_void_sale_message.
  ///
  /// In en, this message translates to:
  /// **'Type CONFIRM to void this invoice.'**
  String get sales_void_sale_message;

  /// No description provided for @sales_void_reason.
  ///
  /// In en, this message translates to:
  /// **'Void reason'**
  String get sales_void_reason;

  /// No description provided for @sales_required_audit.
  ///
  /// In en, this message translates to:
  /// **'Required for audit'**
  String get sales_required_audit;

  /// No description provided for @sales_return_items.
  ///
  /// In en, this message translates to:
  /// **'Return Items - {invoice}'**
  String sales_return_items(String invoice);

  /// No description provided for @sales_sold_qty.
  ///
  /// In en, this message translates to:
  /// **'Sold {value}'**
  String sales_sold_qty(String value);

  /// No description provided for @sales_remain_qty.
  ///
  /// In en, this message translates to:
  /// **'Remain {value}'**
  String sales_remain_qty(String value);

  /// No description provided for @sales_return.
  ///
  /// In en, this message translates to:
  /// **'Return'**
  String get sales_return;

  /// No description provided for @sales_invalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid'**
  String get sales_invalid;

  /// No description provided for @sales_max.
  ///
  /// In en, this message translates to:
  /// **'Max {value}'**
  String sales_max(String value);

  /// No description provided for @sales_reason_required.
  ///
  /// In en, this message translates to:
  /// **'Reason *'**
  String get sales_reason_required;

  /// No description provided for @sales_return_success.
  ///
  /// In en, this message translates to:
  /// **'Return processed successfully'**
  String get sales_return_success;

  /// No description provided for @sales_process_return.
  ///
  /// In en, this message translates to:
  /// **'Process Return'**
  String get sales_process_return;

  /// No description provided for @alerts_title.
  ///
  /// In en, this message translates to:
  /// **'Inventory Alerts'**
  String get alerts_title;

  /// No description provided for @alerts_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Track low stock and expiry warnings.'**
  String get alerts_subtitle;

  /// No description provided for @alerts_search_hint.
  ///
  /// In en, this message translates to:
  /// **'Search alerts'**
  String get alerts_search_hint;

  /// No description provided for @alerts_no_alerts.
  ///
  /// In en, this message translates to:
  /// **'No alerts'**
  String get alerts_no_alerts;

  /// No description provided for @alerts_no_alerts_message.
  ///
  /// In en, this message translates to:
  /// **'Everything is currently under control.'**
  String get alerts_no_alerts_message;

  /// No description provided for @alerts_unknown_product.
  ///
  /// In en, this message translates to:
  /// **'Unknown product'**
  String get alerts_unknown_product;

  /// No description provided for @pos_cart_items_count.
  ///
  /// In en, this message translates to:
  /// **'Cart Items Count'**
  String get pos_cart_items_count;

  /// No description provided for @pos_current_cart_qty.
  ///
  /// In en, this message translates to:
  /// **'Current cart quantity'**
  String get pos_current_cart_qty;

  /// No description provided for @pos_cart_total.
  ///
  /// In en, this message translates to:
  /// **'Cart Total (IQD)'**
  String get pos_cart_total;

  /// No description provided for @pos_live_cart_amount.
  ///
  /// In en, this message translates to:
  /// **'Live cart amount'**
  String get pos_live_cart_amount;

  /// No description provided for @pos_selected_payment.
  ///
  /// In en, this message translates to:
  /// **'Selected Payment Method'**
  String get pos_selected_payment;

  /// No description provided for @pos_checkout_mode.
  ///
  /// In en, this message translates to:
  /// **'Checkout mode'**
  String get pos_checkout_mode;

  /// No description provided for @pos_title.
  ///
  /// In en, this message translates to:
  /// **'POS'**
  String get pos_title;

  /// No description provided for @pos_subtitle_default.
  ///
  /// In en, this message translates to:
  /// **'Scan and checkout quickly with colorful product tiles.'**
  String get pos_subtitle_default;

  /// No description provided for @pos_subtitle_vegetables.
  ///
  /// In en, this message translates to:
  /// **'Vegetables mode: showing only vegetables items.'**
  String get pos_subtitle_vegetables;

  /// No description provided for @pos_search_hint.
  ///
  /// In en, this message translates to:
  /// **'Scan barcode or search name'**
  String get pos_search_hint;

  /// No description provided for @pos_create_vegetables_first.
  ///
  /// In en, this message translates to:
  /// **'Create category \"Vegetables\" first to use Vegetables mode.'**
  String get pos_create_vegetables_first;

  /// No description provided for @pos_all_items.
  ///
  /// In en, this message translates to:
  /// **'All Items'**
  String get pos_all_items;

  /// No description provided for @pos_vegetables.
  ///
  /// In en, this message translates to:
  /// **'Vegetables'**
  String get pos_vegetables;

  /// No description provided for @pos_current_cart.
  ///
  /// In en, this message translates to:
  /// **'Current Cart'**
  String get pos_current_cart;

  /// No description provided for @pos_current_cart_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage quantity and checkout.'**
  String get pos_current_cart_subtitle;

  /// No description provided for @pos_quick_add_qty.
  ///
  /// In en, this message translates to:
  /// **'Quick add quantity'**
  String get pos_quick_add_qty;

  /// No description provided for @pos_quick_add_hint.
  ///
  /// In en, this message translates to:
  /// **'Type kg quantity (example: 1 or 1.5)'**
  String get pos_quick_add_hint;

  /// No description provided for @pos_add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get pos_add;

  /// No description provided for @pos_adds_kg_last.
  ///
  /// In en, this message translates to:
  /// **'Adds kg to last added item'**
  String get pos_adds_kg_last;

  /// No description provided for @pos_adds_last.
  ///
  /// In en, this message translates to:
  /// **'Adds to last added item'**
  String get pos_adds_last;

  /// No description provided for @pos_no_items.
  ///
  /// In en, this message translates to:
  /// **'No items yet'**
  String get pos_no_items;

  /// No description provided for @pos_no_items_message.
  ///
  /// In en, this message translates to:
  /// **'Add products from left panel to begin checkout.'**
  String get pos_no_items_message;

  /// No description provided for @pos_remove_item.
  ///
  /// In en, this message translates to:
  /// **'Remove item'**
  String get pos_remove_item;

  /// No description provided for @pos_notes_hint.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get pos_notes_hint;

  /// No description provided for @pos_preview_invoice.
  ///
  /// In en, this message translates to:
  /// **'Preview Invoice'**
  String get pos_preview_invoice;

  /// No description provided for @pos_confirm_sale.
  ///
  /// In en, this message translates to:
  /// **'Confirm Sale'**
  String get pos_confirm_sale;

  /// No description provided for @pos_cannot_add_stock.
  ///
  /// In en, this message translates to:
  /// **'Cannot add more than stock for {name} (available to add: {value}).'**
  String pos_cannot_add_stock(String name, String value);

  /// No description provided for @pos_valid_qty.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid quantity (for example: 1 or 1.5).'**
  String get pos_valid_qty;

  /// No description provided for @pos_no_last_item.
  ///
  /// In en, this message translates to:
  /// **'No last item yet. Scan or add one product first.'**
  String get pos_no_last_item;

  /// No description provided for @pos_last_item_not_found.
  ///
  /// In en, this message translates to:
  /// **'Last item not found. Add a product again.'**
  String get pos_last_item_not_found;

  /// No description provided for @pos_invoice_label.
  ///
  /// In en, this message translates to:
  /// **'Invoice: {value}'**
  String pos_invoice_label(String value);

  /// No description provided for @pos_date_label.
  ///
  /// In en, this message translates to:
  /// **'Date: {value}'**
  String pos_date_label(String value);

  /// No description provided for @receipts_daily.
  ///
  /// In en, this message translates to:
  /// **'Daily receipts'**
  String get receipts_daily;

  /// No description provided for @receipts_monthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly receipts'**
  String get receipts_monthly;

  /// No description provided for @receipts_daily_net.
  ///
  /// In en, this message translates to:
  /// **'Daily Net'**
  String get receipts_daily_net;

  /// No description provided for @receipts_daily_returns.
  ///
  /// In en, this message translates to:
  /// **'Daily Returns'**
  String get receipts_daily_returns;

  /// No description provided for @receipts_daily_avg.
  ///
  /// In en, this message translates to:
  /// **'Daily Avg Basket'**
  String get receipts_daily_avg;

  /// No description provided for @receipts_monthly_net.
  ///
  /// In en, this message translates to:
  /// **'Monthly Net'**
  String get receipts_monthly_net;

  /// No description provided for @receipts_monthly_returns.
  ///
  /// In en, this message translates to:
  /// **'Monthly Returns'**
  String get receipts_monthly_returns;

  /// No description provided for @receipts_monthly_avg.
  ///
  /// In en, this message translates to:
  /// **'Monthly Avg Basket'**
  String get receipts_monthly_avg;

  /// No description provided for @receipts_invoices_count.
  ///
  /// In en, this message translates to:
  /// **'{count} invoices'**
  String receipts_invoices_count(String count);

  /// No description provided for @receipts_gross.
  ///
  /// In en, this message translates to:
  /// **'Gross {value}'**
  String receipts_gross(String value);

  /// No description provided for @receipts_net_per_invoice.
  ///
  /// In en, this message translates to:
  /// **'Net / invoices'**
  String get receipts_net_per_invoice;

  /// No description provided for @receipts_daily_list.
  ///
  /// In en, this message translates to:
  /// **'Daily Invoice List'**
  String get receipts_daily_list;

  /// No description provided for @receipts_daily_list_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Readable list with cashier and return effect.'**
  String get receipts_daily_list_subtitle;

  /// No description provided for @receipts_no_daily.
  ///
  /// In en, this message translates to:
  /// **'No daily receipts'**
  String get receipts_no_daily;

  /// No description provided for @receipts_no_daily_message.
  ///
  /// In en, this message translates to:
  /// **'No invoices for selected day.'**
  String get receipts_no_daily_message;

  /// No description provided for @receipts_net.
  ///
  /// In en, this message translates to:
  /// **'Net {value}'**
  String receipts_net(String value);

  /// No description provided for @receipts_gross_returned.
  ///
  /// In en, this message translates to:
  /// **'Gross {gross}  â¢  Returned {returned}'**
  String receipts_gross_returned(String gross, String returned);

  /// No description provided for @receipts_monthly_summary.
  ///
  /// In en, this message translates to:
  /// **'Monthly Summary by Day'**
  String get receipts_monthly_summary;

  /// No description provided for @receipts_monthly_summary_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Each day with invoice count, gross, returned, and net.'**
  String get receipts_monthly_summary_subtitle;

  /// No description provided for @receipts_days_count.
  ///
  /// In en, this message translates to:
  /// **'{count} days'**
  String receipts_days_count(String count);

  /// No description provided for @receipts_no_monthly.
  ///
  /// In en, this message translates to:
  /// **'No monthly receipts'**
  String get receipts_no_monthly;

  /// No description provided for @receipts_no_monthly_message.
  ///
  /// In en, this message translates to:
  /// **'No invoices for selected month.'**
  String get receipts_no_monthly_message;

  /// No description provided for @product_low_stock_badge.
  ///
  /// In en, this message translates to:
  /// **'LOW STOCK'**
  String get product_low_stock_badge;

  /// No description provided for @product_in_stock.
  ///
  /// In en, this message translates to:
  /// **'In Stock: {value}'**
  String product_in_stock(String value);

  /// No description provided for @product_per_kg.
  ///
  /// In en, this message translates to:
  /// **'{value} /kg'**
  String product_per_kg(String value);

  /// No description provided for @unit_kg.
  ///
  /// In en, this message translates to:
  /// **'kg'**
  String get unit_kg;

  /// No description provided for @errors_init_db.
  ///
  /// In en, this message translates to:
  /// **'Failed to initialize local database.'**
  String get errors_init_db;

  /// No description provided for @errors_invalid_credentials.
  ///
  /// In en, this message translates to:
  /// **'Invalid credentials or inactive account.'**
  String get errors_invalid_credentials;

  /// No description provided for @errors_unique_barcode.
  ///
  /// In en, this message translates to:
  /// **'Barcode already exists.'**
  String get errors_unique_barcode;

  /// No description provided for @errors_unique_username.
  ///
  /// In en, this message translates to:
  /// **'Username already exists.'**
  String get errors_unique_username;

  /// No description provided for @errors_db_generic.
  ///
  /// In en, this message translates to:
  /// **'Database error: {error}'**
  String errors_db_generic(String error);

  /// No description provided for @errors_delete_referenced_product.
  ///
  /// In en, this message translates to:
  /// **'Cannot delete: Product is referenced in database records.'**
  String get errors_delete_referenced_product;

  /// No description provided for @errors_delete_category_linked.
  ///
  /// In en, this message translates to:
  /// **'Cannot delete category: products are linked to it.'**
  String get errors_delete_category_linked;

  /// No description provided for @errors_delete_supplier_linked.
  ///
  /// In en, this message translates to:
  /// **'Cannot delete supplier: purchase records are linked to it.'**
  String get errors_delete_supplier_linked;

  /// No description provided for @errors_delete_last_admin.
  ///
  /// In en, this message translates to:
  /// **'Cannot delete the last admin user.'**
  String get errors_delete_last_admin;

  /// No description provided for @errors_only_paid_return.
  ///
  /// In en, this message translates to:
  /// **'Only paid invoices can process returns.'**
  String get errors_only_paid_return;

  /// No description provided for @errors_return_items_required.
  ///
  /// In en, this message translates to:
  /// **'Add at least one item quantity to return.'**
  String get errors_return_items_required;

  /// No description provided for @errors_return_qty_positive.
  ///
  /// In en, this message translates to:
  /// **'Return quantity must be greater than zero.'**
  String get errors_return_qty_positive;

  /// No description provided for @errors_return_qty_exceeds.
  ///
  /// In en, this message translates to:
  /// **'Return quantity exceeds sold quantity for {name}.'**
  String errors_return_qty_exceeds(String name);

  /// No description provided for @alerts_low_stock_message.
  ///
  /// In en, this message translates to:
  /// **'{name} is below minimum quantity.'**
  String alerts_low_stock_message(String name);

  /// No description provided for @receipt_print_offline.
  ///
  /// In en, this message translates to:
  /// **'Printer offline or not connected.'**
  String get receipt_print_offline;

  /// No description provided for @receipt_print_sent.
  ///
  /// In en, this message translates to:
  /// **'Receipt sent to printer: {name}'**
  String receipt_print_sent(String name);

  /// No description provided for @receipt_invoice.
  ///
  /// In en, this message translates to:
  /// **'Invoice: {value}'**
  String receipt_invoice(String value);

  /// No description provided for @receipt_date.
  ///
  /// In en, this message translates to:
  /// **'Date: {value}'**
  String receipt_date(String value);

  /// No description provided for @receipt_payment.
  ///
  /// In en, this message translates to:
  /// **'Payment: {value}'**
  String receipt_payment(String value);

  /// No description provided for @receipt_total.
  ///
  /// In en, this message translates to:
  /// **'TOTAL'**
  String get receipt_total;

  /// No description provided for @receipt_notes.
  ///
  /// In en, this message translates to:
  /// **'Notes: {value}'**
  String receipt_notes(String value);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
