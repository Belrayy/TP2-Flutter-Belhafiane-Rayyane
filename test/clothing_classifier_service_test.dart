import 'package:flutter_test/flutter_test.dart';
import 'package:tp2_belhafiane_rayyane/services/clothing_classifier_service.dart';

void main() {
  group('clothingCategoryForImageNetLabel', () {
    test('maps garment labels to supported categories', () {
      expect(clothingCategoryForImageNetLabel('blue jean'), 'Pantalon');
      expect(clothingCategoryForImageNetLabel('swimming trunks'), 'Short');
      expect(clothingCategoryForImageNetLabel('academic gown'), 'Robe');
      expect(clothingCategoryForImageNetLabel('running shoe'), 'Chaussures');
    });

    test('does not map unrelated labels through partial word matches', () {
      expect(clothingCategoryForImageNetLabel('suitcase'), isNull);
      expect(clothingCategoryForImageNetLabel('hatchet'), isNull);
      expect(clothingCategoryForImageNetLabel('shoe shop'), isNull);
      expect(
        clothingCategoryForImageNetLabel('soft-coated wheaten terrier'),
        isNull,
      );
    });
  });
}
