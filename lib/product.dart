class Product {
  Product.fromJson(Map<String, dynamic> json)
    : id = json['id'] as int,
      title = json['title'] as String,
      description = json['description'] as String,
      category = json['category'] as String,
      price = (json['price'] as num).toDouble(),
      discount = (json['discountPercentage'] as num?)?.toDouble() ?? 0,
      rating = (json['rating'] as num).toDouble(),
      stock = json['stock'] as int,
      thumbnail = json['thumbnail'] as String?,
      images = List.unmodifiable(
        (json['images'] as List? ?? []).cast<String>(),
      ),
      brand = json['brand'] as String?,
      sku = json['sku'] as String?,
      availability = json['availabilityStatus'] as String?,
      shipping = json['shippingInformation'] as String?,
      warranty = json['warrantyInformation'] as String?,
      returns = json['returnPolicy'] as String?;

  final int id;
  final String title;
  final String description;
  final String category;
  final double price;
  final double discount;
  final double rating;
  final int stock;
  final String? thumbnail;
  final List<String> images;
  final String? brand;
  final String? sku;
  final String? availability;
  final String? shipping;
  final String? warranty;
  final String? returns;

  String get displayPrice => '\$${price.toStringAsFixed(2)}';

  String get displayCategory => category
      .split('-')
      .where((word) => word.isNotEmpty)
      .map((word) => '${word[0].toUpperCase()}${word.substring(1)}')
      .join(' ');
}
