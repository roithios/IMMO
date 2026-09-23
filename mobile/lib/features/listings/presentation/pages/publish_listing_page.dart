import 'dart:typed_data';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../auth/data/auth_repository.dart';
import '../../data/listing_repository.dart';
import '../../domain/listing.dart';

class PublishListingPage extends ConsumerStatefulWidget {
  const PublishListingPage({super.key, this.listing});
  final Listing? listing;
  @override
  ConsumerState<PublishListingPage> createState() => _PublishListingPageState();
}

class _PublishListingPageState extends ConsumerState<PublishListingPage> {
  final _formKey = GlobalKey<FormState>();
  final _fields = <String, TextEditingController>{
    for (final key in [
      'title',
      'description',
      'city',
      'neighborhood',
      'landmark',
      'price',
      'bedroomCount',
      'deposit',
      'fee',
      'name',
      'call',
      'whatsapp',
    ])
      key: TextEditingController(),
  };
  int _step = 0;
  bool _busy = false;
  bool _locating = false;
  String _property = 'CHAMBRE_SIMPLE';
  String _electricity = 'CASHPOWER_PERSONNEL';
  String _water = 'TDE_PERSONNEL';
  String _sanitary = 'INTERNE_PRIVE';
  String _kitchen = 'INTERNE';
  bool _garage = false,
      _caretaker = false,
      _ac = false,
      _wifi = false,
      _tiled = false;
  double? _latitude, _longitude;
  final _photos = <XFile>[];
  final _existingPhotos = <String>[];

  @override
  void initState() {
    super.initState();
    final item = widget.listing;
    if (item != null) {
      _fields['title']!.text = item.title;
      _fields['description']!.text = item.description;
      _fields['city']!.text = item.city;
      _fields['neighborhood']!.text = item.neighborhood;
      _fields['landmark']!.text = item.nearbyLandmark ?? '';
      _fields['price']!.text = item.monthlyPrice.toString();
      _fields['bedroomCount']!.text = item.bedroomCount?.toString() ?? '';
      _fields['deposit']!.text = item.depositMonths.toString();
      _fields['fee']!.text = item.visitFee.toString();
      _fields['name']!.text = item.ownerName;
      _fields['call']!.text = item.callPhone;
      _fields['whatsapp']!.text = item.whatsappPhone;
      _property = item.propertyType;
      _electricity = item.electricityType;
      _water = item.waterType;
      _sanitary = item.sanitaryType;
      _kitchen = item.kitchenType;
      _garage = item.garage;
      _caretaker = item.caretaker;
      _ac = item.airConditioning;
      _wifi = item.wifi;
      _tiled = item.tiledCourtyardOnly;
      _latitude = item.latitude;
      _longitude = item.longitude;
      _existingPhotos.addAll(item.photos);
    } else {
      Future.microtask(_prefillOwner);
    }
  }

  @override
  void dispose() {
    for (final controller in _fields.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _prefillOwner() async {
    final profile = await ref.read(authRepositoryProvider).profile();
    if (profile != null && mounted) {
      setState(() {
        _fields['name']!.text = profile.name;
        _fields['call']!.text = profile.phone;
        _fields['whatsapp']!.text = profile.phone;
      });
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppTheme.background,
    appBar: AppBar(
      title: Text(
        widget.listing == null ? 'Créer une annonce' : 'Modifier l’annonce',
      ),
    ),
    bottomNavigationBar: SafeArea(
      top: false,
      child: Container(
        color: Colors.white,
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
        child: Row(
          children: [
            if (_step > 0) ...[
              Expanded(
                child: OutlinedButton(
                  onPressed: _busy ? null : () => setState(() => _step--),
                  child: const Text('Précédent'),
                ),
              ),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: FilledButton(
                onPressed: _busy ? null : _continue,
                child: _busy
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Text(
                        _step == 3
                            ? (widget.listing == null
                                  ? 'Publier'
                                  : 'Enregistrer')
                            : 'Suivant',
                      ),
              ),
            ),
          ],
        ),
      ),
    ),
    body: Form(
      key: _formKey,
      child: Column(
        children: [
          _StepHeader(step: _step),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(14, 16, 14, 26),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                child: KeyedSubtree(
                  key: ValueKey(_step),
                  child: _currentStep(),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _currentStep() => switch (_step) {
    0 => _propertyStep(),
    1 => _financeStep(),
    2 => _amenitiesStep(),
    _ => _photosStep(),
  };

  Widget _propertyStep() => Column(
    children: [
      _SectionCard(
        icon: Icons.home_work_outlined,
        title: 'Bien immobilier',
        child: Column(
          children: [
            _drop(
              'Type de bien',
              _property,
              const {
                'CHAMBRE_SIMPLE': 'Chambre simple',
                'CHAMBRE_SALON': 'Chambre-Salon',
                'APPARTEMENT': 'Appartement',
                'MAISON_ENTIERE': 'Maison entière',
                'VILLA': 'Villa',
              },
              (value) {
                setState(() {
                  _property = value!;
                  if (_property == 'CHAMBRE_SALON') {
                    if (_fields['bedroomCount']!.text.isEmpty) {
                      _fields['bedroomCount']!.text = '1';
                    }
                  } else {
                    _fields['bedroomCount']!.clear();
                  }
                });
              },
            ),
            if (_property == 'CHAMBRE_SALON')
              _text(
                'bedroomCount',
                'Nombre de chambres',
                hint: 'Ex. 1, 2 ou 3',
                number: true,
              ),
            _text(
              'title',
              'Titre de l’annonce',
              hint: 'Ex. Appartement 3 pièces lumineux',
            ),
            _text(
              'description',
              'Description',
              hint: 'Décrivez clairement le logement...',
              lines: 4,
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      _SectionCard(
        icon: Icons.location_on_outlined,
        title: 'Localisation',
        child: Column(
          children: [
            Row(
              children: [
                Expanded(child: _text('city', 'Ville', hint: 'Lomé')),
                const SizedBox(width: 9),
                Expanded(
                  child: _text('neighborhood', 'Quartier', hint: 'Adidogomé'),
                ),
              ],
            ),
            _text(
              'landmark',
              'Repère proche',
              hint: 'À 200 m du goudron...',
              required: false,
            ),
            Container(
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: AppTheme.blueTint,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.my_location, color: AppTheme.navy),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      _latitude == null
                          ? 'Ajouter la position GPS du bien'
                          : '${_latitude!.toStringAsFixed(5)}, ${_longitude!.toStringAsFixed(5)}',
                      style: const TextStyle(
                        color: AppTheme.navy,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  _locating
                      ? const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : TextButton(
                          onPressed: _captureLocation,
                          child: Text(
                            _latitude == null ? 'Localiser' : 'Actualiser',
                          ),
                        ),
                ],
              ),
            ),
          ],
        ),
      ),
    ],
  );

  Widget _financeStep() {
    final price = num.tryParse(_fields['price']!.text) ?? 0;
    final months = int.tryParse(_fields['deposit']!.text) ?? 0;
    final fee = num.tryParse(_fields['fee']!.text) ?? 0;
    return Column(
      children: [
        _SectionCard(
          icon: Icons.account_balance_wallet_outlined,
          title: 'Conditions financières',
          child: Column(
            children: [
              _text(
                'price',
                'Loyer mensuel (FCFA)',
                hint: 'Ex. 50 000',
                number: true,
                onChanged: (_) => setState(() {}),
              ),
              _text(
                'deposit',
                'Nombre de mois de caution',
                hint: 'Ex. 6',
                number: true,
                onChanged: (_) => setState(() {}),
              ),
              _text(
                'fee',
                'Frais de visite / dossier (optionnel)',
                hint: '0',
                number: true,
                required: false,
                onChanged: (_) => setState(() {}),
              ),
              if (price > 0 && months >= 0)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.mint,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.key_outlined,
                        color: AppTheme.emeraldDark,
                      ),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          "Total estimé à l'entrée",
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppTheme.emeraldDark,
                          ),
                        ),
                      ),
                      Text(
                        fcfa(price * months + fee),
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          color: AppTheme.emeraldDark,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _amenitiesStep() => Column(
    children: [
      _SectionCard(
        icon: Icons.tune,
        title: 'Équipements & commodités',
        subtitle: 'Renseignez précisément ce qui est inclus dans le logement.',
        child: Column(
          children: [
            _drop('Électricité', _electricity, const {
              'CASHPOWER_PERSONNEL': 'Cashpower personnel',
              'DECOMPTEUR_PARTAGE': 'Décompteur / partagé',
              'CEET_RESEAU_CLASSIQUE': 'CEET réseau classique',
            }, (v) => setState(() => _electricity = v!)),
            _drop('Eau', _water, const {
              'TDE_PERSONNEL': 'TdE personnel',
              'TDE_PARTAGE': 'TdE partagé',
              'FORAGE': 'Forage',
              'PUITS': 'Puits',
            }, (v) => setState(() => _water = v!)),
            _drop('Sanitaires', _sanitary, const {
              'INTERNE_PRIVE': 'Sanitaire interne privé',
              'EXTERNE_PRIVE': 'Sanitaire externe privé',
              'COMMUN_PARTAGE': 'Sanitaire commun / partagé',
            }, (v) => setState(() => _sanitary = v!)),
            _drop('Cuisine', _kitchen, const {
              'INTERNE': 'Interne',
              'PARTAGEE': 'Partagée',
              'BALCON_VERANDA': 'Balcon / Véranda',
            }, (v) => setState(() => _kitchen = v!)),
            const Divider(height: 20),
            _amenitySwitch(
              Icons.garage_outlined,
              'Garage',
              _garage,
              (v) => _garage = v,
            ),
            _amenitySwitch(
              Icons.security_outlined,
              'Gardien',
              _caretaker,
              (v) => _caretaker = v,
            ),
            _amenitySwitch(Icons.ac_unit, 'Climatisation', _ac, (v) => _ac = v),
            _amenitySwitch(Icons.wifi, 'Wi-Fi', _wifi, (v) => _wifi = v),
            _amenitySwitch(
              Icons.grid_view,
              'Cour uniquement carrelée',
              _tiled,
              (v) => _tiled = v,
            ),
          ],
        ),
      ),
    ],
  );

  Widget _photosStep() => Column(
    children: [
      _SectionCard(
        icon: Icons.photo_library_outlined,
        title: 'Photos du logement',
        subtitle:
            'Ajoutez entre 1 et 6 photos nettes. Elles seront optimisées avant envoi.',
        child: Column(
          children: [
            if (_photos.isNotEmpty || _existingPhotos.isNotEmpty)
              Wrap(
                spacing: 9,
                runSpacing: 9,
                children: [
                  ..._existingPhotos.asMap().entries.map(
                    (e) => _networkPhoto(e.value, e.key),
                  ),
                  ..._photos.asMap().entries.map(
                    (e) => _localPhoto(e.value, e.key),
                  ),
                ],
              ),
            const SizedBox(height: 12),
            if (_photoCount < 6)
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _takePhoto,
                      icon: const Icon(Icons.photo_camera_outlined),
                      label: const Text('Caméra'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _pickGallery,
                      icon: const Icon(Icons.collections_outlined),
                      label: const Text('Galerie'),
                    ),
                  ),
                ],
              ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                '$_photoCount/6 photos • minimum 1',
                style: const TextStyle(fontSize: 11, color: AppTheme.textMuted),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      _SectionCard(
        icon: Icons.phone_outlined,
        title: 'Contact direct',
        child: Column(
          children: [
            _text('name', 'Nom du propriétaire'),
            _text(
              'call',
              'Téléphone pour les appels',
              hint: '+228 90 00 00 00',
              phone: true,
            ),
            _text(
              'whatsapp',
              'Téléphone WhatsApp',
              hint: '+228 90 00 00 00',
              phone: true,
            ),
          ],
        ),
      ),
    ],
  );

  int get _photoCount => _photos.length + _existingPhotos.length;

  Widget _text(
    String key,
    String label, {
    String? hint,
    int lines = 1,
    bool number = false,
    bool phone = false,
    bool required = true,
    ValueChanged<String>? onChanged,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 11),
    child: TextFormField(
      controller: _fields[key],
      maxLines: lines,
      keyboardType: phone
          ? TextInputType.phone
          : number
          ? TextInputType.number
          : TextInputType.text,
      textCapitalization: number || phone
          ? TextCapitalization.none
          : TextCapitalization.sentences,
      onChanged: onChanged,
      decoration: InputDecoration(labelText: label, hintText: hint),
      validator: (value) {
        if (required && (value == null || value.trim().isEmpty)) {
          return 'Champ requis';
        }
        if (number &&
            required &&
            num.tryParse(value!.replaceAll(' ', '')) == null) {
          return 'Saisissez un nombre valide';
        }
        return null;
      },
    ),
  );

  Widget _drop(
    String label,
    String value,
    Map<String, String> options,
    ValueChanged<String?> changed,
  ) => Padding(
    padding: const EdgeInsets.only(bottom: 11),
    child: DropdownButtonFormField<String>(
      initialValue: value,
      decoration: InputDecoration(labelText: label),
      items: options.entries
          .map((e) => DropdownMenuItem(value: e.key, child: Text(e.value)))
          .toList(),
      onChanged: changed,
    ),
  );

  Widget _amenitySwitch(
    IconData icon,
    String label,
    bool value,
    ValueChanged<bool> changed,
  ) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    decoration: BoxDecoration(
      color: AppTheme.background,
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: AppTheme.border),
    ),
    child: SwitchListTile.adaptive(
      dense: true,
      value: value,
      activeTrackColor: AppTheme.emerald,
      secondary: CircleAvatar(
        radius: 17,
        backgroundColor: AppTheme.mint,
        child: Icon(icon, size: 18, color: AppTheme.emeraldDark),
      ),
      title: Text(
        label,
        style: const TextStyle(
          color: AppTheme.navy,
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
      ),
      onChanged: (v) => setState(() => changed(v)),
    ),
  );

  Widget _networkPhoto(String url, int index) => _PhotoFrame(
    onRemove: () => setState(() => _existingPhotos.removeAt(index)),
    child: CachedNetworkImage(
      imageUrl: url,
      width: 94,
      height: 94,
      fit: BoxFit.cover,
      errorWidget: (_, _, _) => const Icon(Icons.broken_image_outlined),
    ),
  );

  Widget _localPhoto(XFile photo, int index) => _PhotoFrame(
    onRemove: () => setState(() => _photos.removeAt(index)),
    child: FutureBuilder<Uint8List>(
      future: photo.readAsBytes(),
      builder: (_, snapshot) => snapshot.hasData
          ? Image.memory(
              snapshot.data!,
              width: 94,
              height: 94,
              fit: BoxFit.cover,
            )
          : const SizedBox.square(
              dimension: 94,
              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
            ),
    ),
  );

  Future<void> _continue() async {
    if (!_formKey.currentState!.validate()) return;
    if (_step == 0 && _property == 'CHAMBRE_SALON') {
      final bedrooms = int.tryParse(_fields['bedroomCount']!.text);
      if (bedrooms == null || bedrooms < 1 || bedrooms > 20) {
        _message('Le nombre de chambres doit être compris entre 1 et 20.');
        return;
      }
    }
    if (_step == 1) {
      final price =
          num.tryParse(_fields['price']!.text.replaceAll(' ', '')) ?? 0;
      final deposit = int.tryParse(_fields['deposit']!.text) ?? -1;
      if (price < 1000 || deposit < 0 || deposit > 24) {
        _message(
          'Le loyer doit être supérieur à 1 000 FCFA et la caution comprise entre 0 et 24 mois.',
        );
        return;
      }
    }
    if (_step == 3) {
      if (_photoCount == 0) {
        _message('Ajoutez au moins une photo du logement.');
        return;
      }
      await _publish();
      return;
    }
    setState(() => _step++);
  }

  Future<void> _pickGallery() async {
    final remaining = 6 - _photoCount;
    if (remaining <= 0) return;
    final selected = await ImagePicker().pickMultiImage(
      imageQuality: 72,
      limit: remaining,
    );
    if (mounted) setState(() => _photos.addAll(selected.take(remaining)));
  }

  Future<void> _takePhoto() async {
    if (_photoCount >= 6) return;
    final photo = await ImagePicker().pickImage(
      source: ImageSource.camera,
      imageQuality: 72,
      maxWidth: 1600,
    );
    if (photo != null && mounted) setState(() => _photos.add(photo));
  }

  Future<void> _captureLocation() async {
    setState(() => _locating = true);
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        throw StateError('Activez la localisation du téléphone.');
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
      if (mounted) {
        setState(() {
          _latitude = position.latitude;
          _longitude = position.longitude;
        });
      }
    } catch (error) {
      _message(error.toString().replaceFirst('Bad state: ', ''));
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  Future<void> _publish() async {
    setState(() => _busy = true);
    try {
      final urls = <String>[..._existingPhotos];
      for (final photo in _photos) {
        final bytes = await photo.readAsBytes();
        final form = FormData.fromMap({
          'file': MultipartFile.fromBytes(
            bytes,
            filename: photo.name,
            contentType: MediaType.parse(
              photo.mimeType ?? _mediaTypeFromFilename(photo.name),
            ),
          ),
        });
        final response = await ref
            .read(dioProvider)
            .post('/owner/media/images', data: form);
        urls.add(response.data['url'] as String);
      }
      String phone(String value) {
        final clean = value.replaceAll(RegExp(r'[\s-]'), '');
        return clean.startsWith('+') ? clean : '+228$clean';
      }

      num number(String key) =>
          num.parse(_fields[key]!.text.replaceAll(' ', ''));
      final payload = {
        'title': _fields['title']!.text.trim(),
        'description': _fields['description']!.text.trim(),
        'monthlyPrice': number('price'),
        'propertyType': _property,
        'bedroomCount': _property == 'CHAMBRE_SALON'
            ? number('bedroomCount').toInt()
            : null,
        'depositMonths': number('deposit').toInt(),
        'visitFee': num.tryParse(_fields['fee']!.text.replaceAll(' ', '')) ?? 0,
        'city': _fields['city']!.text.trim(),
        'neighborhood': _fields['neighborhood']!.text.trim(),
        'nearbyLandmark': _fields['landmark']!.text.trim(),
        'latitude': _latitude,
        'longitude': _longitude,
        'electricityType': _electricity,
        'waterType': _water,
        'sanitaryType': _sanitary,
        'kitchenType': _kitchen,
        'garage': _garage,
        'caretaker': _caretaker,
        'airConditioning': _ac,
        'wifi': _wifi,
        'tiledCourtyardOnly': _tiled,
        'photos': urls,
        'ownerName': _fields['name']!.text.trim(),
        'callPhone': phone(_fields['call']!.text),
        'whatsappPhone': phone(_fields['whatsapp']!.text),
      };
      final dio = ref.read(dioProvider);
      if (widget.listing == null) {
        await dio.post('/owner/listings', data: payload);
      } else {
        await dio.put('/owner/listings/${widget.listing!.id}', data: payload);
      }
      if (mounted) Navigator.pop(context, true);
    } on DioException catch (error) {
      final message = error.response?.data is Map
          ? (error.response?.data['message']?.toString())
          : null;
      _message(
        message ??
            'Enregistrement impossible. Vérifiez les données et la connexion.',
      );
    } catch (_) {
      _message(
        'Enregistrement impossible. Vérifiez les données et la connexion.',
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _message(String text) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
    }
  }

  String _mediaTypeFromFilename(String filename) =>
      switch (filename.toLowerCase().split('.').last) {
        'jpg' || 'jpeg' => 'image/jpeg',
        'webp' => 'image/webp',
        _ => 'image/png',
      };
}

class _StepHeader extends StatelessWidget {
  const _StepHeader({required this.step});
  final int step;
  static const labels = ['Bien', 'Finances', 'Équipements', 'Photos'];
  @override
  Widget build(BuildContext context) => Container(
    color: Colors.white,
    padding: const EdgeInsets.fromLTRB(15, 10, 15, 13),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'ÉTAPE ${step + 1} SUR 4',
              style: const TextStyle(
                fontSize: 9,
                color: AppTheme.textMuted,
                fontWeight: FontWeight.w800,
              ),
            ),
            const Spacer(),
            Text(
              labels[step],
              style: const TextStyle(
                fontSize: 10,
                color: AppTheme.navy,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: List.generate(
            4,
            (index) => Expanded(
              child: Container(
                height: 4,
                margin: EdgeInsets.only(right: index == 3 ? 0 : 4),
                decoration: BoxDecoration(
                  color: index <= step ? AppTheme.navy : AppTheme.border,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.icon,
    required this.title,
    required this.child,
    this.subtitle,
  });
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget child;
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 19, color: AppTheme.navy),
              const SizedBox(width: 7),
              Text(
                title,
                style: const TextStyle(
                  color: AppTheme.navy,
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          if (subtitle != null)
            Padding(
              padding: const EdgeInsets.only(top: 7),
              child: Text(
                subtitle!,
                style: const TextStyle(color: AppTheme.textMuted, fontSize: 11),
              ),
            ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    ),
  );
}

class _PhotoFrame extends StatelessWidget {
  const _PhotoFrame({required this.child, required this.onRemove});
  final Widget child;
  final VoidCallback onRemove;
  @override
  Widget build(BuildContext context) => Stack(
    children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(9),
        child: SizedBox.square(dimension: 94, child: child),
      ),
      Positioned(
        right: 3,
        top: 3,
        child: InkWell(
          onTap: onRemove,
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: const BoxDecoration(
              color: AppTheme.navy,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.close, color: Colors.white, size: 14),
          ),
        ),
      ),
    ],
  );
}
