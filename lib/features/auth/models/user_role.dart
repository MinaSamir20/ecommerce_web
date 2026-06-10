enum UserRole {
  customer,
  seller,
}

extension UserRoleExtension on UserRole {
  String get name {
    switch (this) {
      case UserRole.customer:
        return 'Customer';
      case UserRole.seller:
        return 'Seller';
    }
  }
}
