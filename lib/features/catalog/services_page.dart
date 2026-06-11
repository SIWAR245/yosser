import 'package:flutter/material.dart';
import 'package:yosser/features/catalog/catalog_list_page.dart';

import '../../core/theme/app_theme.dart';
import 'package:yosser/data/agri_content.dart';
import '../../shared/widgets/leaf_backdrop.dart';
import '../../shared/widgets/yosser_ui.dart';
import 'catalog_page.dart';
import 'service_providers_page.dart';

class ServicesPage extends StatelessWidget {
  const ServicesPage({super.key});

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
                  title: 'Services',
                  onBack: () => Navigator.of(context).pop(),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Text(
                    'Découvrez nos experts et professionnels pour accompagner '
                        'vos projets agricoles, du diagnostic terrain aux études techniques.',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.mutedText,
                      height: 1.4,
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(child: const SizedBox(height: 4)),
              SliverList.separated(
                itemCount: serviceSections.length,
                separatorBuilder: (context, index) => const SizedBox(height: 14),
                itemBuilder: (context, index) {
                  final section = serviceSections[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: _ServiceSectionCard(
                      section: section,
                      onTap: () {
                        final roles = ['Ingénieur', 'Bureau d’étude', 'Agronome'];
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => ServiceProvidersPage(
                              title: section.title,
                              role: roles[index],
                            ),
                          ),
                        );
                      },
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
}

class _ServiceSectionCard extends StatelessWidget {
  const _ServiceSectionCard({required this.section, required this.onTap});

  final CatalogSection section;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: YosserCard(
        padding: const EdgeInsets.all(10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.asset(
                section.imagePath,
                width: 118,
                height: 122,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  width: 118,
                  height: 122,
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
                  Text(
                    section.title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppColors.text,
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    section.description,
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, color: AppColors.mutedText),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Voir plus',
                    style: TextStyle(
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