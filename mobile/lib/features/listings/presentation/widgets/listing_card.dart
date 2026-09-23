import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../data/favorites_repository.dart';
import '../../domain/listing.dart';

class ListingCard extends ConsumerWidget {
  const ListingCard({
    super.key,
    required this.listing,
    required this.onTap,
    this.distanceKm,
  });
  final Listing listing;
  final VoidCallback onTap;
  final double? distanceKm;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favorite = ref.watch(favoritesProvider).contains(listing.id);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _ListingImage(
                    url: listing.photos.isEmpty ? null : listing.photos.first,
                  ),
                  Positioned(
                    right: 10,
                    top: 10,
                    child: Material(
                      color: Colors.white,
                      shape: const CircleBorder(),
                      child: IconButton(
                        tooltip: favorite
                            ? 'Retirer des favoris'
                            : 'Ajouter aux favoris',
                        visualDensity: VisualDensity.compact,
                        iconSize: 20,
                        onPressed: () => ref
                            .read(favoritesProvider.notifier)
                            .toggle(listing.id),
                        icon: Icon(
                          favorite ? Icons.favorite : Icons.favorite_border,
                          color: favorite ? Colors.redAccent : AppTheme.navy,
                        ),
                      ),
                    ),
                  ),
                  if (listing.status == 'DISPONIBLE')
                    const Positioned(left: 10, top: 10, child: _StatusBadge()),
                  if (distanceKm != null)
                    Positioned(
                      left: 10,
                      bottom: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          'À ${distanceKm!.toStringAsFixed(1).replaceAll('.', ',')} km',
                          style: const TextStyle(
                            color: AppTheme.navy,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(13, 12, 13, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          listing.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppTheme.navy,
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        fcfa(listing.monthlyPrice),
                        style: const TextStyle(
                          color: AppTheme.navy,
                          fontWeight: FontWeight.w900,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 15,
                        color: AppTheme.textMuted,
                      ),
                      const SizedBox(width: 3),
                      Expanded(
                        child: Text(
                          '${listing.neighborhood}, ${listing.city}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppTheme.textMuted,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      const Text(
                        '/mois',
                        style: TextStyle(
                          color: AppTheme.textMuted,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      if (listing.propertyType == 'CHAMBRE_SALON' &&
                          listing.bedroomCount != null)
                        _AmenityMini(
                          icon: Icons.bed_outlined,
                          label:
                              '${listing.bedroomCount} chambre${listing.bedroomCount! > 1 ? 's' : ''} + salon',
                        ),
                      _AmenityMini(
                        icon: Icons.bolt,
                        label: _shortElectricity(listing.electricityType),
                      ),
                      _AmenityMini(
                        icon: Icons.water_drop_outlined,
                        label: _shortWater(listing.waterType),
                      ),
                      if (listing.garage)
                        const _AmenityMini(
                          icon: Icons.garage_outlined,
                          label: 'Garage',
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

  String _shortElectricity(String value) =>
      value == 'CASHPOWER_PERSONNEL' ? 'Cashpower' : 'Électricité';
  String _shortWater(String value) =>
      value.startsWith('TDE') ? 'TdE' : enumLabel(value);
}

class _ListingImage extends StatelessWidget {
  const _ListingImage({this.url});
  final String? url;
  @override
  Widget build(BuildContext context) {
    if (url == null) return const _ImageFallback();
    return CachedNetworkImage(
      imageUrl: url!,
      fit: BoxFit.cover,
      memCacheWidth: 900,
      fadeInDuration: const Duration(milliseconds: 180),
      placeholder: (_, _) => const ColoredBox(
        color: Color(0xFFE9EDF2),
        child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
      ),
      errorWidget: (_, _, _) => const _ImageFallback(),
    );
  }
}

class _ImageFallback extends StatelessWidget {
  const _ImageFallback();
  @override
  Widget build(BuildContext context) => const ColoredBox(
    color: Color(0xFFE9EDF2),
    child: Center(
      child: Icon(
        Icons.home_work_outlined,
        size: 48,
        color: AppTheme.textMuted,
      ),
    ),
  );
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge();
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: AppTheme.emeraldDark,
      borderRadius: BorderRadius.circular(20),
    ),
    child: const Text(
      'Disponible',
      style: TextStyle(
        color: Colors.white,
        fontSize: 10,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

class _AmenityMini extends StatelessWidget {
  const _AmenityMini({required this.icon, required this.label});
  final IconData icon;
  final String label;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
    decoration: BoxDecoration(
      color: AppTheme.mint,
      borderRadius: BorderRadius.circular(5),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: AppTheme.emeraldDark),
        const SizedBox(width: 3),
        Text(
          label,
          style: const TextStyle(
            color: AppTheme.emeraldDark,
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );
}
