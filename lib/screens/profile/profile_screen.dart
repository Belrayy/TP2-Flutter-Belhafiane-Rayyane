import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../services/auth_service.dart';
import '../../services/profile_service.dart';
import 'add_clothing_screen.dart';
import '../login/login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _addressController = TextEditingController();
  final _birthdayController = TextEditingController();
  final _postalCodeController = TextEditingController();
  final _cityController = TextEditingController();
  final _profileService = ProfileService();

  User? _user;
  DateTime? _birthday;
  bool _isLoading = true;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        throw StateError('Aucun utilisateur connecté.');
      }

      final profile = await _profileService.getProfile(user.uid);
      if (!mounted) return;

      _user = user;
      _addressController.text = profile?['address']?.toString() ?? '';
      _postalCodeController.text = profile?['postalCode']?.toString() ?? '';
      _cityController.text = profile?['city']?.toString() ?? '';
      _birthday = _parseBirthday(profile?['birthday']);
      _birthdayController.text = _formatBirthday(_birthday);
    } catch (error) {
      if (mounted) {
        _errorMessage = 'Impossible de charger le profil : $error';
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  DateTime? _parseBirthday(Object? value) {
    if (value is DateTime) return value;
    if (value is Timestamp) return value.toDate();
    if (value is String) return DateTime.tryParse(value);
    return null;
  }

  String _formatBirthday(DateTime? date) {
    if (date == null) return '';
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }

  Future<void> _selectBirthday() async {
    final now = DateTime.now();
    final birthday = _birthday;
    final initialDate = birthday == null || birthday.isAfter(now)
        ? DateTime(now.year - 18, now.month, now.day)
        : birthday.isBefore(DateTime(1900))
        ? DateTime(1900)
        : birthday;
    final selected = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1900),
      lastDate: now,
      helpText: 'Sélectionnez votre anniversaire',
    );

    if (selected != null && mounted) {
      setState(() {
        _birthday = selected;
        _birthdayController.text = _formatBirthday(selected);
      });
    }
  }

  Future<void> _saveProfile() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final user = _user;
    if (user == null) {
      setState(() {
        _errorMessage = 'Aucun utilisateur connecté.';
      });
      return;
    }

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      await _profileService.saveProfile(
        uid: user.uid,
        birthday: _birthday?.toIso8601String(),
        address: _addressController.text.trim(),
        postalCode: _postalCodeController.text.trim(),
        city: _cityController.text.trim(),
      );

      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Profil mis à jour.')));
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Impossible d’enregistrer le profil : $error';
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

  Future<void> _logout() async {
    try {
      await AuthService().signOut();
      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Impossible de se déconnecter : $error')),
        );
      }
    }
  }

  Future<void> _showClothingOptions() async {
    final option = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: const Text('Ajout manuel'),
              subtitle: const Text('Saisir les informations du vêtement'),
              onTap: () => Navigator.pop(context, 'manual'),
            ),
            ListTile(
              leading: Icon(Icons.auto_awesome_outlined),
              title: Text('Ajout automatique'),
              subtitle: Text('Reconnaissance locale de la photo'),
              onTap: () => Navigator.pop(context, 'automatic'),
            ),
          ],
        ),
      ),
    );
    if (!mounted || option == null) return;

    if (option == 'manual' || option == 'automatic') {
      final added = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (_) => AddClothingScreen(autoDetect: option == 'automatic'),
        ),
      );
      if (added == true && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Vêtement ajouté avec succès.')),
        );
      }
    }
  }

  @override
  void dispose() {
    _addressController.dispose();
    _birthdayController.dispose();
    _postalCodeController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_user == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_errorMessage ?? 'Profil indisponible.'),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: _loadProfile,
                child: const Text('Réessayer'),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: _logout,
                child: const Text('Se déconnecter'),
              ),
            ],
          ),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 430),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const CircleAvatar(
                  radius: 38,
                  backgroundColor: Color(0xFFEEEEEE),
                  child: Icon(
                    Icons.person_outline,
                    size: 42,
                    color: Color(0xFF252525),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 50,
                  child: OutlinedButton.icon(
                    key: const ValueKey('profile-add-clothing'),
                    onPressed: _showClothingOptions,
                    icon: const Icon(Icons.add),
                    label: const Text('Ajouter un vêtement'),
                  ),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  key: const ValueKey('profile-login'),
                  initialValue: _user!.email ?? '',
                  readOnly: true,
                  decoration: const InputDecoration(
                    labelText: 'Login',
                    prefixIcon: Icon(Icons.email_outlined),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  key: const ValueKey('profile-password'),
                  initialValue: 'password',
                  readOnly: true,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Mot de passe',
                    helperText: 'Masqué pour votre sécurité',
                    prefixIcon: Icon(Icons.lock_outline),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  key: const ValueKey('profile-birthday'),
                  readOnly: true,
                  controller: _birthdayController,
                  onTap: _selectBirthday,
                  decoration: const InputDecoration(
                    labelText: 'Anniversaire',
                    prefixIcon: Icon(Icons.cake_outlined),
                    suffixIcon: Icon(Icons.calendar_today_outlined),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  key: const ValueKey('profile-address'),
                  controller: _addressController,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Adresse',
                    prefixIcon: Icon(Icons.home_outlined),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  key: const ValueKey('profile-postal-code'),
                  controller: _postalCodeController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(
                    labelText: 'Code postal',
                    prefixIcon: Icon(Icons.markunread_mailbox_outlined),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value != null &&
                        value.isNotEmpty &&
                        !RegExp(r'^\d+$').hasMatch(value)) {
                      return 'Le code postal doit contenir uniquement des chiffres.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  key: const ValueKey('profile-city'),
                  controller: _cityController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Ville',
                    prefixIcon: Icon(Icons.location_city_outlined),
                    border: OutlineInputBorder(),
                  ),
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
                    onPressed: _isSaving ? null : _saveProfile,
                    child: _isSaving
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Valider'),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 50,
                  child: OutlinedButton.icon(
                    onPressed: _logout,
                    icon: const Icon(Icons.logout),
                    label: const Text('Se déconnecter'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
