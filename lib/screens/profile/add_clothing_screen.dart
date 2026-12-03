import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../services/clothing_classifier_service.dart';
import '../../services/clothing_service.dart';

const _clothingCategories = [
  'Pantalon',
  'Short',
  'Haut',
  'Robe',
  'Jupe',
  'Veste',
  'Manteau',
  'Chaussures',
  'Accessoire',
  'Autre',
];

class AddClothingScreen extends StatefulWidget {
  final bool autoDetect;

  const AddClothingScreen({super.key, this.autoDetect = false});

  @override
  State<AddClothingScreen> createState() => _AddClothingScreenState();
}

class _AddClothingScreenState extends State<AddClothingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _sizeController = TextEditingController();
  final _brandController = TextEditingController();
  final _priceController = TextEditingController();
  final _imagePicker = ImagePicker();
  final _clothingService = ClothingService();
  final _classifier = ClothingClassifierService.instance;

  XFile? _image;
  Uint8List? _imageBytes;
  String? _category;
  bool _isPickingImage = false;
  bool _isDetecting = false;
  bool _isSaving = false;
  ClothingPrediction? _prediction;
  String? _detectionMessage;
  String? _errorMessage;

  Future<void> _pickImage() async {
    setState(() {
      _isPickingImage = true;
      _errorMessage = null;
    });

    try {
      final image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1600,
      );
      if (image == null) return;

      final bytes = await image.readAsBytes();
      if (!mounted) return;
      setState(() {
        _image = image;
        _imageBytes = bytes;
        _prediction = null;
        _detectionMessage = null;
        if (widget.autoDetect) _category = null;
      });

      if (widget.autoDetect) {
        await _detectClothing(bytes);
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Impossible de charger cette image : $error';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isPickingImage = false;
        });
      }
    }
  }

  Future<void> _detectClothing(Uint8List imageBytes) async {
    setState(() {
      _isDetecting = true;
      _errorMessage = null;
    });

    try {
      final prediction = await _classifier.predict(imageBytes);
      if (!mounted) return;
      setState(() {
        _prediction = prediction;
        if (prediction == null) {
          _detectionMessage =
              'Aucune catégorie reconnue avec assez de confiance. '
              'Choisis-la dans la liste.';
          return;
        }

        _category = prediction.category;
        if (_titleController.text.trim().isEmpty) {
          _titleController.text = prediction.title;
        }
        _detectionMessage =
            'Suggestion IA : ${prediction.title} · ${prediction.category} '
            '(score du modèle : ${(prediction.confidence * 100).round()} %). '
            'Vérifie le résultat ; tu peux le modifier.';
      });
    } catch (error) {
      if (mounted) {
        setState(() {
          _errorMessage =
              'La reconnaissance locale a échoué : $error. '
              'Tu peux sélectionner la catégorie manuellement.';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isDetecting = false;
        });
      }
    }
  }

  Future<void> _saveClothing() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final user = FirebaseAuth.instance.currentUser;
    final image = _image;
    final category = _category;
    final price = int.tryParse(_priceController.text);
    if (user == null || image == null || price == null || category == null) {
      setState(() {
        _errorMessage = user == null
            ? 'Vous devez être connecté pour ajouter un vêtement.'
            : 'Veuillez choisir une image, une catégorie et un prix valide.';
      });
      return;
    }

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      await _clothingService.addClothing(
        ownerId: user.uid,
        title: _titleController.text.trim(),
        category: category,
        size: _sizeController.text.trim(),
        brand: _brandController.text.trim(),
        price: price,
        image: image,
      );
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Impossible d’ajouter le vêtement : $error';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  String? _requiredField(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return 'Veuillez saisir $label.';
    }
    return null;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _sizeController.dispose();
    _brandController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ajouter un vêtement')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  OutlinedButton.icon(
                    onPressed: _isPickingImage ? null : _pickImage,
                    icon: _isPickingImage
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.add_photo_alternate_outlined),
                    label: Text(
                      _image == null ? 'Choisir une image' : 'Changer l’image',
                    ),
                  ),
                  if (_imageBytes != null) ...[
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.memory(
                        _imageBytes!,
                        height: 220,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ],
                  if (_isDetecting) ...[
                    const SizedBox(height: 12),
                    const LinearProgressIndicator(),
                    const SizedBox(height: 8),
                    const Text('Reconnaissance locale du vêtement…'),
                  ],
                  if (_detectionMessage != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _detectionMessage!,
                      style: TextStyle(
                        color: _prediction == null
                            ? Theme.of(context).colorScheme.onSurfaceVariant
                            : Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  TextFormField(
                    key: const ValueKey('clothing-title'),
                    controller: _titleController,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Titre',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) => _requiredField(value, 'un titre'),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    key: ValueKey('clothing-category-$_category'),
                    initialValue: _category,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Catégorie',
                      border: OutlineInputBorder(),
                    ),
                    items: _clothingCategories
                        .map(
                          (category) => DropdownMenuItem(
                            value: category,
                            child: Text(category),
                          ),
                        )
                        .toList(),
                    onChanged: _isSaving
                        ? null
                        : (category) => setState(() => _category = category),
                    validator: (value) => value == null
                        ? 'Veuillez choisir une catégorie.'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    key: const ValueKey('clothing-size'),
                    controller: _sizeController,
                    textCapitalization: TextCapitalization.characters,
                    decoration: const InputDecoration(
                      labelText: 'Taille',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) => _requiredField(value, 'une taille'),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    key: const ValueKey('clothing-brand'),
                    controller: _brandController,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Marque',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) => _requiredField(value, 'une marque'),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    key: const ValueKey('clothing-price'),
                    controller: _priceController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(
                      labelText: 'Prix (MAD)',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      final requiredError = _requiredField(value, 'un prix');
                      if (requiredError != null) return requiredError;
                      if (int.tryParse(value!) == null) {
                        return 'Saisissez un prix valide.';
                      }
                      return null;
                    },
                  ),
                  if (_errorMessage != null) ...[
                    const SizedBox(height: 16),
                    Text(
                      _errorMessage!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  SizedBox(
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _isSaving ? null : _saveClothing,
                      child: _isSaving
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Valider'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
