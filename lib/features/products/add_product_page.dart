import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/backend/backend_exception.dart';
import '../../core/backend/backend_status.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/leaf_backdrop.dart';
import '../../shared/widgets/yosser_ui.dart';
import '../auth/data/auth_service.dart';
import 'data/product_draft.dart';
import 'data/product_repository.dart';

class AddProductPage extends StatefulWidget {
  const AddProductPage({super.key});

  @override
  State<AddProductPage> createState() => _AddProductPageState();
}

class _AddProductPageState extends State<AddProductPage> {
  final _titleController = TextEditingController();
  String _selectedCategory = 'Biens agricoles';
  final _quantityValueController = TextEditingController();
  final _quantityUnitController = TextEditingController();
  final _priceController = TextEditingController();
  final _locationController = TextEditingController();
  final _descriptionController = TextEditingController();
  String _deliveryOption = 'Oui';
  XFile? _pickedImage;
  Uint8List? _imageBytes;
  bool _isUploadingImage = false;

  final _authService = AuthService();
  final _repository = ProductRepository();

  bool _isLoading = false;

  final ImagePicker _picker = ImagePicker();

  @override
  void dispose() {
    _titleController.dispose();
    _quantityValueController.dispose();
    _quantityUnitController.dispose();
    _priceController.dispose();
    _locationController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      final bytes = await image.readAsBytes();
      setState(() {
        _pickedImage = image;
        _imageBytes = bytes;
      });
    }
  }

  void _resetForm() {
    setState(() {
      _titleController.clear();
      _selectedCategory = 'Biens agricoles';
      _quantityValueController.clear();
      _quantityUnitController.clear();
      _priceController.clear();
      _locationController.clear();
      _descriptionController.clear();
      _deliveryOption = 'Oui';
      _pickedImage = null;
      _imageBytes = null;
    });
  }

  Future<String?> _uploadImageToStorage() async {
    if (_imageBytes == null) return null;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return null;

    setState(() => _isUploadingImage = true);
    try {
      final fileName = 'products/${user.uid}/${DateTime.now().millisecondsSinceEpoch}.jpg';
      
      final storage = FirebaseStorage.instanceFor(
        bucket: 'yosser-2c657.firebasestorage.app',
      );
      final ref = storage.ref().child(fileName);
      
      final metadata = SettableMetadata(
        contentType: 'image/jpeg',
        customMetadata: {'userId': user.uid},
      );
      
      final uploadTask = ref.putData(_imageBytes!, metadata);
      
      final snapshot = await uploadTask;
      final url = await snapshot.ref.getDownloadURL();
      return url;
    } catch (e) {
      debugPrint('Upload error: $e');
      _showMessage('Erreur upload image: ${e.toString()}');
      return null;
    } finally {
      if (mounted) setState(() => _isUploadingImage = false);
    }
  }

  Future<void> _publishProduct() async {
    if (!BackendStatus.isFirebaseReady) {
      _showMessage('Firebase pas encore configuré.');
      return;
    }

    final user = _authService.currentUser;
    if (user == null) {
      _showMessage('Connecte-toi avant de publier un produit.');
      return;
    }

    if (_titleController.text.trim().isEmpty) {
      _showMessage('Veuillez entrer un nom de produit');
      return;
    }
    if (_quantityValueController.text.trim().isEmpty) {
      _showMessage('Veuillez entrer une quantité');
      return;
    }
    if (_priceController.text.trim().isEmpty) {
      _showMessage('Veuillez entrer un prix');
      return;
    }

    setState(() => _isLoading = true);

    String? imageUrl;
    if (_pickedImage != null) {
      imageUrl = await _uploadImageToStorage();
      if (imageUrl == null) {
        setState(() => _isLoading = false);
        return;
      }
    }

    final quantityWithUnit = '${_quantityValueController.text.trim()} ${_quantityUnitController.text.trim()}'.trim();

    try {
      await _repository.createProduct(
        ProductDraft(
          title: _titleController.text.trim(),
          category: _selectedCategory,
          quantity: quantityWithUnit,
          unitPrice: _priceController.text.trim(),
          location: _locationController.text.trim(),
          description: _descriptionController.text.trim(),
          ownerId: user.uid,
          imageUrl: imageUrl,
          deliveryAvailable: _deliveryOption == 'Oui',
        ),
      );

      _showMessage('Produit publié avec succès');
      if (mounted) _resetForm();
    } on BackendException catch (error) {
      _showMessage(error.message);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: LeafBackdrop(
        child: CustomScrollView(
          slivers: [
            const SliverToBoxAdapter(
              child: YosserTopBar(title: 'Publier un produit', showBack: false),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
                child: _ProductForm(
                  titleController: _titleController,
                  selectedCategory: _selectedCategory,
                  onCategoryChanged: (value) => setState(() => _selectedCategory = value),
                  quantityValueController: _quantityValueController,
                  quantityUnitController: _quantityUnitController,
                  priceController: _priceController,
                  locationController: _locationController,
                  descriptionController: _descriptionController,
                  deliveryOption: _deliveryOption,
                  onDeliveryChanged: (value) => setState(() => _deliveryOption = value),
                  pickedImage: _pickedImage,
                  imageBytes: _imageBytes,
                  isUploadingImage: _isUploadingImage,
                  onPickImage: _pickImage,
                  isLoading: _isLoading,
                  onSubmit: _publishProduct,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProductForm extends StatelessWidget {
  const _ProductForm({
    required this.titleController,
    required this.selectedCategory,
    required this.onCategoryChanged,
    required this.quantityValueController,
    required this.quantityUnitController,
    required this.priceController,
    required this.locationController,
    required this.descriptionController,
    required this.deliveryOption,
    required this.onDeliveryChanged,
    required this.pickedImage,
    required this.imageBytes,
    required this.isUploadingImage,
    required this.onPickImage,
    required this.isLoading,
    required this.onSubmit,
  });

  final TextEditingController titleController;
  final String selectedCategory;
  final ValueChanged<String> onCategoryChanged;
  final TextEditingController quantityValueController;
  final TextEditingController quantityUnitController;
  final TextEditingController priceController;
  final TextEditingController locationController;
  final TextEditingController descriptionController;
  final String deliveryOption;
  final ValueChanged<String> onDeliveryChanged;
  final XFile? pickedImage;
  final Uint8List? imageBytes;
  final bool isUploadingImage;
  final VoidCallback onPickImage;
  final bool isLoading;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        YosserCard(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              GestureDetector(
                onTap: onPickImage,
                child: Container(
                  height: 156,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    image: imageBytes != null
                        ? DecorationImage(image: MemoryImage(imageBytes!), fit: BoxFit.cover)
                        : const DecorationImage(
                      image: AssetImage('assets/images/vegs.png'),
                      fit: BoxFit.cover,
                    ),
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withOpacity(0.05),
                          Colors.black.withOpacity(0.55),
                        ],
                      ),
                    ),
                    child: Center(
                      child: isUploadingImage
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const _UploadBadge(),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              _ProfessionalField(
                label: 'Nom du produit',
                controller: titleController,
                hint: 'Ex: Blé tendre',
              ),
              _CategorySelector(
                selectedCategory: selectedCategory,
                onChanged: onCategoryChanged,
              ),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: _ProfessionalField(
                      label: 'Quantité',
                      controller: quantityValueController,
                      hint: 'Ex: 250',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 1,
                    child: _ProfessionalField(
                      label: 'Unité',
                      controller: quantityUnitController,
                      hint: 'Kg, L, sac...',
                    ),
                  ),
                ],
              ),
              _ProfessionalField(
                label: 'Prix unité',
                controller: priceController,
                hint: 'Ex: 15 DT',
              ),
              _ProfessionalField(
                label: 'Localisation',
                controller: locationController,
                hint: 'Ex: Tunis, Ariana...',
              ),
              _DescriptionBox(controller: descriptionController),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            const Text('Livraison : ', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(width: 12),
            Expanded(
              child: _CategoryChip(
                label: 'Oui',
                selected: deliveryOption == 'Oui',
                onTap: () => onDeliveryChanged('Oui'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _CategoryChip(
                label: 'Non',
                selected: deliveryOption == 'Non',
                onTap: () => onDeliveryChanged('Non'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        ElevatedButton.icon(
          onPressed: isLoading ? null : onSubmit,
          icon: const Icon(Icons.add_circle_outline),
          label: Text(isLoading ? 'Publication...' : 'Publier le produit'),
        ),
        const BottomNavSpacer(),
      ],
    );
  }
}

class _CategorySelector extends StatelessWidget {
  const _CategorySelector({
    required this.selectedCategory,
    required this.onChanged,
  });

  final String selectedCategory;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Catégorie',
            style: TextStyle(
              color: AppColors.green,
              fontSize: 12,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: _CategoryChip(
                  label: 'Biens agricoles',
                  selected: selectedCategory == 'Biens agricoles',
                  onTap: () => onChanged('Biens agricoles'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _CategoryChip(
                  label: 'Intrants agricoles',
                  selected: selectedCategory == 'Intrants agricoles',
                  onTap: () => onChanged('Intrants agricoles'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 42,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.green : Colors.white,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(
            color: selected ? AppColors.green : const Color(0xFFE6E6E6),
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : AppColors.mutedText,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfessionalField extends StatelessWidget {
  const _ProfessionalField({
    required this.label,
    required this.controller,
    this.hint,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.green,
              fontSize: 12,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: controller,
            decoration: InputDecoration(
              filled: true,
              fillColor: const Color(0xFFF7F7F7),
              hintText: hint,
            ),
          ),
        ],
      ),
    );
  }
}

class _DescriptionBox extends StatelessWidget {
  const _DescriptionBox({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Description',
          style: TextStyle(
            color: AppColors.green,
            fontSize: 12,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          minLines: 3,
          maxLines: 5,
          decoration: const InputDecoration(
            filled: true,
            fillColor: Color(0xFFF7F7F7),
            hintText: 'Décrivez votre produit...',
          ),
        ),
      ],
    );
  }
}

class _UploadBadge extends StatelessWidget {
  const _UploadBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.cloud_upload_outlined, color: AppColors.green, size: 20),
          SizedBox(width: 8),
          Text(
            'Ajouter une photo',
            style: TextStyle(
              color: AppColors.green,
              fontSize: 12,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}