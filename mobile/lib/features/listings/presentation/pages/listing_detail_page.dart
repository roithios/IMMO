import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../data/favorites_repository.dart';
import '../../domain/listing.dart';

class ListingDetailPage extends ConsumerStatefulWidget {
  const ListingDetailPage({super.key, required this.listing});
  final Listing listing;
  @override
  ConsumerState<ListingDetailPage> createState() => _ListingDetailPageState();
}

class _ListingDetailPageState extends ConsumerState<ListingDetailPage> {
  int _photo = 0;
  Listing get listing => widget.listing;

  @override
  Widget build(BuildContext context) {
    final favorite = ref.watch(favoritesProvider).contains(listing.id);
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Détail du logement'),
        actions: [
          IconButton(
            onPressed: _copyShareText,
            icon: const Icon(Icons.share_outlined),
            tooltip: 'Partager',
          ),
          IconButton(
            onPressed: () =>
                ref.read(favoritesProvider.notifier).toggle(listing.id),
            icon: Icon(
              favorite ? Icons.favorite : Icons.favorite_border,
              color: favorite ? Colors.redAccent : AppTheme.navy,
            ),
            tooltip: 'Favori',
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: AppTheme.border)),
          ),
          child: Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _call,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.emeraldDark,
                  ),
                  icon: const Icon(Icons.call, size: 19),
                  label: const Text('Appeler'),
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: FilledButton.icon(
                  onPressed: _whatsapp,
                  icon: const Icon(Icons.chat, size: 19),
                  label: const Text('WhatsApp'),
                ),
              ),
            ],
          ),
        ),
      ),
      body: ListView(
        children: [
          _gallery(),
          Padding(
            padding: const EdgeInsets.fromLTRB(17, 16, 17, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        listing.title,
                        style: const TextStyle(
                          fontSize: 19,
                          height: 1.2,
                          color: AppTheme.navy,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      fcfa(listing.monthlyPrice),
                      style: const TextStyle(
                        color: AppTheme.navy,
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 17,
                      color: AppTheme.textMuted,
                    ),
                    const SizedBox(width: 3),
                    Expanded(
                      child: Text(
                        '${listing.neighborhood}, ${listing.city}',
                        style: const TextStyle(color: AppTheme.textMuted),
                      ),
                    ),
                  ],
                ),
                if (listing.nearbyLandmark?.trim().isNotEmpty == true)
                  Padding(
                    padding: const EdgeInsets.only(top: 5, left: 20),
                    child: Text(
                      listing.nearbyLandmark!,
                      style: const TextStyle(
                        color: AppTheme.textMuted,
                        fontSize: 12,
                      ),
                    ),
                  ),
                if (listing.latitude != null && listing.longitude != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: TextButton.icon(
                      onPressed: _openMap,
                      icon: const Icon(Icons.map_outlined),
                      label: const Text('Ouvrir la position sur la carte'),
                    ),
                  ),
                const SizedBox(height: 17),
                _EntryCard(listing: listing),
                const SizedBox(height: 20),
                const _SectionTitle('Commodités'),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (listing.propertyType == 'CHAMBRE_SALON' &&
                        listing.bedroomCount != null)
                      _Amenity(
                        icon: Icons.bed_outlined,
                        label:
                            '${listing.bedroomCount} chambre${listing.bedroomCount! > 1 ? 's' : ''} + salon',
                      ),
                    _Amenity(
                      icon: Icons.bolt,
                      label: amenityLabel(listing.electricityType),
                    ),
                    _Amenity(
                      icon: Icons.water_drop,
                      label: amenityLabel(listing.waterType),
                    ),
                    _Amenity(
                      icon: Icons.wc,
                      label: amenityLabel(listing.sanitaryType),
                    ),
                    _Amenity(
                      icon: Icons.kitchen_outlined,
                      label: amenityLabel(listing.kitchenType),
                    ),
                    if (listing.garage)
                      const _Amenity(
                        icon: Icons.garage_outlined,
                        label: 'Garage',
                      ),
                    if (listing.caretaker)
                      const _Amenity(
                        icon: Icons.security_outlined,
                        label: 'Gardien',
                      ),
                    if (listing.airConditioning)
                      const _Amenity(
                        icon: Icons.ac_unit,
                        label: 'Climatisation',
                      ),
                    if (listing.wifi)
                      const _Amenity(icon: Icons.wifi, label: 'Wi-Fi'),
                    if (listing.tiledCourtyardOnly)
                      const _Amenity(
                        icon: Icons.grid_view,
                        label: 'Cour carrelée',
                      ),
                  ],
                ),
                const SizedBox(height: 22),
                const _SectionTitle('Description'),
                const SizedBox(height: 8),
                Text(
                  listing.description,
                  style: const TextStyle(
                    color: Color(0xFF344054),
                    height: 1.55,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    color: AppTheme.background,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        backgroundColor: AppTheme.blueTint,
                        child: Icon(Icons.person_outline, color: AppTheme.navy),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            listing.ownerName,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              color: AppTheme.navy,
                            ),
                          ),
                          const Text(
                            'Contact direct propriétaire',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppTheme.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _gallery() => SizedBox(
    height: 275,
    child: Stack(
      children: [
        Positioned.fill(
          child: listing.photos.isEmpty
              ? const ColoredBox(
                  color: Color(0xFFE9EDF2),
                  child: Icon(Icons.home_work_outlined, size: 55),
                )
              : PageView.builder(
                  itemCount: listing.photos.length,
                  onPageChanged: (value) => setState(() => _photo = value),
                  itemBuilder: (_, i) => CachedNetworkImage(
                    imageUrl: listing.photos[i],
                    fit: BoxFit.cover,
                    memCacheWidth: 1200,
                    placeholder: (_, _) =>
                        const ColoredBox(color: Color(0xFFE9EDF2)),
                    errorWidget: (_, _, _) => const ColoredBox(
                      color: Color(0xFFE9EDF2),
                      child: Icon(Icons.broken_image_outlined),
                    ),
                  ),
                ),
        ),
        if (listing.status == 'DISPONIBLE')
          Positioned(
            right: 12,
            top: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
              decoration: BoxDecoration(
                color: AppTheme.emeraldDark,
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Text(
                'Disponible',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 11,
                ),
              ),
            ),
          ),
        if (listing.photos.length > 1)
          Positioned(
            bottom: 10,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                listing.photos.length,
                (i) => AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: i == _photo ? 18 : 6,
                  height: 6,
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  decoration: BoxDecoration(
                    color: i == _photo ? Colors.white : Colors.white60,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );

  Future<void> _launch(Uri uri) async {
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication) &&
        mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Impossible d'ouvrir cette application.")),
      );
    }
  }

  Future<void> _call() => _launch(Uri(scheme: 'tel', path: listing.callPhone));
  Future<void> _openMap() => _launch(
    Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=${listing.latitude},${listing.longitude}',
    ),
  );
  Future<void> _whatsapp() {
    final phone = listing.whatsappPhone.replaceAll(RegExp(r'[^0-9]'), '');
    final message =
        "Bonjour, je vous contacte depuis l'application concernant votre offre '${listing.title}' à ${listing.neighborhood} proposée à ${listing.monthlyPrice} FCFA.";
    return _launch(
      Uri.parse('https://wa.me/$phone?text=${Uri.encodeComponent(message)}'),
    );
  }

  Future<void> _copyShareText() async {
    await Clipboard.setData(
      ClipboardData(
        text:
            '${listing.title} — ${fcfa(listing.monthlyPrice)}, ${listing.neighborhood}. Contact: ${listing.callPhone}',
      ),
    );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Informations de l’annonce copiées.')),
      );
    }
  }
}

class _EntryCard extends StatelessWidget {
  const _EntryCard({required this.listing});
  final Listing listing;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(
      color: AppTheme.blueTint,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: const Color(0xFFD7E4FA)),
    ),
    child: Column(
      children: [
        const Row(
          children: [
            Icon(
              Icons.account_balance_wallet_outlined,
              size: 18,
              color: AppTheme.navy,
            ),
            SizedBox(width: 7),
            Text(
              "Conditions d'entrée",
              style: TextStyle(
                color: AppTheme.navy,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: 13),
        _row('Loyer mensuel', fcfa(listing.monthlyPrice)),
        _row(
          'Caution (${listing.depositMonths} mois)',
          fcfa(listing.monthlyPrice * listing.depositMonths),
        ),
        if (listing.visitFee > 0)
          _row('Frais de visite / dossier', fcfa(listing.visitFee)),
        const Divider(height: 22),
        _row('Total entrée', fcfa(listing.totalEntryAmount), strong: true),
      ],
    ),
  );
  Widget _row(String left, String right, {bool strong = false}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        Expanded(
          child: Text(
            left,
            style: TextStyle(
              fontSize: 12,
              color: AppTheme.navy,
              fontWeight: strong ? FontWeight.w800 : FontWeight.w400,
            ),
          ),
        ),
        Text(
          right,
          style: TextStyle(
            fontSize: strong ? 14 : 12,
            color: AppTheme.navy,
            fontWeight: strong ? FontWeight.w900 : FontWeight.w500,
          ),
        ),
      ],
    ),
  );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Text(
    text,
    style: const TextStyle(
      color: AppTheme.navy,
      fontSize: 16,
      fontWeight: FontWeight.w800,
    ),
  );
}

class _Amenity extends StatelessWidget {
  const _Amenity({required this.icon, required this.label});
  final IconData icon;
  final String label;
  @override
  Widget build(BuildContext context) => Container(
    width: (MediaQuery.sizeOf(context).width - 50) / 2,
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
    decoration: BoxDecoration(
      color: AppTheme.blueTint,
      borderRadius: BorderRadius.circular(7),
    ),
    child: Row(
      children: [
        CircleAvatar(
          radius: 12,
          backgroundColor: AppTheme.mint,
          child: Icon(icon, size: 14, color: AppTheme.emeraldDark),
        ),
        const SizedBox(width: 7),
        Expanded(
          child: Text(
            label,
            maxLines: 2,
            style: const TextStyle(
              color: AppTheme.navy,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );
}
