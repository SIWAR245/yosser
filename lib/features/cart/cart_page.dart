// lib/features/cart/cart_page.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:yosser/features/cart/data/cart_item.dart';
import 'package:yosser/features/cart/provider/cart_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/leaf_backdrop.dart';
import '../../shared/widgets/yosser_ui.dart';
import 'invoice_page.dart';

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context) {
    // This listens to the provider and rebuilds when items change
    final cartProvider = Provider.of<CartProvider>(context);
    final items = cartProvider.items;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: LeafBackdrop(
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: YosserTopBar(title: 'Panier', showBack: false),
              ),
              if (items.isEmpty)
                const SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.shopping_cart_outlined, size: 80, color: AppColors.green),
                        SizedBox(height: 16),
                        Text('Votre panier est vide', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        SizedBox(height: 8),
                        Text('Ajoutez des produits depuis le catalogue', style: TextStyle(color: AppColors.mutedText)),
                      ],
                    ),
                  ),
                )
              else
                SliverList.separated(
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 14),
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: _CartCard(item: item),
                    );
                  },
                ),
              if (items.isNotEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Divider(color: Colors.grey.shade300),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Total :', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                              Text('${cartProvider.totalPrice.toStringAsFixed(2)} DT',
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        ElevatedButton.icon(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const InvoicePage()),
                          ),
                          icon: const Icon(Icons.receipt),
                          label: const Text('Passer la commande'),
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(double.infinity, 48),
                            backgroundColor: AppColors.green,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CartCard extends StatelessWidget {
  const _CartCard({required this.item});

  final CartItem item;

  @override
  Widget build(BuildContext context) {
    final cartProvider = Provider.of<CartProvider>(context, listen: false);
    return YosserCard(
      padding: const EdgeInsets.all(10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Image.asset(
              item.imagePath,
              width: 110,
              height: 110,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                width: 110,
                height: 110,
                color: AppColors.softGreen,
                child: const Icon(Icons.shopping_cart, color: AppColors.green, size: 40),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14),
                ),
                const SizedBox(height: 4),
                Text(
                  item.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, color: AppColors.mutedText),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text('${item.unitPrice}', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.green)),
                    const Spacer(),
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.remove, size: 18),
                          onPressed: () {
                            if (item.quantity > 1) {
                              cartProvider.updateQuantity(item.id, item.quantity - 1);
                            }
                          },
                        ),
                        Text(item.quantity.toString(), style: const TextStyle(fontWeight: FontWeight.bold)),
                        IconButton(
                          icon: const Icon(Icons.add, size: 18),
                          onPressed: () {
                            if (item.quantity < item.maxQuantity) {
                              cartProvider.updateQuantity(item.id, item.quantity + 1);
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Quantité maximale : ${item.maxQuantity}'), backgroundColor: Colors.orange),
                              );
                            }
                          },
                        ),
                      ],
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, size: 20, color: Colors.red),
                      onPressed: () => cartProvider.removeItem(item.id),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text('max: ${item.maxQuantity}', style: const TextStyle(fontSize: 10, color: AppColors.mutedText)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}