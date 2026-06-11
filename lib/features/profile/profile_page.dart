import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../core/backend/backend_collections.dart';
import '../../core/navigation/app_routes.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/leaf_backdrop.dart';
import '../../shared/widgets/yosser_ui.dart';
import '../auth/data/auth_service.dart';
import '../catalog/catalog_list_page.dart';
import '../favorites/favorites_page.dart';
import 'edit_profile_page.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return SafeArea(
      bottom: false,
      child: LeafBackdrop(
        child: user == null
            ? const Center(child: CircularProgressIndicator())
            : StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                stream: FirebaseFirestore.instance
                    .collection(BackendCollections.users)
                    .doc(user.uid)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final userData = snapshot.data?.data() ?? {};

            return CustomScrollView(
              slivers: [
                const SliverToBoxAdapter(
                  child: YosserTopBar(
                    title: 'Mon Profile',
                    showBack: false,
                    trailing: YosserCartButton(),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
                    child: _ProfileContent(userData: userData),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ProfileContent extends StatelessWidget {
  const _ProfileContent({required this.userData});
  final Map<String, dynamic> userData;

  Future<void> _logout(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Déconnexion'),
        content: const Text(
          'Êtes-vous sûr de vouloir vous déconnecter ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(
              foregroundColor: Colors.red,
            ),
            child: const Text('Se déconnecter'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      final authService = AuthService();
      await authService.signOut();
      
      if (!context.mounted) return;
      
      // On force le retour à la racine pour que le StreamBuilder de App traite l'état
      Navigator.of(context, rootNavigator: true).pushNamedAndRemoveUntil(
        AppRoutes.login,
        (route) => false,
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur : $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final name = userData['name'];
    final region = userData['region'] ;
    final city = userData['city'];
    final role = userData['role'];

    final location = city.isNotEmpty ? '$city, $region' : region;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        YosserCard(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              const CircleAvatar(
                radius: 32,
                backgroundImage: AssetImage('assets/images/avatar.jpg'),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$role · $location',
                      style: const TextStyle(
                        color: AppColors.mutedText,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.edit_note, color: AppColors.green),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => EditProfilePage(userData: userData)),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 2.55,
          children: [
            _QuickAction(
              icon: Icons.inventory_2_outlined,
              label: 'Mes Produits',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CatalogListPage(showOnlyMyProducts: true)),
              ),
            ),
            _QuickAction(
              icon: Icons.favorite,
              label: 'Favoris',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const FavoritesPage()),
              ),
            ),
            _QuickAction(
              icon: Icons.info,
              label: 'Informations',
              onTap: () => Navigator.of(context).pushNamed(AppRoutes.about),
            ),
            _QuickAction(
              icon: Icons.history,
              label: 'Historique',
              onTap: () {},
            ),
          ],
        ),
        const SizedBox(height: 20),
        const _SettingsTile(
          icon: Icons.settings,
          label: 'Paramètres générales',
          trailing: Icons.expand_circle_down,
        ),
        const _SettingsTile(icon: Icons.dark_mode, label: 'Mode sombre'),
        const _SettingsTile(icon: Icons.key, label: 'Confidentialité'),
        const _SettingsTile(icon: Icons.help, label: 'Aide'),
        const SizedBox(height: 18),
        ElevatedButton.icon(
          onPressed: () => _logout(context),
          icon: const Icon(Icons.logout),
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.green),
          label: const Text('Déconnexion'),
        ),
        const BottomNavSpacer(),
      ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(15),
      onTap: onTap,
      child: YosserCard(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        borderRadius: 15,
        child: Row(
          children: [
            Icon(icon, color: AppColors.green, size: 19),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.green,
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.label,
    this.trailing = Icons.chevron_right,
  });

  final IconData icon;
  final String label;
  final IconData trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: YosserCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        borderRadius: 14,
        child: Row(
          children: [
            Icon(icon, color: AppColors.green, size: 19),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  color: AppColors.green,
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            Icon(trailing, color: AppColors.green, size: 18),
          ],
        ),
      ),
    );
  }
}