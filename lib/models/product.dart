import '../utils/product_formatters.dart';

class Product {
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

  String get displayPrice => formatProductPrice(price);

  String get displayCategory => formatProductCategory(category);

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
        (json['images'] as List? ?? const [])
            .whereType<String>()
            .map((url) => url.trim())
            .where((url) => url.isNotEmpty),
      ),
      brand = json['brand'] as String?,
      sku = json['sku'] as String?,
      availability = json['availabilityStatus'] as String?,
      shipping = json['shippingInformation'] as String?,
      warranty = json['warrantyInformation'] as String?,
      returns = json['returnPolicy'] as String?;

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'category': category,
    'price': price,
    'discountPercentage': discount,
    'rating': rating,
    'stock': stock,
    'thumbnail': thumbnail,
    'images': images,
    'brand': brand,
    'sku': sku,
    'availabilityStatus': availability,
    'shippingInformation': shipping,
    'warrantyInformation': warranty,
    'returnPolicy': returns,
  };
}
