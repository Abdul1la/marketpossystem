enum SaleStatus {
  paid('PAID'),
  voided('VOIDED');

  const SaleStatus(this.label);
  final String label;
}

enum PurchaseStatus {
  posted('POSTED'),
  canceled('CANCELED');

  const PurchaseStatus(this.label);
  final String label;
}

enum AlertType {
  lowStock('LOW_STOCK'),
  expirySoon('EXPIRY_SOON'),
  expired('EXPIRED');

  const AlertType(this.label);
  final String label;
}
