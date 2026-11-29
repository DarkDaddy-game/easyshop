class Product {
  final int id;
  final String name;
  final String category;
  final String imageUrl;
  final double originalPrice;
  final double price;
  final double rating;
  final int reviewCount;
  final String description;
  final bool inStock;

  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.imageUrl,
    required this.originalPrice,
    required this.price,
    required this.rating,
    required this.reviewCount,
    required this.description,
    this.inStock = true,
  });

  int get discountPercent {
    if (originalPrice <= price || originalPrice == 0) {
      return 0;
    }

    return ((originalPrice - price) / originalPrice * 100).round();
  }

  Product copyWith({
    int? id,
    String? name,
    String? category,
    String? imageUrl,
    double? originalPrice,
    double? price,
    double? rating,
    int? reviewCount,
    String? description,
    bool? inStock,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      imageUrl: imageUrl ?? this.imageUrl,
      originalPrice: originalPrice ?? this.originalPrice,
      price: price ?? this.price,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      description: description ?? this.description,
      inStock: inStock ?? this.inStock,
    );
  }
}
