import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:yosser/core/backend/backend_collections.dart';

import '../../core/theme/app_theme.dart';
import '../../data/agri_content.dart';
import '../../shared/widgets/leaf_backdrop.dart';
import '../../shared/widgets/yosser_ui.dart';
import '../messages/message_page.dart';
import 'catalog_page.dart';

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

class ServiceProvidersPage extends StatefulWidget {
  const ServiceProvidersPage({
    super.key,
    required this.title,
    required this.role,
  });

  final String title;
  final String role;

  @override
  State<ServiceProvidersPage> createState() => _ServiceProvidersPageState();
}

class _ServiceProvidersPageState extends State<ServiceProvidersPage> {
  String _searchQuery = '';
  String? _selectedRegion;
  bool _showOnlyAvailable = false;
  String? _selectedSpeciality;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: LeafBackdrop(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection(BackendCollections.users)
                .where('role', isEqualTo: widget.role)
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final docs = snapshot.data?.docs ?? [];
              final allProviders = docs.map((doc) {
                final data = doc.data() as Map<String, dynamic>;
                return ServiceProvider(
                  id: doc.id,
                  name: data['name'] ?? '',
                  imagePath: data['imagePath'] ?? 'assets/images/placeholder.png',
                  description: data['description'] ?? '',
                  speciality: data['speciality'] ?? '',
                  region: data['region'] ?? '',
                  isAvailable: data['isAvailable'] ?? true,
                );
              }).toList();

              final filteredProviders = _applyFilters(allProviders);
              final specialities = allProviders.map((p) => p.speciality).toSet().toList();

              return CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: CatalogHeader(
                      title: widget.title,
                      onBack: () => Navigator.of(context).pop(),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Container(
                      margin: const EdgeInsets.fromLTRB(14, 12, 14, 0),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.95),
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 16,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          YosserSearchField(
                            hint: 'Rechercher un prestataire...',
                            onChanged: (value) {
                              setState(() => _searchQuery = value.toLowerCase());
                            },
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: _FilterBadge(
                                  icon: Icons.work_outline,
                                  label: _selectedSpeciality ?? 'Spécialité',
                                  active: _selectedSpeciality != null,
                                  onTap: () => _showSpecialitySheet(specialities),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _FilterBadge(
                                  icon: Icons.location_on_outlined,
                                  label: _selectedRegion ?? 'Région',
                                  active: _selectedRegion != null && _selectedRegion != 'Tous',
                                  onTap: () => _showRegionSheet(),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _FilterBadge(
                                  icon: Icons.check_circle_outline,
                                  label: _showOnlyAvailable ? 'Disponible' : 'Tous',
                                  active: _showOnlyAvailable,
                                  onTap: () => setState(() => _showOnlyAvailable = !_showOnlyAvailable),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (filteredProviders.isEmpty)
                    const SliverFillRemaining(
                      child: Center(
                        child: Padding(
                          padding: EdgeInsets.all(24.0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.person_search_outlined, size: 64, color: Colors.grey),
                              const SizedBox(height: 16),
                              Text(
                                'Aucun prestataire trouvé',
                                textAlign: TextAlign.center,
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Inscrivez-vous en tant qu\'expert pour apparaître ici !',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: Colors.grey),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      sliver: SliverList.separated(
                        itemCount: filteredProviders.length,
                        separatorBuilder: (context, index) => const SizedBox(height: 14),
                        itemBuilder: (context, index) {
                          return _ProviderCard(provider: filteredProviders[index]);
                        },
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  List<ServiceProvider> _applyFilters(List<ServiceProvider> providers) {
    return providers.where((p) {
      final matchesSearch = _searchQuery.isEmpty ||
          p.name.toLowerCase().contains(_searchQuery) ||
          p.speciality.toLowerCase().contains(_searchQuery);
      final matchesRegion = _selectedRegion == null ||
          _selectedRegion == 'Tous' ||
          p.region == _selectedRegion;
      final matchesAvailability = !_showOnlyAvailable || p.isAvailable;
      final matchesSpeciality = _selectedSpeciality == null || p.speciality == _selectedSpeciality;
      return matchesSearch && matchesRegion && matchesAvailability && matchesSpeciality;
    }).toList();
  }

  void _showRegionSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(10))),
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

  void _showSpecialitySheet(List<String> specialities) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(10))),
      builder: (ctx) => SizedBox(
        height: 300,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: const Text('Choisir une spécialité',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: specialities.length,
                itemBuilder: (ctx, index) {
                  final speciality = specialities[index];
                  final isSelected = _selectedSpeciality == speciality;
                  return ListTile(
                    leading: Icon(Icons.work, color: isSelected ? AppColors.green : null),
                    title: Text(speciality),
                    selected: isSelected,
                    onTap: () {
                      setState(() {
                        _selectedSpeciality = isSelected ? null : speciality;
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
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: active ? AppColors.green : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: active ? AppColors.green : Colors.grey.shade300,
            width: active ? 1.2 : 1,
          ),
          boxShadow: active
              ? [BoxShadow(color: AppColors.green.withValues(alpha: 0.3), blurRadius: 8, offset: const Offset(0, 2))]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: active ? Colors.white : AppColors.mutedText),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: active ? Colors.white : AppColors.mutedText,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (active) ...[
              const SizedBox(width: 6),
              const Icon(Icons.check_circle, size: 14, color: Colors.white),
            ],
          ],
        ),
      ),
    );
  }
}

class _ProviderCard extends StatelessWidget {
  const _ProviderCard({required this.provider});

  final ServiceProvider provider;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => MessagePage(
              name: provider.name,
              imagePath: provider.imagePath,
              otherUserId: provider.id,
            ),
          ),
        );
      },
      child: YosserCard(
        padding: const EdgeInsets.all(10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: provider.imagePath.startsWith('assets/')
                  ? Image.asset(
                      provider.imagePath,
                      width: 118,
                      height: 122,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => _buildPlaceholder(),
                    )
                  : Image.network(
                      provider.imagePath,
                      width: 118,
                      height: 122,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => _buildPlaceholder(),
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    provider.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 14,
                      color: AppColors.text,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    provider.description,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: AppColors.mutedText, fontSize: 12),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.softGreen.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${provider.speciality} · ${provider.region}',
                      style: const TextStyle(color: AppColors.green, fontSize: 11, fontWeight: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: SizedBox(
                      height: 32,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => MessagePage(
                                name: provider.name,
                                imagePath: provider.imagePath,
                                otherUserId: provider.id,
                              ),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.green,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        icon: const Icon(Icons.message, size: 16),
                        label: const Text('Message', style: TextStyle(fontSize: 12)),
                      ),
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

  Widget _buildPlaceholder() {
    return Container(
      width: 118,
      height: 122,
      color: AppColors.softGreen,
      child: const Icon(Icons.person, color: AppColors.green, size: 40),
    );
  }
}
