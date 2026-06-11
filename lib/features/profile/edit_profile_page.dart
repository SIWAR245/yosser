import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../core/backend/backend_collections.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/leaf_backdrop.dart';
import '../../shared/widgets/yosser_ui.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key, required this.userData});
  final Map<String, dynamic> userData;

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  late TextEditingController _firstNameController;
  late TextEditingController _lastNameController;
  late TextEditingController _phoneController;
  late TextEditingController _cityController;
  String _selectedRegion = 'Tunis';
  bool _isLoading = false;

  final List<String> _regions = [
    'Tunis', 'Ariana', 'Ben Arous', 'Manouba', 'Nabeul', 'Zaghouan',
    'Bizerte', 'Béja', 'Jendouba', 'Le Kef', 'Siliana', 'Kairouan',
    'Kasserine', 'Sidi Bouzid', 'Sousse', 'Monastir', 'Mahdia', 'Sfax',
    'Gabès', 'Médenine', 'Tataouine', 'Gafsa', 'Tozeur', 'Kébili',
  ];

  @override
  void initState() {
    super.initState();
    _firstNameController = TextEditingController(text: widget.userData['firstName'] ?? '');
    _lastNameController = TextEditingController(text: widget.userData['lastName'] ?? '');
    _phoneController = TextEditingController(text: widget.userData['phone'] ?? '');
    _cityController = TextEditingController(text: widget.userData['city'] ?? '');
    
    final region = widget.userData['region'] as String?;
    if (region != null && _regions.contains(region)) {
      _selectedRegion = region;
    }
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    setState(() => _isLoading = true);
    try {
      final firstName = _firstNameController.text.trim();
      final lastName = _lastNameController.text.trim();
      final fullName = '$firstName $lastName'.trim();

      await FirebaseFirestore.instance
          .collection(BackendCollections.users)
          .doc(user.uid)
          .update({
        'firstName': firstName,
        'lastName': lastName,
        'name': fullName,
        'phone': _phoneController.text.trim(),
        'region': _selectedRegion,
        'city': _cityController.text.trim(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profil mis à jour'), backgroundColor: AppColors.green),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LeafBackdrop(
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: YosserTopBar(
                  title: 'MODIFIER LE PROFIL',
                  onBack: () => Navigator.pop(context),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: YosserCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const _Label('Prénom'),
                        TextField(
                          controller: _firstNameController,
                          decoration: const InputDecoration(filled: true, fillColor: Color(0xFFF7F7F7)),
                        ),
                        const SizedBox(height: 14),
                        const _Label('Nom'),
                        TextField(
                          controller: _lastNameController,
                          decoration: const InputDecoration(filled: true, fillColor: Color(0xFFF7F7F7)),
                        ),
                        const SizedBox(height: 14),
                        const _Label('Téléphone'),
                        TextField(
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          decoration: const InputDecoration(filled: true, fillColor: Color(0xFFF7F7F7)),
                        ),
                        const SizedBox(height: 14),
                        const _Label('Région'),
                        _buildDropdown(),
                        const SizedBox(height: 14),
                        const _Label('Ville'),
                        TextField(
                          controller: _cityController,
                          decoration: const InputDecoration(filled: true, fillColor: Color(0xFFF7F7F7)),
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton(
                          onPressed: _isLoading ? null : _saveProfile,
                          child: Text(_isLoading ? 'Enregistrement...' : 'Enregistrer'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F7F7),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE1E1E1)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedRegion,
          isExpanded: true,
          icon: const Icon(Icons.arrow_drop_down, color: AppColors.green),
          items: _regions.map((item) {
            return DropdownMenuItem(value: item, child: Text(item));
          }).toList(),
          onChanged: (val) {
            if (val != null) setState(() => _selectedRegion = val);
          },
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);
  final String text;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: const TextStyle(color: AppColors.green, fontWeight: FontWeight.bold, fontSize: 12),
      ),
    );
  }
}
