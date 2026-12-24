import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:material_ui/material_ui.dart';

import '../repositories/product_photos.dart';

class ProductPhotoScope extends InheritedWidget {
  const ProductPhotoScope({
    super.key,
    required this.photos,
    this.createImageCache,
    required super.child,
  });

  final ProductPhotos photos;
  final BaseCacheManager Function()? createImageCache;

  static ProductPhotoScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ProductPhotoScope>();

  @override
  bool updateShouldNotify(ProductPhotoScope oldWidget) =>
      photos != oldWidget.photos ||
      createImageCache != oldWidget.createImageCache;
}

class CachedProductPhoto extends StatefulWidget {
  const CachedProductPhoto({
    super.key,
    required this.source,
    required this.photos,
    this.networkFallback,
    required this.placeholder,
    required this.frameBuilder,
    this.label,
    this.cacheWidth,
  });

  final String source;
  final ProductPhotos photos;
  final WidgetBuilder? networkFallback;
  final Widget placeholder;
  final ImageFrameBuilder frameBuilder;
  final String? label;
  final int? cacheWidth;

  @override
  State<CachedProductPhoto> createState() => _CachedProductPhotoState();
}

class _CachedProductPhotoState extends State<CachedProductPhoto> {
  late Future<Uint8List?> _photo;
  late StreamSubscription<String> _savedPhotos;

  Future<Uint8List?> _loadPhoto() => widget.networkFallback == null
      ? widget.photos.load(widget.source)
      : widget.photos.readCached(widget.source);

  void _listenForDownloads() {
    _savedPhotos = widget.photos.savedPhotos.listen((url) {
      if (!mounted || url != Uri.tryParse(widget.source.trim())?.toString()) {
        return;
      }
      final updated = _loadPhoto();
      if (updated == _photo) return;
      setState(() {
        _photo = updated;
      });
    });
  }

  @override
  void initState() {
    super.initState();
    _photo = _loadPhoto();
    _listenForDownloads();
  }

  @override
  void didUpdateWidget(CachedProductPhoto oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.photos != widget.photos) {
      unawaited(_savedPhotos.cancel());
      _listenForDownloads();
    }
    if (oldWidget.source != widget.source ||
        oldWidget.photos != widget.photos ||
        (oldWidget.networkFallback == null) !=
            (widget.networkFallback == null)) {
      _photo = _loadPhoto();
    }
  }

  @override
  void dispose() {
    unawaited(_savedPhotos.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<Uint8List?>(
    future: _photo,
    builder: (context, snapshot) {
      final bytes = snapshot.connectionState == ConnectionState.done
          ? snapshot.data
          : null;
      if (bytes == null) {
        return snapshot.connectionState == ConnectionState.done
            ? widget.networkFallback?.call(context) ?? widget.placeholder
            : widget.placeholder;
      }
      return Image.memory(
        bytes,
        fit: BoxFit.contain,
        semanticLabel: widget.label,
        cacheWidth: widget.cacheWidth,
        frameBuilder: widget.frameBuilder,
        errorBuilder: (_, _, _) => widget.placeholder,
      );
    },
  );
}
