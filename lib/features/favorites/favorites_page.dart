import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:yosser/features/favorites/provider/favorites_provider.dart';
import '../../core/theme/app_theme.dart';
import 'package:yosser/data/agri_content.dart';
import '../../shared/widgets/leaf_backdrop.dart';
import '../../shared/widgets/yosser_ui.dart';
import '../products/technical_sheet_page.dart';

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final favProvider = Provider.of<FavoritesProvider>(context);
    final items = favProvider.items;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: LeafBackdrop(
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: YosserTopBar(
                  title: 'Favories',
                  onBack: () => Navigator.of(context).maybePop(),
                  trailing: const YosserCartButton(),
                ),
              ),
              if (items.isEmpty)
                const SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.favorite_border, size: 80, color: AppColors.green),
                        SizedBox(height: 16),
                        Text('Aucun favori pour le moment', 
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        SizedBox(height: 8),
                        Text('Parcourez le catalogue pour en ajouter', 
                            style: TextStyle(color: AppColors.mutedText)),
                      ],
                    ),
                  ),
                )
              else ...[
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(16, 14, 16, 0),
                    child: YosserSearchField(hint: 'Rechercher dans les favoris'),
                  ),
                ),
                SliverList.separated(
                  itemCount: items.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 14),
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return Padding(
                      padding: EdgeInsets.fromLTRB(
                        16,
                        index == 0 ? 18 : 0,
                        16,
                        index == items.length - 1 ? 28 : 0,
                      ),
                      child: _FavoriteCard(item: item),
                    );
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _FavoriteCard extends StatelessWidget {
  const _FavoriteCard({required this.item});

  final CatalogItem item;

  @override
  Widget build(BuildContext context) {
    final favProvider = Provider.of<FavoritesProvider>(context, listen: false);

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => TechnicalSheetPage(item: item))
      ),
      child: YosserCard(
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: (item.imageUrl != null && item.imageUrl!.isNotEmpty)
                  ? Image.network(
                      item.imageUrl!,
                      width: 96,
                      height: 96,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 96,
                        height: 96,
                        color: AppColors.softGreen,
                        child: const Icon(Icons.eco, color: AppColors.green),
                      ),
                    )
                  : Image.asset(
                      item.imagePath,
                      width: 96,
                      height: 96,
                      fit: BoxFit.cover,
                    ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.title,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w900),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.favorite, color: AppColors.green),
                        onPressed: () => favProvider.toggleFavorite(item),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    item.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 11, height: 1.2),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${item.quantity} · ${item.price} · ${item.location}',
                    style: const TextStyle(
                      color: AppColors.green,
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
