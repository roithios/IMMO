import 'package:flutter_test/flutter_test.dart';
import 'package:immo_togo/features/listings/domain/listing.dart';

void main() {
  test('décode le contrat JSON renvoyé par Spring Boot', () {
    final listing = Listing.fromJson({
      'id': 'listing-1',
      'title': 'Chambre moderne',
      'description': 'Proche du goudron',
      'monthlyPrice': 45000,
      'status': 'DISPONIBLE',
      'propertyType': 'CHAMBRE_SALON',
      'bedroomCount': 2,
      'depositMonths': 6,
      'visitFee': 2000,
      'totalEntryAmount': 272000,
      'city': 'Lomé',
      'neighborhood': 'Adidogomé',
      'nearbyLandmark': 'Pharmacie X',
      'latitude': 6.1725,
      'longitude': 1.2314,
      'electricityType': 'CASHPOWER_PERSONNEL',
      'waterType': 'TDE_PERSONNEL',
      'sanitaryType': 'INTERNE_PRIVE',
      'kitchenType': 'INTERNE',
      'garage': true,
      'caretaker': false,
      'airConditioning': false,
      'wifi': true,
      'tiledCourtyardOnly': true,
      'photos': ['https://images.test/logement.webp'],
      'ownerName': 'Ama',
      'callPhone': '+22890000001',
      'whatsappPhone': '+22890000001',
    });

    expect(listing.totalEntryAmount, 272000);
    expect(listing.photos, hasLength(1));
    expect(listing.status, 'DISPONIBLE');
    expect(listing.latitude, 6.1725);
    expect(listing.bedroomCount, 2);
  });

  test('encode tous les filtres attendus par le backend', () {
    const filters = ListingFilters(
      type: 'APPARTEMENT',
      city: 'Lomé',
      neighborhood: 'Tokoin',
      maxPrice: 100000,
      electricity: 'CASHPOWER_PERSONNEL',
      sanitary: 'INTERNE_PRIVE',
      garage: true,
      maxDepositMonths: 6,
      latitude: 6.1725,
      longitude: 1.2314,
      radiusKm: 5,
    );

    expect(filters.toQuery(), containsPair('maxDepositMonths', 6));
    expect(
      filters.toQuery(),
      containsPair('electricity', 'CASHPOWER_PERSONNEL'),
    );
    expect(filters.toQuery(), containsPair('sanitary', 'INTERNE_PRIVE'));
    expect(filters.toQuery(), containsPair('sort', 'publishedAt,desc'));
    expect(filters.toQuery(), containsPair('latitude', 6.1725));
    expect(filters.toQuery(), containsPair('longitude', 1.2314));
    expect(filters.toQuery(), containsPair('radiusKm', 5));
  });
}
