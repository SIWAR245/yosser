import 'package:flutter/material.dart';
import 'package:yosser/shared/widgets/leaf_backdrop.dart';
import 'package:yosser/shared/widgets/yosser_ui.dart';
import 'package:yosser/core/theme/app_theme.dart';
import 'data/message_repository.dart';
import 'message_page.dart';

class ContactsPage extends StatelessWidget {
  const ContactsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final repository = MessageRepository();

    return SafeArea(
      bottom: false,
      child: LeafBackdrop(
        child: CustomScrollView(
          slivers: [
            const SliverToBoxAdapter(
              child: YosserTopBar(
                title: 'Contacts',
                showBack: false,
                trailing: YosserCartButton(),
              ),
            ),
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(16, 14, 16, 0),
                child: YosserSearchField(hint: 'Rechercher un contact'),
              ),
            ),
            StreamBuilder<List<Map<String, dynamic>>>(
              stream: repository.watchContacts(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const SliverFillRemaining(
                    child: Center(child: CircularProgressIndicator()),
                  );
                }

                final contacts = snapshot.data ?? [];

                if (contacts.isEmpty) {
                  return const SliverFillRemaining(
                    child: Center(child: Text('Aucun utilisateur trouvé')),
                  );
                }

                return SliverPadding(
                  padding: const EdgeInsets.only(bottom: 28),
                  sliver: SliverList.separated(
                    itemCount: contacts.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 14),
                    itemBuilder: (context, index) {
                      final contact = contacts[index];
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: _ContactCard(contact: contact),
                      );
                    },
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
}

class _ContactCard extends StatelessWidget {
  const _ContactCard({required this.contact});

  final Map<String, dynamic> contact;

  @override
  Widget build(BuildContext context) {
    final name = contact['name'] ?? 'Utilisateur';
    final role = contact['role'] ?? 'Membre';
    final imagePath = contact['imagePath'] ?? 'assets/images/placeholder.png';
    final id = contact['id'];

    return YosserCard(
      padding: const EdgeInsets.all(10),
      borderRadius: 16,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(13),
            child: (imagePath.startsWith('assets/'))
                ? Image.asset(
                    imagePath,
                    width: 92,
                    height: 104,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => _buildPlaceholder(),
                  )
                : Image.network(
                    imagePath,
                    width: 92,
                    height: 104,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => _buildPlaceholder(),
                  ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          name,
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.w900),
                        ),
                      ),
                      const _StatusDot(label: 'En ligne'),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    role,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontSize: 11,
                          height: 1.15,
                        ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: YosserMiniButton(
                          icon: Icons.near_me_outlined,
                          label: 'Message',
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => MessagePage(
                                name: name,
                                imagePath: imagePath,
                                otherUserId: id,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: YosserMiniButton(
                          icon: Icons.article_outlined,
                          label: 'Consultation',
                          filled: false,
                          onTap: () {},
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      width: 92,
      height: 104,
      color: AppColors.softGreen,
      child: const Icon(Icons.person, color: AppColors.green),
    );
  }
}

class _StatusDot extends StatelessWidget {
  const _StatusDot({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: const BoxDecoration(
            color: AppColors.green,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            color: AppColors.green,
            fontSize: 10,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
