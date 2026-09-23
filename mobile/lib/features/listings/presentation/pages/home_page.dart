import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../auth/presentation/login_page.dart';
import '../../data/favorites_repository.dart';
import '../../data/listing_repository.dart';
import '../../domain/listing.dart';
import '../widgets/listing_card.dart';
import 'listing_detail_page.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});
  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  final _search = TextEditingController();
  late final Timer _newsRefreshTimer;
  int _tab = 0;
  String? _category;
  Position? _nearbyPosition;
  double _radiusKm = 5;
  bool _locatingNearby = false;

  @override
  void initState() {
    super.initState();
    _newsRefreshTimer = Timer.periodic(const Duration(seconds: 15), (_) {
      if (mounted && _tab == 0) ref.invalidate(listingsProvider);
    });
  }

  @override
  void dispose() {
    _newsRefreshTimer.cancel();
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final listings = ref.watch(listingsProvider);
    final favoriteIds = ref.watch(favoritesProvider);
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 64,
        titleSpacing: 18,
        title: const Row(
          children: [
            Image(
              image: AssetImage('assets/branding/immo_togo_logo.png'),
              width: 30,
              height: 30,
              filterQuality: FilterQuality.high,
            ),
            SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Immo Togo'),
                Text(
                  'Trouvez sans intermédiaire',
                  style: TextStyle(
                    fontSize: 10,
                    color: AppTheme.textMuted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: CircleAvatar(
              radius: 16,
              backgroundColor: const Color(0xFFDDE7F3),
              child: IconButton(
                padding: EdgeInsets.zero,
                tooltip: 'Espace propriétaire',
                icon: const Icon(
                  Icons.person_outline,
                  size: 18,
                  color: AppTheme.navy,
                ),
                onPressed: _openProfile,
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: _selectTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.new_releases_outlined),
            selectedIcon: Icon(Icons.new_releases),
            label: 'Nouveautés',
          ),
          NavigationDestination(icon: Icon(Icons.search), label: 'Recherche'),
          NavigationDestination(
            icon: Icon(Icons.favorite_border),
            selectedIcon: Icon(Icons.favorite),
            label: 'Favoris',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(listingsProvider.future),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(child: _pageHeader()),
            listings.when(
              loading: () => const SliverFillRemaining(
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (_, _) => SliverFillRemaining(
                child: _ErrorView(
                  onRetry: () => ref.invalidate(listingsProvider),
                ),
              ),
              data: (items) {
                final visible = _visibleItems(items, favoriteIds);
                if (visible.isEmpty) {
                  return SliverFillRemaining(
                    hasScrollBody: false,
                    child: _EmptyView(
                      favorites: _tab == 2,
                      nearby: _nearbyPosition != null,
                    ),
                  );
                }
                return SliverPadding(
                  padding: const EdgeInsets.fromLTRB(14, 2, 14, 28),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 520,
                          mainAxisExtent: 310,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => ListingCard(
                        listing: visible[index],
                        distanceKm: _distanceTo(visible[index]),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                ListingDetailPage(listing: visible[index]),
                          ),
                        ),
                      ),
                      childCount: visible.length,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _pageHeader() => Padding(
    padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_tab == 0) ...[
          const Text(
            'Nouveautés',
            style: TextStyle(
              fontSize: 22,
              color: AppTheme.navy,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 3),
          const Text(
            'Les offres les plus récentes, actualisées automatiquement',
            style: TextStyle(color: AppTheme.textMuted, fontSize: 12),
          ),
        ],
        if (_tab == 1) ...[
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _search,
                  textInputAction: TextInputAction.search,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search, size: 20),
                    hintText: 'Rechercher une propriété...',
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox.square(
                dimension: 48,
                child: FilledButton(
                  onPressed: () => _showFilters(context),
                  style: FilledButton.styleFrom(padding: EdgeInsets.zero),
                  child: const Icon(Icons.tune, size: 21),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _categoryChip('Tout', null),
                _categoryChip('Chambre-Salon', 'CHAMBRE_SALON'),
                _categoryChip('Appartement', 'APPARTEMENT'),
                _categoryChip('Maison', 'MAISON_ENTIERE'),
                _categoryChip('Villa', 'VILLA'),
              ],
            ),
          ),
          const SizedBox(height: 11),
          _nearbySearchCard(),
        ],
        if (_tab == 2)
          const Text(
            'Mes favoris',
            style: TextStyle(
              fontSize: 19,
              color: AppTheme.navy,
              fontWeight: FontWeight.w800,
            ),
          ),
      ],
    ),
  );

  Widget _categoryChip(String label, String? value) {
    final selected = _category == value;
    return Padding(
      padding: const EdgeInsets.only(right: 7),
      child: ChoiceChip(
        selected: selected,
        showCheckmark: false,
        label: Text(label),
        labelStyle: TextStyle(
          color: selected ? Colors.white : AppTheme.navy,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
        selectedColor: AppTheme.navy,
        backgroundColor: Colors.white,
        side: BorderSide(color: selected ? AppTheme.navy : AppTheme.border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        onSelected: (_) => setState(() => _category = value),
      ),
    );
  }

  List<Listing> _visibleItems(List<Listing> items, Set<String> favoriteIds) {
    final query = _search.text.trim().toLowerCase();
    final visible = items.where((item) {
      if (_tab == 2 && !favoriteIds.contains(item.id)) return false;
      if (_category != null && item.propertyType != _category) return false;
      final distance = _distanceTo(item);
      if (_nearbyPosition != null &&
          (distance == null || distance > _radiusKm)) {
        return false;
      }
      if (query.isEmpty) return true;
      return '${item.title} ${item.city} ${item.neighborhood} ${propertyLabel(item.propertyType)}'
          .toLowerCase()
          .contains(query);
    }).toList();
    if (_nearbyPosition != null) {
      visible.sort((a, b) => _distanceTo(a)!.compareTo(_distanceTo(b)!));
    }
    return visible;
  }

  Widget _nearbySearchCard() {
    final active = _nearbyPosition != null;
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: active ? AppTheme.mint : Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: active ? AppTheme.emerald : AppTheme.border),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: active ? Colors.white : AppTheme.blueTint,
            child: _locatingNearby
                ? const Padding(
                    padding: EdgeInsets.all(8),
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Icon(
                    Icons.near_me_outlined,
                    size: 19,
                    color: active ? AppTheme.emeraldDark : AppTheme.navy,
                  ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  active ? 'Logements autour de moi' : 'Maisons autour de moi',
                  style: const TextStyle(
                    color: AppTheme.navy,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
                Text(
                  active
                      ? 'Dans un rayon de ${_radiusKm.round()} km • toucher pour ajuster'
                      : 'Utiliser ma position pour chercher à proximité',
                  style: const TextStyle(
                    color: AppTheme.textMuted,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
          if (active)
            IconButton(
              onPressed: _disableNearby,
              icon: const Icon(Icons.close, size: 19),
              tooltip: 'Désactiver',
            ),
          FilledButton(
            onPressed: _locatingNearby
                ? null
                : active
                ? _chooseRadius
                : _enableNearby,
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 38),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              backgroundColor: active ? AppTheme.emeraldDark : AppTheme.navy,
            ),
            child: Text(active ? 'Rayon' : 'Localiser'),
          ),
        ],
      ),
    );
  }

  void _selectTab(int index) {
    if (index == 3) {
      _openProfile();
      return;
    }
    if (index == 0 || index == 2) {
      _nearbyPosition = null;
      _category = null;
      _search.clear();
      ref.read(filtersProvider.notifier).state = const ListingFilters();
    }
    setState(() => _tab = index);
    if (index == 0) ref.invalidate(listingsProvider);
  }

  Future<void> _enableNearby() async {
    setState(() => _locatingNearby = true);
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        throw StateError('Activez la localisation de votre appareil.');
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw StateError('Autorisation de localisation refusée.');
      }
      final position =
          await Geolocator.getLastKnownPosition() ??
          await Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.high,
              timeLimit: Duration(seconds: 15),
            ),
          );
      if (!mounted) return;
      setState(() => _nearbyPosition = position);
      _applyNearbyFilter();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error.toString().replaceFirst('Bad state: ', '')),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _locatingNearby = false);
    }
  }

  Future<void> _chooseRadius() async {
    var selected = _radiusKm;
    final value = await showModalBottomSheet<double>(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (context) => StatefulBuilder(
        builder: (context, update) => Padding(
          padding: const EdgeInsets.fromLTRB(22, 0, 22, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Zone de recherche',
                style: TextStyle(
                  color: AppTheme.navy,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              Text('Rayon : ${selected.round()} km'),
              Slider(
                value: selected,
                min: 1,
                max: 50,
                divisions: 49,
                activeColor: AppTheme.emerald,
                onChanged: (next) => update(() => selected = next),
              ),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.pop(context, selected),
                  child: const Text('Rechercher dans cette zone'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (value != null) {
      setState(() => _radiusKm = value);
      _applyNearbyFilter();
    }
  }

  void _disableNearby() {
    setState(() => _nearbyPosition = null);
    final current = ref.read(filtersProvider);
    ref.read(filtersProvider.notifier).state = ListingFilters(
      type: current.type,
      city: current.city,
      neighborhood: current.neighborhood,
      maxPrice: current.maxPrice,
      electricity: current.electricity,
      sanitary: current.sanitary,
      garage: current.garage,
      maxDepositMonths: current.maxDepositMonths,
    );
  }

  void _applyNearbyFilter() {
    final position = _nearbyPosition;
    if (position == null) return;
    final current = ref.read(filtersProvider);
    ref.read(filtersProvider.notifier).state = ListingFilters(
      type: current.type,
      city: current.city,
      neighborhood: current.neighborhood,
      maxPrice: current.maxPrice,
      electricity: current.electricity,
      sanitary: current.sanitary,
      garage: current.garage,
      maxDepositMonths: current.maxDepositMonths,
      latitude: position.latitude,
      longitude: position.longitude,
      radiusKm: _radiusKm,
    );
  }

  double? _distanceTo(Listing listing) {
    final origin = _nearbyPosition;
    if (origin == null ||
        listing.latitude == null ||
        listing.longitude == null) {
      return null;
    }
    const earthRadiusKm = 6371.0;
    double radians(double value) => value * math.pi / 180;
    final dLat = radians(listing.latitude! - origin.latitude);
    final dLon = radians(listing.longitude! - origin.longitude);
    final a =
        math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(radians(origin.latitude)) *
            math.cos(radians(listing.latitude!)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    return earthRadiusKm * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  }

  void _openProfile() => Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => const LoginPage()),
  );

  Future<void> _showFilters(BuildContext context) async {
    final current = ref.read(filtersProvider);
    final city = TextEditingController(text: current.city);
    final area = TextEditingController(text: current.neighborhood);
    final price = TextEditingController(text: current.maxPrice?.toString());
    String? electricity = current.electricity;
    String? sanitary = current.sanitary;
    bool garage = current.garage ?? false;
    double deposit = (current.maxDepositMonths ?? 6).toDouble();
    final result = await showModalBottomSheet<ListingFilters>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (context) => StatefulBuilder(
        builder: (context, update) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            0,
            20,
            MediaQuery.viewInsetsOf(context).bottom + 22,
          ),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Affiner la recherche',
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.navy,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: city,
                        decoration: const InputDecoration(labelText: 'Ville'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: area,
                        decoration: const InputDecoration(
                          labelText: 'Quartier',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: price,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Budget maximum (FCFA)',
                  ),
                ),
                const SizedBox(height: 10),
                _filterDrop(
                  'Compteur électrique',
                  electricity,
                  const {
                    'CASHPOWER_PERSONNEL': 'Cashpower personnel',
                    'DECOMPTEUR_PARTAGE': 'Décompteur partagé',
                    'CEET_RESEAU_CLASSIQUE': 'CEET classique',
                  },
                  (value) => update(() => electricity = value),
                ),
                const SizedBox(height: 10),
                _filterDrop('Sanitaires', sanitary, const {
                  'INTERNE_PRIVE': 'Interne privé',
                  'EXTERNE_PRIVE': 'Externe privé',
                  'COMMUN_PARTAGE': 'Commun / partagé',
                }, (value) => update(() => sanitary = value)),
                const SizedBox(height: 12),
                Text(
                  'Caution maximale : ${deposit.round()} mois',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                Slider(
                  value: deposit,
                  min: 0,
                  max: 24,
                  divisions: 24,
                  activeColor: AppTheme.emerald,
                  onChanged: (v) => update(() => deposit = v),
                ),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Garage indispensable'),
                  value: garage,
                  activeTrackColor: AppTheme.emerald,
                  onChanged: (v) => update(() => garage = v),
                ),
                Row(
                  children: [
                    TextButton(
                      onPressed: () =>
                          Navigator.pop(context, const ListingFilters()),
                      child: const Text('Réinitialiser'),
                    ),
                    const Spacer(),
                    FilledButton(
                      onPressed: () => Navigator.pop(
                        context,
                        ListingFilters(
                          type: _category,
                          city: city.text.trim(),
                          neighborhood: area.text.trim(),
                          maxPrice: num.tryParse(price.text),
                          electricity: electricity,
                          sanitary: sanitary,
                          garage: garage ? true : null,
                          maxDepositMonths: deposit.round(),
                          latitude: _nearbyPosition?.latitude,
                          longitude: _nearbyPosition?.longitude,
                          radiusKm: _nearbyPosition == null ? null : _radiusKm,
                        ),
                      ),
                      child: const Text('Appliquer'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (result != null) ref.read(filtersProvider.notifier).state = result;
  }

  Widget _filterDrop(
    String label,
    String? value,
    Map<String, String> options,
    ValueChanged<String?> changed,
  ) => DropdownButtonFormField<String>(
    initialValue: value,
    decoration: InputDecoration(labelText: label),
    items: options.entries
        .map((e) => DropdownMenuItem(value: e.key, child: Text(e.value)))
        .toList(),
    onChanged: changed,
  );
}

class _EmptyView extends StatelessWidget {
  const _EmptyView({required this.favorites, required this.nearby});
  final bool favorites;
  final bool nearby;
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            favorites ? Icons.favorite_border : Icons.home_work_outlined,
            size: 54,
            color: AppTheme.textMuted,
          ),
          const SizedBox(height: 12),
          Text(
            favorites
                ? 'Aucun favori pour le moment.'
                : nearby
                ? 'Aucun logement géolocalisé dans cette zone. Essayez un rayon plus large.'
                : 'Aucun logement ne correspond à ces filtres.',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ),
  );
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.onRetry});
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          Icons.cloud_off_outlined,
          size: 50,
          color: AppTheme.textMuted,
        ),
        const SizedBox(height: 10),
        const Text('Impossible de charger les annonces.'),
        TextButton(onPressed: onRetry, child: const Text('Réessayer')),
      ],
    ),
  );
}
