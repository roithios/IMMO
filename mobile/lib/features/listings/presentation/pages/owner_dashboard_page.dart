import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../auth/data/auth_repository.dart';
import '../../data/listing_repository.dart';
import '../../domain/listing.dart';
import 'home_page.dart';
import 'publish_listing_page.dart';

final ownerListingsProvider = FutureProvider.autoDispose<List<Listing>>((
  ref,
) async {
  final response = await ref
      .watch(dioProvider)
      .get('/owner/listings', queryParameters: {'sort': 'updatedAt,desc'});
  return (response.data['content'] as List)
      .map((e) => Listing.fromJson(e))
      .toList();
});

class OwnerDashboardPage extends ConsumerWidget {
  const OwnerDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(ownerListingsProvider);
    final profile = ref.watch(ownerProfileProvider).valueOrNull;
    final items = data.valueOrNull ?? const <Listing>[];
    final available = items.where((e) => e.status == 'DISPONIBLE').length;
    final rented = items.where((e) => e.status == 'LOUE').length;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Row(
          children: [
            Image(
              image: AssetImage('assets/branding/immo_togo_logo.png'),
              width: 30,
              height: 30,
              filterQuality: FilterQuality.high,
            ),
            SizedBox(width: 8),
            Text('Immo Togo'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Se déconnecter',
            onPressed: () => _logout(context, ref),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppTheme.navy,
        foregroundColor: Colors.white,
        shape: const CircleBorder(),
        onPressed: () => _openEditor(context, ref),
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: 3,
        onDestinationSelected: (index) {
          if (index != 3) {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => const HomePage()),
              (_) => false,
            );
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.new_releases_outlined),
            label: 'Nouveautés',
          ),
          NavigationDestination(icon: Icon(Icons.search), label: 'Recherche'),
          NavigationDestination(
            icon: Icon(Icons.favorite_border),
            label: 'Favoris',
          ),
          NavigationDestination(icon: Icon(Icons.person), label: 'Profil'),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(ownerListingsProvider.future),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 88),
          children: [
            _ProfileCard(
              name:
                  profile?.name ??
                  (items.isNotEmpty ? items.first.ownerName : 'Propriétaire'),
              phone: profile?.phone ?? 'Compte vérifié',
              announcements: items.length,
              rented: rented,
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Mes annonces',
                    style: TextStyle(
                      color: AppTheme.navy,
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: AppTheme.border),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: IconButton(
                    onPressed: () => ref.invalidate(ownerListingsProvider),
                    icon: const Icon(Icons.filter_list, size: 19),
                    tooltip: 'Actualiser',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            data.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(40),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (_, _) => _DashboardError(
                onRetry: () => ref.invalidate(ownerListingsProvider),
              ),
              data: (listings) => listings.isEmpty
                  ? _EmptyDashboard(onPublish: () => _openEditor(context, ref))
                  : Column(
                      children: [
                        ...listings.map(
                          (listing) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _OwnerListingCard(listing: listing),
                          ),
                        ),
                        if (available == 0 && rented > 0)
                          const Text(
                            'Toutes vos annonces sont actuellement louées.',
                            style: TextStyle(color: AppTheme.textMuted),
                          ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openEditor(BuildContext context, WidgetRef ref) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const PublishListingPage()),
    );
    ref.invalidate(ownerListingsProvider);
  }

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    await ref.read(authRepositoryProvider).logout();
    ref.invalidate(ownerProfileProvider);
    if (context.mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const HomePage()),
        (_) => false,
      );
    }
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({
    required this.name,
    required this.phone,
    required this.announcements,
    required this.rented,
  });
  final String name;
  final String phone;
  final int announcements;
  final int rented;
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(15),
      child: Row(
        children: [
          Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppTheme.blueTint,
              border: Border.all(color: AppTheme.navy, width: 2),
            ),
            child: const Icon(Icons.person, size: 34, color: AppTheme.navy),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppTheme.navy,
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 2),
                const Row(
                  children: [
                    Icon(Icons.verified, size: 14, color: AppTheme.emerald),
                    SizedBox(width: 4),
                    Text(
                      'Propriétaire vérifié',
                      style: TextStyle(fontSize: 11, color: AppTheme.textMuted),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _Stat(
                      value: '$announcements',
                      label: 'Annonces',
                      color: AppTheme.blueTint,
                    ),
                    const SizedBox(width: 7),
                    _Stat(
                      value: '$rented',
                      label: 'Loués',
                      color: const Color(0xFFA8F29E),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label, required this.color});
  final String value;
  final String label;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 6),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(6),
    ),
    child: Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: AppTheme.navy,
            fontWeight: FontWeight.w900,
          ),
        ),
        Text(label, style: const TextStyle(color: AppTheme.navy, fontSize: 9)),
      ],
    ),
  );
}

class _OwnerListingCard extends ConsumerWidget {
  const _OwnerListingCard({required this.listing});
  final Listing listing;
  bool get available => listing.status == 'DISPONIBLE';

  @override
  Widget build(BuildContext context, WidgetRef ref) => Card(
    clipBehavior: Clip.antiAlias,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 170,
          width: double.infinity,
          child: Stack(
            fit: StackFit.expand,
            children: [
              listing.photos.isEmpty
                  ? const ColoredBox(
                      color: Color(0xFFE9EDF2),
                      child: Icon(Icons.home_work_outlined, size: 46),
                    )
                  : CachedNetworkImage(
                      imageUrl: listing.photos.first,
                      fit: BoxFit.cover,
                      memCacheWidth: 900,
                      errorWidget: (_, _, _) =>
                          const Icon(Icons.broken_image_outlined),
                    ),
              Positioned(
                right: 9,
                top: 9,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: available
                        ? AppTheme.emeraldDark
                        : AppTheme.textMuted,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Text(
                    available ? 'Disponible' : 'Loué',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(13, 11, 13, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      listing.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppTheme.navy,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Text(
                    '${fcfa(listing.monthlyPrice)}/mois',
                    style: const TextStyle(
                      color: AppTheme.navy,
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              Row(
                children: [
                  const Icon(
                    Icons.location_on_outlined,
                    size: 14,
                    color: AppTheme.textMuted,
                  ),
                  Expanded(
                    child: Text(
                      '${listing.neighborhood}, ${listing.city}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppTheme.textMuted,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 11),
              const Divider(height: 1),
              const SizedBox(height: 8),
              Row(
                children: [
                  Switch.adaptive(
                    value: available,
                    activeTrackColor: AppTheme.emerald,
                    onChanged: (_) => _toggle(ref, context),
                  ),
                  Text(
                    available ? 'Statut actif' : 'Marqué loué',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppTheme.textMuted,
                    ),
                  ),
                  const Spacer(),
                  OutlinedButton(
                    onPressed: () => _edit(context, ref),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 38),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                    ),
                    child: const Text('Modifier'),
                  ),
                  const SizedBox(width: 7),
                  IconButton.outlined(
                    onPressed: () => _delete(context, ref),
                    icon: const Icon(
                      Icons.delete_outline,
                      color: Colors.redAccent,
                      size: 19,
                    ),
                    tooltip: 'Supprimer',
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Future<void> _toggle(WidgetRef ref, BuildContext context) async {
    try {
      await ref
          .read(dioProvider)
          .patch(
            '/owner/listings/${listing.id}/status',
            data: {'status': available ? 'LOUE' : 'DISPONIBLE'},
          );
      ref.invalidate(ownerListingsProvider);
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Changement de statut impossible.')),
        );
      }
    }
  }

  Future<void> _edit(BuildContext context, WidgetRef ref) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => PublishListingPage(listing: listing)),
    );
    ref.invalidate(ownerListingsProvider);
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final confirmed =
        await showDialog<bool>(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text('Supprimer cette annonce ?'),
            content: const Text('Cette action est définitive.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Annuler'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Supprimer'),
              ),
            ],
          ),
        ) ??
        false;
    if (!confirmed) return;
    try {
      await ref.read(dioProvider).delete('/owner/listings/${listing.id}');
      ref.invalidate(ownerListingsProvider);
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Suppression impossible.')),
        );
      }
    }
  }
}

class _EmptyDashboard extends StatelessWidget {
  const _EmptyDashboard({required this.onPublish});
  final VoidCallback onPublish;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 45),
    child: Column(
      children: [
        const Icon(
          Icons.add_home_work_outlined,
          size: 55,
          color: AppTheme.textMuted,
        ),
        const SizedBox(height: 12),
        const Text('Publiez votre premier logement.'),
        const SizedBox(height: 14),
        FilledButton.icon(
          onPressed: onPublish,
          icon: const Icon(Icons.add),
          label: const Text('Créer une annonce'),
        ),
      ],
    ),
  );
}

class _DashboardError extends StatelessWidget {
  const _DashboardError({required this.onRetry});
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) => Center(
    child: TextButton(
      onPressed: onRetry,
      child: const Text('Impossible de charger — Réessayer'),
    ),
  );
}
