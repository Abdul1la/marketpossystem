enum UserRole {
  admin('Admin'),
  manager('Manager'),
  cashier('Cashier');

  const UserRole(this.label);
  final String label;
}
