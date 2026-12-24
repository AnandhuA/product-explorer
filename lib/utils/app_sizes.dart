import 'package:flutter/painting.dart';

abstract final class AppSizes {
  static const gapExtraSmall = 4.0;
  static const gapSmall = 6.0;
  static const gapMedium = 8.0;
  static const gapLarge = 12.0;
  static const gapExtraLarge = 16.0;
  static const pageInset = 20.0;

  static const roundActionSize = 44.0;
  static const roundActionIcon = 22.0;
  static const exploreTitle = 30.0;
  static const searchHeight = 50.0;
  static const searchRadius = 40.0;
  static const searchPadding = EdgeInsets.symmetric(
    horizontal: 16,
    vertical: 12,
  );
  static const browseHeaderPadding = EdgeInsets.fromLTRB(
    pageInset,
    20,
    pageInset,
    0,
  );
  static const browseSearchPadding = EdgeInsets.fromLTRB(
    pageInset,
    18,
    pageInset,
    0,
  );
  static const browseFiltersPadding = EdgeInsets.fromLTRB(
    pageInset,
    18,
    pageInset,
    26,
  );
  static const browseGridPadding = EdgeInsets.fromLTRB(
    pageInset,
    0,
    pageInset,
    20,
  );
  static const filterHeight = 44.0;
  static const filterText = 16.0;
  static const filterPadding = EdgeInsets.symmetric(
    horizontal: 18,
    vertical: 9,
  );
  static const catalogueMessagePadding = EdgeInsets.all(24);

  static const gridColumnGap = 14.0;
  static const gridRowGap = 20.0;
  static const catalogueSkeletonBarHeight = 12.0;
  static const catalogueSkeletonCount = 8;
  static const gridMinTileWidth = 120.0;
  static const gridThreeColumnWidth = 560.0;
  static const gridFourColumnWidth = 840.0;
  static const tileImageHeight = 190.0;
  static const tileImageCacheWidth = 512;
  static const bagThumbnailCacheWidth = 192;
  static const tileImageRadius = 20.0;
  static const tileImagePadding = EdgeInsets.fromLTRB(8, 30, 8, 8);
  static const tileTitleSize = 15.0;
  static const tileTitleLines = 2;
  static const tileTitleLineHeight = 1.2;
  static const tilePriceSize = 17.0;
  static const tileInlineMetadataWidth = 112.0;
  static const tileMetadataLineHeight = 1.5;
  static const ratingIconSize = 15.0;
  static const ratingGap = 3.0;
  static const ratingTextSize = 13.0;
  static const imageShadowOffset = Offset(0, 7);
  static const imageShadowBlur = 7.0;

  static const detailHeroHeight = 430.0;
  static const detailHeroRadius = 195.0;
  static const detailGalleryTopInset = 66.0;
  static const detailGalleryBottomInset = 26.0;
  static const detailContentPadding = EdgeInsets.fromLTRB(24, 22, 24, 20);
  static const detailTitleSize = 32.0;
  static const detailTitleLineHeight = 1.08;
  static const detailTitleSpacing = 15.0;
  static const detailPriceSize = 30.0;
  static const detailPriceSpacing = 14.0;
  static const discountRadius = 32.0;
  static const discountPadding = EdgeInsets.symmetric(
    horizontal: 12,
    vertical: 5,
  );
  static const descriptionLineHeight = 1.5;
  static const specificationsSpacing = 22.0;
  static const specificationsTitleSize = 19.0;
  static const specificationRowPadding = EdgeInsets.symmetric(vertical: 12);
  static const detailActionsPadding = EdgeInsets.fromLTRB(
    pageInset,
    12,
    pageInset,
    12,
  );
  static const addToBagHeight = 48.0;
  static const addToBagPadding = EdgeInsets.symmetric(
    horizontal: 12,
    vertical: 12,
  );

  static const bagHeightFactor = .75;
  static const bagThumbnailSize = 56.0;
  static const bagPadding = EdgeInsets.all(pageInset);
  static const bagMessagePadding = EdgeInsets.symmetric(vertical: pageInset);
}
