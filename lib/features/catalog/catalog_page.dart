import 'package:flutter/material.dart';
import 'package:yosser/shared/widgets/yosser_ui.dart';
import 'package:yosser/core/theme/app_theme.dart';
import 'package:yosser/data/agri_content.dart';
import 'package:yosser/shared/widgets/leaf_backdrop.dart';
import 'catalog_list_page.dart';
import 'services_page.dart';

class CatalogPage extends StatelessWidget {
  const CatalogPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: LeafBackdrop(
        child: CustomScrollView(
          slivers: [
            const SliverToBoxAdapter(
              child: CatalogHeader(
                title: 'Catégories',
                showBack: false,
              ),
            ),
            SliverList.separated(
              itemCount: catalogSections.length,
              separatorBuilder: (context, index) =>
                  const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final section = catalogSections[index];
                return Padding(
                  padding: EdgeInsets.fromLTRB(
                    14,
                    index == 0 ? 10 : 0,
                    14,
                    index == catalogSections.length - 1 ? 22 : 0,
                  ),
                  child: _CatalogSectionCard(
                    section: section,
                    onTap: () => _openSection(context, section),
                  ),
                );
              },
            ),
            const SliverToBoxAdapter(child: BottomNavSpacer()),
          ],
        ),
      ),
    );
  }

  void _openSection(BuildContext context, CatalogSection section) {
    final page = switch (section.kind) {
      CatalogKind.goods => const CatalogListPage(),
      CatalogKind.inputs => const CatalogListPage(),
      CatalogKind.services => const ServicesPage(),
    };

    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }
}

class CatalogHeader extends StatelessWidget {
  const CatalogHeader({super.key, required this.title, this.onBack, this.showBack = true});

  final String title;
  final VoidCallback? onBack;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    return YosserTopBar(
      title: title,
      onBack: onBack,
      showBack: showBack,
      trailing: const YosserCartButton(),
    );
  }
}

class _CatalogSectionCard extends StatelessWidget {
  const _CatalogSectionCard({required this.section, required this.onTap});

  final CatalogSection section;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Container(
        height: 170,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFE9E9E9)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(7),
              child: Image.asset(
                section.imagePath,
                width: 120,
                height: 150,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    section.title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppColors.orange,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    section.description,
                    maxLines: 8,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontSize: 12,
                      height: 1.16,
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
