import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:yosser/features/payment/payment_page.dart';

import '../../core/theme/app_theme.dart';
import '../../shared/widgets/leaf_backdrop.dart';
import '../../shared/widgets/yosser_ui.dart';
import '../cart/provider/cart_provider.dart';

class InvoicePage extends StatelessWidget {
  const InvoicePage({super.key});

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
                  title: 'Facture',
                  onBack: () => Navigator.of(context).pop(),
                ),
              ),
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(24, 22, 24, 28),
                  child: _InvoiceContent(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InvoiceContent extends StatelessWidget {
  const _InvoiceContent();

  @override
  Widget build(BuildContext context) {
    final cartProvider = Provider.of<CartProvider>(context);
    final items = cartProvider.items;
    final total = cartProvider.totalPrice;

    if (items.isEmpty) {
      return YosserCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Icon(Icons.shopping_cart_outlined, size: 60, color: AppColors.mutedText),
            const SizedBox(height: 16),
            const Text('Votre panier est vide'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Retour au catalogue'),
            ),
          ],
        ),
      );
    }

    return YosserCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Récapitulatif de votre commande',
            style: TextStyle(color: AppColors.text, fontSize: 18, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 14),
          ...items.map((item) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    item.title,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                Text('${item.quantity} × ${item.unitPrice}'),
              ],
            ),
          )),
          const Divider(),
          const SizedBox(height: 8),
          _InvoiceRow(label: 'Sous-total', value: '${total.toStringAsFixed(2)} DT'),
          _InvoiceRow(label: 'TVA (18%)', value: '${(total * 0.18).toStringAsFixed(2)} DT'),
          _InvoiceRow(label: 'Total facture', value: '${(total * 1.18).toStringAsFixed(2)} DT', strong: true),
          const SizedBox(height: 22),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PaymentPage()),
              );
            },
            icon: const Icon(Icons.payment, size: 17),
            label: const Text('Payer maintenant'),
          ),
        ],
      ),
    );
  }
}

class _InvoiceRow extends StatelessWidget {
  const _InvoiceRow({
    required this.label,
    required this.value,
    this.strong = false,
  });

  final String label;
  final String value;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 44),
      padding: const EdgeInsets.symmetric(horizontal: 2),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFE8E8E8))),
      ),
      child: Row(
        children: [
          Text(
            label,
            style: TextStyle(
              color: AppColors.green,
              fontSize: 13,
              fontWeight: strong ? FontWeight.w900 : FontWeight.w800,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: TextStyle(
              color: strong ? AppColors.text : AppColors.mutedText,
              fontSize: 13,
              fontWeight: strong ? FontWeight.w900 : FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}