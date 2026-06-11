import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:yosser/features/cart/data/cart_item.dart';
import 'package:yosser/features/cart/provider/cart_provider.dart';
import 'package:yosser/features/catalog/catalog_page.dart';
import 'package:yosser/shared/widgets/yosser_ui.dart';

import '../../core/backend/backend_collections.dart';
import '../../core/backend/backend_status.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/leaf_backdrop.dart';
import 'package:yosser/data/agri_content.dart' as agri;
import '../products/data/product_model.dart';
import '../products/technical_sheet_page.dart';
import '../products/edit_product_page.dart';

const List<String> tunisianRegions = [
  'Tous',
  'Tunis',
  'Ariana',
  'Ben Arous',
  'Manouba',
  'Nabeul',
  'Zaghouan',
  'Bizerte',
  'Béja',
  'Jendouba',
  'Le Kef',
  'Siliana',
  'Kairouan',
  'Kasserine',
  'Sidi Bouzid',
  'Sousse',
  'Monastir',
  'Mahdia',
  'Sfax',
  'Gabès',
  'Médenine',
  'Tataouine',
  'Gafsa',
  'Tozeur',
  'Kébili',
];

const List<String> categories = [
  'Toutes',
  'Biens agricoles',
  'Intrants agricoles',
];

class CatalogListPage extends StatefulWidget {
  const CatalogListPage({super.key, this.showOnlyMyProducts = false});
  final bool showOnlyMyProducts;

  @override
  State<CatalogListPage> createState() => _CatalogListPageState();
}

class _CatalogListPageState extends State<CatalogListPage> {
  String _searchQuery = '';
  String? _selectedRegion;
  late bool _showOnlyMyProducts;
  String _selectedCategory = 'Toutes';

  @override
  void initState() {
    super.initState();
    _showOnlyMyProducts = widget.showOnlyMyProducts;
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> _buildStream() {
    return FirebaseFirestore.instance
        .collection(BackendCollections.products)
        .where('status', isEqualTo: 'available')
        .snapshots();
  }

  List<ProductModel> _filterProducts(List<ProductModel> products) {
    final user = FirebaseAuth.instance.currentUser;
    return products.where((p) {
      final matchesSearch = _searchQuery.isEmpty ||
          p.title.toLowerCase().contains(_searchQuery) ||
          p.location.toLowerCase().contains(_searchQuery);
      final matchesRegion = _selectedRegion == null ||
          _selectedRegion == 'Tous' ||
          p.location == _selectedRegion;
      final matchesOwner = !_showOnlyMyProducts ||
          (user != null && p.ownerId == user.uid);
      final matchesCategory = _selectedCategory == 'Toutes' ||
          p.category == _selectedCategory;
      return matchesSearch && matchesRegion && matchesOwner && matchesCategory;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: LeafBackdrop(
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: CatalogHeader(
                  title: 'Catalogue Agricole',
                  onBack: () => Navigator.of(context).pop(),
                ),
              ),
              SliverToBoxAdapter(
                child: Container(
                  margin: const EdgeInsets.fromLTRB(14, 12, 14, 0),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.95),
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 16,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      YosserSearchFieldImproved(
                        onChanged: (value) {
                          setState(() {
                            _searchQuery = value.toLowerCase();
                          });
                        },
                        hint: '',
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _FilterBadge(
                              icon: Icons.category_outlined,
                              label: _selectedCategory == 'Toutes' ? 'Catégorie' : _selectedCategory,
                              active: _selectedCategory != 'Toutes',
                              onTap: () => _showCategorySheet(),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _FilterBadge(
                              icon: Icons.person_outline,
                              label: _showOnlyMyProducts ? 'Mes produits' : 'Tous',
                              active: _showOnlyMyProducts,
                              onTap: () => setState(() => _showOnlyMyProducts = !_showOnlyMyProducts),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _FilterBadge(
                              icon: Icons.location_on_outlined,
                              label: _getRegionLabel(),
                              active: _selectedRegion != null && _selectedRegion != 'Tous',
                              onTap: () => _showRegionSheet(),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              if (BackendStatus.isFirebaseReady)
                StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: _buildStream(),
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return SliverFillRemaining(
                        child: Center(child: Text("Erreur: ${snapshot.error}")),
                      );
                    }

                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const SliverFillRemaining(
                        child: Center(
                          child: CircularProgressIndicator(color: AppColors.green),
                        ),
                      );
                    }

                    final docs = snapshot.data?.docs ?? [];
                    final allProducts = docs.map((d) => ProductModel.fromDoc(d)).toList();
                    final products = _filterProducts(allProducts);

                    if (products.isEmpty) {
                      return const SliverFillRemaining(
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.inventory_2_outlined, size: 70, color: AppColors.green),
                              SizedBox(height: 16),
                              Text('Aucun produit disponible',
                                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.text)),
                              SizedBox(height: 8),
                              Text('Modifiez les filtres ou revenez plus tard.',
                                  textAlign: TextAlign.center, style: TextStyle(color: AppColors.mutedText)),
                            ],
                          ),
                        ),
                      );
                    }

                    return SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      sliver: SliverList.separated(
                        itemCount: products.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 14),
                        itemBuilder: (context, index) => _ProductCardImproved(product: products[index]),
                      ),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  String _getRegionLabel() {
    if (_selectedRegion == null || _selectedRegion == 'Tous') return 'Région';
    return _selectedRegion!;
  }

  void _showCategorySheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: categories.map((cat) {
            return ListTile(
              leading: Icon(Icons.category, color: _selectedCategory == cat ? AppColors.green : null),
              title: Text(cat),
              selected: _selectedCategory == cat,
              onTap: () {
                setState(() => _selectedCategory = cat);
                Navigator.pop(ctx);
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  void _showRegionSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => SizedBox(
        height: 400,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: const Text('Choisir une région',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: tunisianRegions.length,
                itemBuilder: (ctx, index) {
                  final region = tunisianRegions[index];
                  final isSelected = (_selectedRegion == region) ||
                      (_selectedRegion == null && region == 'Tous');
                  return ListTile(
                    leading: Icon(Icons.location_on,
                        color: isSelected ? AppColors.green : null),
                    title: Text(region),
                    selected: isSelected,
                    onTap: () {
                      setState(() {
                        _selectedRegion = region == 'Tous' ? null : region;
                      });
                      Navigator.pop(ctx);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterBadge extends StatelessWidget {
  const _FilterBadge({
    required this.icon,
    required this.label,
    required this.onTap,
    this.active = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        decoration: BoxDecoration(
          color: active ? AppColors.green.withOpacity(0.1) : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: active ? AppColors.green : Colors.grey.shade300,
            width: active ? 1.2 : 1,
          ),
          boxShadow: active
              ? null
              : [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: active ? AppColors.green : AppColors.mutedText),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: active ? AppColors.green : AppColors.mutedText,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (active) ...[
              const SizedBox(width: 6),
              Icon(Icons.check_circle, size: 14, color: AppColors.green),
            ],
          ],
        ),
      ),
    );
  }
}

class _ProductCardImproved extends StatelessWidget {
  const _ProductCardImproved({required this.product});
  final ProductModel product;

  int _extractMaxQuantity(String quantityStr) {
    if (quantityStr.isEmpty) return 1;
    final match = RegExp(r'^(\d+)').firstMatch(quantityStr.trim());
    if (match != null) {
      return int.tryParse(match.group(1)!) ?? 1;
    }
    return 1;
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final isOwner = user != null && user.uid == product.ownerId;

    return Material(
      elevation: 2,
      shadowColor: Colors.black.withOpacity(0.05),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => _openDetails(context),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: (product.imageUrl != null && product.imageUrl!.isNotEmpty)
                      ? Image.network(
                    product.imageUrl!,
                    width: 110,
                    height: 110,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 110,
                      height: 110,
                      color: AppColors.softGreen,
                      child: const Icon(Icons.eco, color: AppColors.green, size: 40),
                    ),
                  )
                      : Image.asset(
                    product.imagePath,
                    width: 110,
                    height: 110,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 110,
                      height: 110,
                      color: AppColors.softGreen,
                      child: const Icon(Icons.eco, color: AppColors.green, size: 40),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(product.title,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.text)),
                      const SizedBox(height: 4),
                      Text(product.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: AppColors.mutedText, fontSize: 12)),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.softGreen.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text('${product.quantity} · ${product.unitPrice} · ${product.location}',
                            style: const TextStyle(color: AppColors.green, fontSize: 11, fontWeight: FontWeight.w600)),
                      ),
                      const SizedBox(height: 10),
                      if (isOwner)
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.orange,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 8),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                icon: const Icon(Icons.edit, size: 16),
                                label: const Text("Modifier"),
                                onPressed: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => EditProductPage(product: product),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 8),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                icon: const Icon(Icons.delete, size: 16),
                                label: const Text("Supprimer"),
                                onPressed: () => _confirmDelete(context),
                              ),
                            ),
                          ],
                        )
                      else
                        SizedBox(
                          height: 36,
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () {
                              final maxQty = _extractMaxQuantity(product.quantity);
                              print("DEBUG: maxQty = $maxQty for product ${product.title}");
                              final cartProvider = Provider.of<CartProvider>(context, listen: false);
                              cartProvider.addItem(
                                CartItem(
                                  id: product.id,
                                  title: product.title,
                                  imagePath: product.imagePath,
                                  description: product.description,
                                  unitPrice: product.unitPrice,
                                  maxQuantity: maxQty,
                                ),
                              );
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Ajouté au panier'),
                                  backgroundColor: AppColors.green,
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.green,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                            ),
                            icon: const Icon(Icons.add_shopping_cart, size: 16),
                            label: const Text('Ajouter au panier'),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openDetails(BuildContext context) {
    final item = agri.CatalogItem(
      id: product.id,
      title: product.title,
      imagePath: product.imagePath,
      imageUrl: product.imageUrl,
      description: product.description,
      price: product.unitPrice,
      quantity: product.quantity,
      location: product.location,
    );
    Navigator.push(context, MaterialPageRoute(builder: (_) => TechnicalSheetPage(item: item)));
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Supprimer le produit"),
        content: const Text("Cette action est irréversible. Confirmer ?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Annuler")),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                await FirebaseFirestore.instance.collection(BackendCollections.products).doc(product.id).delete();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Produit supprimé"), backgroundColor: AppColors.green),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Erreur: $e"), backgroundColor: Colors.red));
                }
              }
            },
            child: const Text("Supprimer", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

class YosserSearchFieldImproved extends StatefulWidget {
  const YosserSearchFieldImproved({super.key, this.onChanged, required this.hint});
  final ValueChanged<String>? onChanged;
  final String hint;

  @override
  State<YosserSearchFieldImproved> createState() => _YosserSearchFieldImprovedState();
}

class _YosserSearchFieldImprovedState extends State<YosserSearchFieldImproved> {
  final TextEditingController _controller = TextEditingController();
  bool _hasFocus = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(40),
        boxShadow: [
          BoxShadow(
            color: _hasFocus ? AppColors.green.withOpacity(0.15) : Colors.black.withOpacity(0.03),
            blurRadius: _hasFocus ? 12 : 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: TextField(
        controller: _controller,
        onTap: () => setState(() => _hasFocus = true),
        onTapOutside: (_) => setState(() => _hasFocus = false),
        onChanged: widget.onChanged,
        decoration: InputDecoration(
          hintText: widget.hint.isNotEmpty ? widget.hint : 'Rechercher un produit...',
          hintStyle: const TextStyle(color: AppColors.mutedText, fontSize: 14),
          prefixIcon: Icon(Icons.search_rounded, color: _hasFocus ? AppColors.green : AppColors.mutedText),
          suffixIcon: _controller.text.isNotEmpty
              ? IconButton(
            icon: const Icon(Icons.clear, size: 18),
            onPressed: () {
              _controller.clear();
              widget.onChanged?.call('');
              setState(() {});
            },
          )
              : null,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(40), borderSide: BorderSide.none),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    );
  }
}