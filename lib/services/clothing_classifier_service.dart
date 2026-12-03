import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:flutter_litert/flutter_litert.dart';
import 'package:image/image.dart' as img;

class ClothingPrediction {
  final String category;
  final String title;
  final double confidence;

  const ClothingPrediction({
    required this.category,
    required this.title,
    required this.confidence,
  });
}

class ClothingClassifierService {
  ClothingClassifierService._();

  static final ClothingClassifierService instance =
      ClothingClassifierService._();

  static const _inputSize = 224;
  static const _minimumScore = 0.12;
  static const _modelAsset = 'assets/models/mobilenet_v3_small_075.tflite';
  static const _labelsAsset = 'assets/models/imagenet_labels.txt';

  Future<CompiledModel>? _modelFuture;
  Future<List<String>>? _labelsFuture;

  Future<ClothingPrediction?> predict(Uint8List imageBytes) async {
    final decoded = img.decodeImage(imageBytes);
    if (decoded == null) {
      throw const FormatException(
        'Le fichier sélectionné n’est pas une image.',
      );
    }

    final oriented = img.bakeOrientation(decoded);
    final resized = img.copyResize(
      oriented,
      width: _inputSize,
      height: _inputSize,
      interpolation: img.Interpolation.linear,
    );
    final input = Float32List(_inputSize * _inputSize * 3);
    var offset = 0;
    for (var y = 0; y < _inputSize; y++) {
      for (var x = 0; x < _inputSize; x++) {
        final pixel = resized.getPixel(x, y);
        input[offset++] = pixel.r.toDouble() / 255;
        input[offset++] = pixel.g.toDouble() / 255;
        input[offset++] = pixel.b.toDouble() / 255;
      }
    }

    final model = await (_modelFuture ??= _loadModel());
    final outputs = await model.runAsync([input]);
    if (outputs.isEmpty) {
      throw StateError('Le modèle n’a retourné aucun résultat.');
    }

    final labels = await (_labelsFuture ??= _loadLabels());
    final scores = outputs.first;
    if (scores.length != labels.length) {
      throw StateError(
        'Le nombre de résultats du modèle ne correspond pas à ses étiquettes.',
      );
    }

    final rankedIndices = List<int>.generate(scores.length, (index) => index)
      ..sort((a, b) => scores[b].compareTo(scores[a]));
    for (final index in rankedIndices.take(5)) {
      final score = scores[index];
      if (!score.isFinite || score < _minimumScore) continue;

      final label = labels[index].trim().toLowerCase();
      final category = clothingCategoryForImageNetLabel(label);
      if (category == null) continue;

      return ClothingPrediction(
        category: category,
        title: _titleForLabel(label, category),
        confidence: score,
      );
    }
    return null;
  }

  Future<CompiledModel> _loadModel() async {
    final asset = await rootBundle.load(_modelAsset);
    final bytes = asset.buffer.asUint8List(
      asset.offsetInBytes,
      asset.lengthInBytes,
    );
    return CompiledModel.fromBufferAsync(
      bytes,
      accelerators: const {Accelerator.cpu},
    );
  }

  Future<List<String>> _loadLabels() async {
    final contents = await rootBundle.loadString(_labelsAsset);
    return contents
        .split(RegExp(r'\r?\n'))
        .where((label) => label.isNotEmpty)
        .toList(growable: false);
  }

  String _titleForLabel(String label, String category) {
    if (label.contains('jean')) return 'Jean';
    if (label.contains('swimming trunks')) return 'Short de bain';
    if (label.contains('miniskirt') ||
        label.contains('overskirt') ||
        label.contains('hoopskirt')) {
      return 'Jupe';
    }
    if (label.contains('shirt') || label.contains('jersey')) return 'Haut';
    if (label.contains('sandal')) return 'Sandales';
    if (label.contains('sneaker') || label.contains('running shoe')) {
      return 'Chaussures de sport';
    }
    return category;
  }
}

String? clothingCategoryForImageNetLabel(String rawLabel) {
  final label = rawLabel.trim().toLowerCase();
  if (label.contains('swimming trunks') || label.contains('shorts')) {
    return 'Short';
  }
  if (label.contains('jean') || label.contains('trouser')) {
    return 'Pantalon';
  }
  if (label.contains('miniskirt') ||
      label.contains('overskirt') ||
      label.contains('hoopskirt')) {
    return 'Jupe';
  }
  if (label.contains('dress') || label.contains('gown')) {
    return 'Robe';
  }
  if (label == 'coat' ||
      label.endsWith(' coat') ||
      label.contains(' coat ') ||
      label.contains('cloak')) {
    return 'Manteau';
  }
  if (label == 'suit' || label.contains('military uniform')) {
    return 'Veste';
  }
  if (label.contains('shirt') ||
      label.contains('jersey') ||
      label.contains('sweatshirt') ||
      label.contains('cardigan') ||
      label.contains('brassiere') ||
      label.contains('bikini') ||
      label.contains('maillot') ||
      label.contains('kimono')) {
    return 'Haut';
  }
  if ((label.contains('shoe') && !label.contains('shop')) ||
      label.contains('sandal') ||
      label.contains('sneaker') ||
      label.contains('boot')) {
    return 'Chaussures';
  }
  if (label.contains('sock') ||
      label == 'hat' ||
      label.endsWith(' hat') ||
      label == 'cap' ||
      label.endsWith(' cap') ||
      label == 'tie' ||
      label.endsWith(' tie') ||
      label.contains('scarf') ||
      label.contains('handbag') ||
      label.contains('backpack') ||
      label == 'purse') {
    return 'Accessoire';
  }
  return null;
}
