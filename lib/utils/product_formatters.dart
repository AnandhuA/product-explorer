import 'app_strings.dart';

String formatProductPrice(double price) =>
    AppStrings.price(price.toStringAsFixed(2));

String formatProductCategory(String category) => category
    .split('-')
    .where((word) => word.isNotEmpty)
    .map((word) => '${word[0].toUpperCase()}${word.substring(1)}')
    .join(' ');

String formatProductDiscount(double discount) =>
    AppStrings.discount(discount.toStringAsFixed(2));

String formatProductRating(double rating) => rating.toStringAsFixed(1);
