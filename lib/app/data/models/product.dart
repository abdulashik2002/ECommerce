class ProductRating {
  final double rate;
  final int count;

  const ProductRating({required this.rate, required this.count});

  factory ProductRating.fromJson(Map<String, dynamic> json) {
    final dynamic rateValue = json['rate'];
    final dynamic countValue = json['count'];
    final double rate = rateValue is num ? rateValue.toDouble() : 0.0;
    final int count = countValue is num ? countValue.toInt() : 0;
    return ProductRating(rate: rate, count: count);
  }
}

class Product {
  final int id;
  final String title;
  final double price;
  final String description;
  final String category;
  final String image;
  final ProductRating? rating;

  const Product({
    required this.id,
    required this.title,
    required this.price,
    required this.description,
    required this.category,
    required this.image,
    this.rating,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    final dynamic priceValue = json['price'];
    final double price = priceValue is num ? priceValue.toDouble() : 0.0;
    final dynamic ratingValue = json['rating'];
    final ProductRating? rating = ratingValue == null
        ? null
        : ProductRating.fromJson(Map<String, dynamic>.from(ratingValue as Map));
    return Product(
      id: (json['id'] is num) ? (json['id'] as num).toInt() : 0,
      title: (json['title'] ?? '').toString(),
      price: price,
      description: (json['description'] ?? '').toString(),
      category: (json['category'] ?? '').toString(),
      image: (json['image'] ?? '').toString(),
      rating: rating,
    );
  }
}


