import 'dart:convert';

import 'package:material_ui/material_ui.dart';

class ClothingImage extends StatelessWidget {
  final String source;
  final BoxFit fit;
  final double? width;
  final double? height;
  final ImageErrorWidgetBuilder? errorBuilder;
  final ImageLoadingBuilder? loadingBuilder;

  const ClothingImage({
    super.key,
    required this.source,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.errorBuilder,
    this.loadingBuilder,
  });

  @override
  Widget build(BuildContext context) {
    final imageProvider = _imageProvider();
    if (imageProvider == null) return _fallback(context);

    return Image(
      image: imageProvider,
      fit: fit,
      width: width,
      height: height,
      loadingBuilder: loadingBuilder,
      errorBuilder: errorBuilder ?? (_, _, _) => _fallback(context),
    );
  }

  ImageProvider<Object>? _imageProvider() {
    if (source.startsWith('data:')) {
      try {
        final data = UriData.parse(source);
        if (!data.mimeType.startsWith('image/')) return null;
        return MemoryImage(data.contentAsBytes());
      } on FormatException {
        return null;
      }
    }

    final uri = Uri.tryParse(source);
    if (uri != null && (uri.scheme == 'https' || uri.scheme == 'http')) {
      return NetworkImage(source);
    }

    try {
      return MemoryImage(base64Decode(source));
    } on FormatException {
      return null;
    }
  }

  Widget _fallback(BuildContext context) {
    return errorBuilder?.call(context, const FormatException(), null) ??
        const Center(
          child: Icon(Icons.image_not_supported_outlined, color: Colors.grey),
        );
  }
}
