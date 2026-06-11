class CartItem {
  final String id;
  final String title;
  final String imagePath;
  final String? imageUrl;
  final String description;
  final String unitPrice;
  final int quantity;
  final int maxQuantity;

  const CartItem({
    required this.id,
    required this.title,
    required this.imagePath,
    this.imageUrl,
    required this.description,
    required this.unitPrice,
    this.quantity = 1,
    required this.maxQuantity,
  });

  CartItem copyWith({int? quantity}) {
    return CartItem(
      id: id,
      title: title,
      imagePath: imagePath,
      imageUrl: imageUrl,
      description: description,
      unitPrice: unitPrice,
      quantity: quantity ?? this.quantity,
      maxQuantity: maxQuantity,
    );
  }
}
