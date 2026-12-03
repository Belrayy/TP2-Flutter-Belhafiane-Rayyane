import 'dart:convert';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:tp2_belhafiane_rayyane/widgets/clothing_image.dart';

void main() {
  testWidgets('decodes Base64 data URIs into memory images', (tester) async {
    final imageBytes = Uint8List.fromList(
      img.encodePng(img.Image(width: 1, height: 1)),
    );
    final source = 'data:image/png;base64,${base64Encode(imageBytes)}';

    await tester.pumpWidget(MaterialApp(home: ClothingImage(source: source)));

    expect(tester.widget<Image>(find.byType(Image)).image, isA<MemoryImage>());
  });

  testWidgets('keeps existing HTTP image URLs working', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ClothingImage(source: 'https://example.com/item.jpg'),
      ),
    );

    expect(tester.widget<Image>(find.byType(Image)).image, isA<NetworkImage>());
  });
}
