import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../shared/widgets/leaf_backdrop.dart';
import '../../shared/widgets/yosser_ui.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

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
                  title: 'À PROPOS',
                  onBack: () => Navigator.of(context).maybePop(),
                ),
              ),
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(18, 18, 18, 28),
                  child: _AboutContent(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AboutContent extends StatelessWidget {
  const _AboutContent();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        YosserCard(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(
                  color: AppColors.softGreen,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.eco, color: AppColors.green, size: 34),
              ),
              const SizedBox(height: 16),
              const Text(
                'Yosser Agri',
                style: TextStyle(
                  color: AppColors.green,
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Une application agricole pour connecter agriculteurs, acheteurs et experts. Firebase Auth et Firestore sont préparés, avec un mode démo tant que la configuration officielle n’est pas activée.',
                style: TextStyle(
                  color: AppColors.mutedText,
                  fontSize: 13,
                  height: 1.45,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const _InfoTile(
          icon: Icons.layers_outlined,
          title: 'Organisation',
          text:
              'Chaque grande partie de l’app est rangée dans son dossier feature.',
        ),
        const _InfoTile(
          icon: Icons.design_services_outlined,
          title: 'Design',
          text:
              'Les composants communs sont dans shared/widgets pour éviter la répétition.',
        ),
        const _InfoTile(
          icon: Icons.cloud_off_outlined,
          title: 'Backend',
          text:
              'Aucun Firebase pour le moment : toutes les données sont statiques.',
        ),
      ],
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.title,
    required this.text,
  });

  final IconData icon;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: YosserCard(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: AppColors.softGreen,
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(icon, color: AppColors.green, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    text,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontSize: 11,
                      height: 1.25,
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
