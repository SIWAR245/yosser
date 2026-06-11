import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:yosser/features/cart/data/cart_item.dart';
import 'package:yosser/features/cart/provider/cart_provider.dart';
import 'package:yosser/features/favorites/provider/favorites_provider.dart';
import 'package:yosser/core/theme/app_theme.dart';
import 'package:yosser/data/agri_content.dart';
import 'package:yosser/shared/widgets/leaf_backdrop.dart';
import 'package:yosser/shared/widgets/yosser_ui.dart';

class TechnicalSheetPage extends StatelessWidget {
  const TechnicalSheetPage({super.key, required this.item});
  final CatalogItem item;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: LeafBackdrop(
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: YosserTopBar(
                  title: 'Fiche Technique',
                  onBack: () => Navigator.of(context).maybePop(),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                  child: _TechnicalContent(item: item),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TechnicalContent extends StatefulWidget {
  const _TechnicalContent({required this.item});
  final CatalogItem item;

  @override
  State<_TechnicalContent> createState() => _TechnicalContentState();
}

class _TechnicalContentState extends State<_TechnicalContent> {
  int _quantity = 1;
  late int _maxQuantity;
  late String _unit;

  @override
  void initState() {
    super.initState();
    _extractQuantityAndUnit(widget.item.quantity);
    if (_quantity > _maxQuantity) _quantity = _maxQuantity;
  }

  void _extractQuantityAndUnit(String quantityStr) {
    final trimmed = quantityStr.trim();
    final match = RegExp(r'^(\d+)\s*(.*)$').firstMatch(trimmed);
    if (match != null) {
      _maxQuantity = int.parse(match.group(1)!);
      _unit = match.group(2)!;
    } else {
      _maxQuantity = 1;
      _unit = '';
    }
  }

  void _increment() {
    if (_quantity < _maxQuantity) {
      setState(() => _quantity++);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Quantité maximale disponible : $_maxQuantity $_unit'),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  void _decrement() {
    if (_quantity > 1) setState(() => _quantity--);
  }

  @override
  Widget build(BuildContext context) {
    final cartProvider = Provider.of<CartProvider>(context, listen: false);

    return YosserCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: (widget.item.imageUrl != null && widget.item.imageUrl!.isNotEmpty)
                ? Image.network(
                    widget.item.imageUrl!,
                    height: 180,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      height: 180,
                      width: double.infinity,
                      color: AppColors.softGreen,
                      child: const Icon(Icons.eco, color: AppColors.green, size: 50),
                    ),
                  )
                : Image.asset(
                    widget.item.imagePath,
                    height: 180,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
          ),
          const SizedBox(height: 16),
          Text(
            widget.item.title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 8),
          Text(
            widget.item.description,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 12, height: 1.35),
          ),
          const SizedBox(height: 16),
          const _DetailTitle('Description'),
          Text(
            'Ce produit est vérifié pour l’achat direct. La fiche regroupe les informations utiles pour comparer rapidement les offres et préparer la commande.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 12, height: 1.35),
          ),
          const SizedBox(height: 16),
          const _DetailTitle('Mots clés'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _Tag(label: widget.item.location),
              _Tag(label: widget.item.quantity),
              _Tag(label: widget.item.price),
              const _Tag(label: 'Livraison'),
            ],
          ),
          const SizedBox(height: 20),

          // Sélecteur de quantité avec limite
          Row(
            children: [
              const Text('Quantité :', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
              const SizedBox(width: 12),
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.remove, size: 18),
                      onPressed: _decrement,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        '$_quantity',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add, size: 18),
                      onPressed: _increment,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'max $_maxQuantity $_unit',
                style: const TextStyle(fontSize: 12, color: AppColors.mutedText),
              ),
            ],
          ),
          const SizedBox(height: 20),

          Row(
            children: [
              Expanded(
                child: YosserMiniButton(
                  icon: Icons.shopping_cart_sharp,
                  label: 'Ajouter au panier',
                  onTap: () {
                    cartProvider.addItem(
                      CartItem(
                        id: widget.item.id,
                        title: widget.item.title,
                        imagePath: widget.item.imagePath,
                        imageUrl: widget.item.imageUrl,
                        description: widget.item.description,
                        unitPrice: widget.item.price,
                        maxQuantity: _maxQuantity,
                      ),
                      quantity: _quantity,
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Produit ajouté au panier'),
                        backgroundColor: AppColors.green,
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Consumer<FavoritesProvider>(
                  builder: (context, favProvider, _) {
                    final isFav = favProvider.isFavorite(widget.item.id);
                    return YosserMiniButton(
                      icon: isFav ? Icons.favorite : Icons.favorite_border,
                      label: isFav ? 'Favori' : 'Favoris',
                      filled: isFav,
                      onTap: () {
                        favProvider.toggleFavorite(widget.item);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(isFav ? 'Retiré des favoris' : 'Ajouté aux favoris'),
                            backgroundColor: AppColors.green,
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DetailTitle extends StatelessWidget {
  const _DetailTitle(this.title);
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        title,
        style: const TextStyle(
          color: AppColors.text,
          fontSize: 15,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.softGreen,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: AppColors.green,
          fontSize: 11,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}
