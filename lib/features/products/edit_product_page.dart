import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/backend/backend_collections.dart';
import '../../core/backend/backend_exception.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/leaf_backdrop.dart';
import '../../shared/widgets/yosser_ui.dart';
import '../products/data/product_model.dart';

class EditProductPage extends StatefulWidget {
  const EditProductPage({super.key, required this.product});

  final ProductModel product;

  @override
  State<EditProductPage> createState() => _EditProductPageState();
}

class _EditProductPageState extends State<EditProductPage> {
  late TextEditingController _title;
  late String _selectedCategory;
  late TextEditingController _quantityValue;
  late TextEditingController _quantityUnit;
  late TextEditingController _price;
  late TextEditingController _location;
  late TextEditingController _description;
  late String _deliveryOption;
  XFile? _pickedImage;
  Uint8List? _imageBytes;
  bool _isUploadingImage = false;
  String? _currentImageUrl;
  bool _imageChanged = false;

  bool _loading = false;

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();

    _title = TextEditingController(text: widget.product.title);
    _selectedCategory = widget.product.category;

    // Séparer quantité et unité (ex: "250 Kg" -> "250", "Kg")
    final quantityParts = widget.product.quantity.split(' ');
    if (quantityParts.length >= 2) {
      _quantityValue = TextEditingController(text: quantityParts[0]);
      _quantityUnit = TextEditingController(text: quantityParts.sublist(1).join(' '));
    } else {
      _quantityValue = TextEditingController(text: widget.product.quantity);
      _quantityUnit = TextEditingController();
    }

    _price = TextEditingController(text: widget.product.unitPrice);
    _location = TextEditingController(text: widget.product.location);
    _description = TextEditingController(text: widget.product.description);
    _deliveryOption = widget.product.deliveryAvailable ? 'Oui' : 'Non';
    _currentImageUrl = widget.product.imageUrl;
  }

  @override
  void dispose() {
    _title.dispose();
    _quantityValue.dispose();
    _quantityUnit.dispose();
    _price.dispose();
    _location.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      final bytes = await image.readAsBytes();
      setState(() {
        _pickedImage = image;
        _imageBytes = bytes;
        _imageChanged = true;
      });
    }
  }

  Future<String?> _uploadNewImage() async {
    if (_imageBytes == null) return _currentImageUrl;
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

  Future<void> _updateProduct() async {
    setState(() => _loading = true);

    try {
      String? finalImageUrl = _currentImageUrl;
      if (_imageChanged) {
        finalImageUrl = await _uploadNewImage();
      }

      final quantityWithUnit = '${_quantityValue.text.trim()} ${_quantityUnit.text.trim()}'.trim();

      await FirebaseFirestore.instance
          .collection(BackendCollections.products)
          .doc(widget.product.id)
          .update({
        "title": _title.text.trim(),
        "category": _selectedCategory,
        "quantity": quantityWithUnit,
        "unitPrice": _price.text.trim(),
        "location": _location.text.trim(),
        "description": _description.text.trim(),
        "imageUrl": finalImageUrl,
        "deliveryAvailable": _deliveryOption == 'Oui',
        "updatedAt": FieldValue.serverTimestamp(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Produit modifié avec succès")),
        );
        Navigator.pop(context);
      }
    } on BackendException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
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
                  title: "MODIFIER PRODUIT",
                  onBack: () => Navigator.pop(context),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: YosserCard(
                    child: Column(
                      children: [
                        GestureDetector(
                          onTap: _pickImage,
                          child: Container(
                            height: 156,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(18),
                              image: (_imageBytes != null)
                                  ? DecorationImage(image: MemoryImage(_imageBytes!), fit: BoxFit.cover)
                                  : (_currentImageUrl != null && _currentImageUrl!.isNotEmpty)
                                  ? DecorationImage(image: NetworkImage(_currentImageUrl!), fit: BoxFit.cover)
                                  : const DecorationImage(
                                image: AssetImage('assets/images/home_agriculture_farming.png'),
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
                                child: _isUploadingImage
                                    ? const CircularProgressIndicator(color: Colors.white)
                                    : const _UploadBadge(),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        _field("Nom du produit", _title, hint: "Ex: Blé tendre"),
                        _categorySelector(),
                        Row(
                          children: [
                            Expanded(
                              flex: 2,
                              child: _field("Quantité", _quantityValue, hint: "Ex: 250"),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              flex: 1,
                              child: _field("Unité", _quantityUnit, hint: "Kg, L, sac..."),
                            ),
                          ],
                        ),
                        _field("Prix unité", _price, hint: "Ex: 15 DT"),
                        _field("Localisation", _location, hint: "Ex: Tunis, Ariana..."),
                        _field("Description", _description, maxLines: 4, hint: "Décrivez votre produit..."),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            const Text('Livraison : ', style: TextStyle(fontWeight: FontWeight.w600)),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _CategoryChip(
                                label: 'Oui',
                                selected: _deliveryOption == 'Oui',
                                onTap: () => setState(() => _deliveryOption = 'Oui'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _CategoryChip(
                                label: 'Non',
                                selected: _deliveryOption == 'Non',
                                onTap: () => setState(() => _deliveryOption = 'Non'),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: _loading ? null : _updateProduct,
                          child: Text(_loading ? "Sauvegarde..." : "Modifier"),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(String label, TextEditingController c, {int maxLines = 1, String? hint}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(
                color: AppColors.green,
                fontWeight: FontWeight.w800,
                fontSize: 12,
              )),
          const SizedBox(height: 6),
          TextField(
            controller: c,
            maxLines: maxLines,
            decoration: InputDecoration(
              filled: true,
              fillColor: const Color(0xFFF6F6F6),
              hintText: hint,
            ),
          ),
        ],
      ),
    );
  }

  Widget _categorySelector() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Catégorie',
            style: TextStyle(
              color: AppColors.green,
              fontWeight: FontWeight.w800,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: _CategoryChip(
                  label: 'Biens agricoles',
                  selected: _selectedCategory == 'Biens agricoles',
                  onTap: () => setState(() => _selectedCategory = 'Biens agricoles'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _CategoryChip(
                  label: 'Intrants agricoles',
                  selected: _selectedCategory == 'Intrants agricoles',
                  onTap: () => setState(() => _selectedCategory = 'Intrants agricoles'),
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
            'Changer la photo',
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