abstract final class AppStrings {
  static const appTitle = 'Product Explorer';
  static const explore = 'Explore';
  static const bag = 'Bag';
  static const loadingProducts = 'Loading products';
  static const refreshingSavedCatalogue = 'Updating saved catalogue…';
  static const showingSavedCatalogue =
      'Showing saved products. Could not refresh.';
  static const couldNotLoadProducts = 'Could not load products';
  static const connectionRetry = 'Check your connection and try again.';
  static const noProducts = 'No products available';
  static const checkForNewProducts = 'Check again for new products.';
  static const searchProducts = 'Search products';
  static const all = 'All';
  static const favourites = 'Favourites';
  static const noMatches = 'No matching products';
  static const adjustSearch = 'Try a different search or filter.';
  static const retry = 'Retry';
  static const clearFilters = 'Clear filters';
  static const closeBag = 'Close bag';
  static const emptyBag = 'Your bag is empty';
  static const bagProductsUnavailable =
      'Bag products are currently unavailable';
  static const back = 'Back';
  static const specifications = 'Specifications';
  static const brand = 'Brand';
  static const stock = 'Stock';
  static const availability = 'Availability';
  static const sku = 'SKU';
  static const shipping = 'Shipping';
  static const removeFavourite = 'Remove from favourites';
  static const addFavourite = 'Add to favourites';
  static const addedToBag = 'Added to bag';
  static const addToBag = 'Add to bag';
  static const goToBag = 'Go to bag';
  static const unspecified = 'Unspecified';
  static const previousImage = 'Previous image';
  static const nextImage = 'Next image';
  static const couldNotSaveChanges = 'Could not save changes';
  static const imageUnavailable = 'Image unavailable';
  static const couldNotSaveAppearance = 'Could not save appearance';
  static const appearance = 'Appearance';
  static const switchToLight = 'Switch to light mode';
  static const switchToDark = 'Switch to dark mode';

  static String productCount(int count) =>
      '$count ${count == 1 ? 'product' : 'products'}';

  static String unavailableProduct(int id) => 'Unavailable product #$id';
  static String removeUnavailableProduct(int id) =>
      'Remove unavailable product #$id';
  static String bagQuantity(int count) => 'Quantity: $count';

  static String removeProduct(String title) => 'Remove $title';
  static String decreaseQuantity(String title) => 'Decrease $title quantity';
  static String increaseQuantity(String title) => 'Increase $title quantity';
  static String stockUnits(int count) => '$count units';

  static String productImage(String title, int index, int total) =>
      '$title, image $index of $total';

  static String imagePosition(int index, int total) => '$index / $total';

  static String ratingOutOfFive(String value) => '$value out of 5';
  static String rated(String value) => 'Rated ${ratingOutOfFive(value)}';

  static String price(String amount) => '\$$amount';
  static String discount(String percent) => '$percent% off';
}
