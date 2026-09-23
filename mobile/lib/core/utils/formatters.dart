import 'package:intl/intl.dart';

final _fcfa = NumberFormat.currency(
  locale: 'fr_FR',
  symbol: 'FCFA',
  decimalDigits: 0,
);
String fcfa(num amount) => _fcfa.format(amount);
String enumLabel(String value) => value
    .toLowerCase()
    .split('_')
    .map((e) => '${e[0].toUpperCase()}${e.substring(1)}')
    .join(' ');

String propertyLabel(String value) => switch (value) {
  'CHAMBRE_SIMPLE' => 'Chambre simple',
  'CHAMBRE_SALON' => 'Chambre-Salon',
  'APPARTEMENT' => 'Appartement',
  'MAISON_ENTIERE' => 'Maison entière',
  'VILLA' => 'Villa',
  _ => enumLabel(value),
};

String amenityLabel(String value) => switch (value) {
  'CASHPOWER_PERSONNEL' => 'Cashpower personnel',
  'DECOMPTEUR_PARTAGE' => 'Décompteur partagé',
  'CEET_RESEAU_CLASSIQUE' => 'CEET classique',
  'TDE_PERSONNEL' => 'Eau (TdE)',
  'TDE_PARTAGE' => 'TdE partagée',
  'INTERNE_PRIVE' => 'Sanitaires internes',
  'EXTERNE_PRIVE' => 'Sanitaires externes',
  'COMMUN_PARTAGE' => 'Sanitaires partagés',
  'BALCON_VERANDA' => 'Balcon / Véranda',
  'PARTAGEE' => 'Cuisine partagée',
  'INTERNE' => 'Cuisine interne',
  _ => enumLabel(value),
};
