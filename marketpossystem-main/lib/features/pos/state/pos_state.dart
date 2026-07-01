import '../../shared/models/entities.dart';

class PosState {
  final Map<int, double> cartQtyByProductId = {};
  String paymentMethod = 'Cash';
  String notes = '';
  String query = '';

  List<SaleItemEntity> saleItems(List<ProductEntity> products) {
    return cartQtyByProductId.entries.where((entry) => entry.value > 0).map((
      entry,
    ) {
      final product = products.firstWhere((p) => p.id == entry.key);
      return SaleItemEntity(
        productId: entry.key,
        qty: entry.value,
        unitPrice: product.salePrice,
      );
    }).toList();
  }
}
