import 'package:intl/intl.dart';

import '../../../l10n/s.dart';
import '../../auth/domain/user_role.dart';
import 'domain_enums.dart';

String formatMoney(num value) {
  final locale = S.current.isArabic ? 'ar_IQ' : 'en_IQ';
  final formatter = NumberFormat.currency(
    locale: locale,
    symbol: 'IQD ',
    decimalDigits: 0,
  );
  return formatter.format(value);
}

String formatDateTime(DateTime value) {
  final locale = S.current.isArabic ? 'ar' : 'en';
  final formatter = DateFormat('yyyy-MM-dd HH:mm', locale);
  return formatter.format(value);
}

class CategoryEntity {
  CategoryEntity({
    required this.id,
    required this.name,
    this.description = '',
    this.isActive = true,
  });

  final int id;
  final String name;
  final String description;
  final bool isActive;
}

class ProductEntity {
  ProductEntity({
    required this.id,
    required this.name,
    this.barcode,
    required this.purchasePrice,
    required this.salePrice,
    required this.currentQty,
    this.categoryId,
    this.expiryDate,
    required this.minQty,
    this.isActive = true,
    this.isDeleted = false,
    this.imagePath,
  });

  final int id;
  final String name;
  final String? barcode;
  final double purchasePrice;
  final double salePrice;
  final double currentQty;
  final int? categoryId;
  final DateTime? expiryDate;
  final double minQty;
  final bool isActive;
  final bool isDeleted;
  final String? imagePath;

  bool get isLowStock => currentQty <= minQty;
}

class SupplierEntity {
  SupplierEntity({
    required this.id,
    required this.name,
    this.phone = '',
    this.address = '',
    this.notes = '',
    this.isActive = true,
  });

  final int id;
  final String name;
  final String phone;
  final String address;
  final String notes;
  final bool isActive;
}

class PurchaseItemEntity {
  PurchaseItemEntity({
    required this.productId,
    required this.qty,
    required this.unitCost,
  });

  final int productId;
  final double qty;
  final double unitCost;

  double get lineTotal => qty * unitCost;
}

class PurchaseEntity {
  PurchaseEntity({
    required this.id,
    required this.supplierId,
    required this.invoiceNo,
    required this.purchaseDateTime,
    required this.items,
    required this.status,
    required this.createdByUserId,
    this.notes = '',
  });

  final int id;
  final int supplierId;
  final String invoiceNo;
  final DateTime purchaseDateTime;
  final List<PurchaseItemEntity> items;
  final PurchaseStatus status;
  final int createdByUserId;
  final String notes;

  double get totalAmount => items.fold(0, (sum, item) => sum + item.lineTotal);
}

class SaleItemEntity {
  SaleItemEntity({
    required this.productId,
    required this.qty,
    required this.unitPrice,
  });

  final int productId;
  final double qty;
  final double unitPrice;

  double get lineTotal => qty * unitPrice;
}

class SaleEntity {
  SaleEntity({
    required this.id,
    required this.invoiceNo,
    required this.saleDateTime,
    required this.items,
    required this.paymentMethod,
    required this.createdByUserId,
    required this.status,
    this.notes = '',
    this.voidReason = '',
  });

  final int id;
  final String invoiceNo;
  final DateTime saleDateTime;
  final List<SaleItemEntity> items;
  final String paymentMethod;
  final int createdByUserId;
  final SaleStatus status;
  final String notes;
  final String voidReason;

  double get totalFinal => items.fold(0, (sum, item) => sum + item.lineTotal);
}

class SaleReturnItemEntity {
  SaleReturnItemEntity({
    required this.productId,
    required this.qty,
    required this.unitPrice,
  });

  final int productId;
  final double qty;
  final double unitPrice;

  double get lineTotal => qty * unitPrice;
}

class SaleReturnEntity {
  SaleReturnEntity({
    required this.id,
    required this.saleId,
    required this.returnDateTime,
    required this.items,
    required this.reason,
    required this.processedByUserId,
  });

  final int id;
  final int saleId;
  final DateTime returnDateTime;
  final List<SaleReturnItemEntity> items;
  final String reason;
  final int processedByUserId;

  double get totalReturned =>
      items.fold(0, (sum, item) => sum + item.lineTotal);
}

class UserEntity {
  UserEntity({
    required this.id,
    required this.fullName,
    required this.username,
    required this.passwordHash,
    required this.role,
    this.isActive = true,
  });

  final int id;
  final String fullName;
  final String username;
  final String passwordHash;
  final UserRole role;
  final bool isActive;
}

class SettingsEntity {
  SettingsEntity({
    this.marketName = 'Market POS',
    this.address = '',
    this.phone = '',
    this.receiptFooter = 'Thank you.',
    this.logoPath,
    DateTime? updatedAt,
  }) : updatedAt = updatedAt ?? DateTime.now();

  final String marketName;
  final String address;
  final String phone;
  final String receiptFooter;
  final String? logoPath;
  final DateTime updatedAt;
}

class AlertEntity {
  AlertEntity({
    required this.id,
    required this.productId,
    required this.alertType,
    required this.message,
    required this.createdAt,
    this.isResolved = false,
    this.resolvedAt,
  });

  final int id;
  final int productId;
  final AlertType alertType;
  final String message;
  final DateTime createdAt;
  final bool isResolved;
  final DateTime? resolvedAt;
}

class ProductFormModel {
  ProductFormModel({
    this.id,
    this.name = '',
    this.barcode = '',
    this.purchasePrice = 0,
    this.salePrice = 0,
    this.currentQty = 0,
    this.categoryId,
    this.expiryDate,
    this.minQty = 0,
    this.isActive = true,
    this.isDeleted = false,
    this.manualAdjustQty = false,
    this.imagePath = '',
  });

  final int? id;
  final String name;
  final String barcode;
  final double purchasePrice;
  final double salePrice;
  final double currentQty;
  final int? categoryId;
  final DateTime? expiryDate;
  final double minQty;
  final bool isActive;
  final bool isDeleted;
  final bool manualAdjustQty;
  final String imagePath;
}

class SupplierFormModel {
  SupplierFormModel({
    this.id,
    this.name = '',
    this.phone = '',
    this.address = '',
    this.notes = '',
    this.isActive = true,
  });

  final int? id;
  final String name;
  final String phone;
  final String address;
  final String notes;
  final bool isActive;
}

class PurchaseDraftModel {
  PurchaseDraftModel({
    this.id,
    this.supplierId,
    this.invoiceNo = '',
    DateTime? purchaseDateTime,
    this.notes = '',
    this.status = PurchaseStatus.posted,
    this.items = const [],
  }) : purchaseDateTime = purchaseDateTime ?? DateTime.now();

  final int? id;
  final int? supplierId;
  final String invoiceNo;
  final DateTime purchaseDateTime;
  final String notes;
  final PurchaseStatus status;
  final List<PurchaseItemEntity> items;
}

class SaleDraftModel {
  SaleDraftModel({
    this.paymentMethod = 'Cash',
    this.notes = '',
    this.items = const [],
  });

  final String paymentMethod;
  final String notes;
  final List<SaleItemEntity> items;
}
