class Listing {
  const Listing({
    required this.id,
    required this.title,
    required this.description,
    required this.monthlyPrice,
    required this.status,
    required this.propertyType,
    this.bedroomCount,
    required this.depositMonths,
    required this.visitFee,
    required this.totalEntryAmount,
    required this.city,
    required this.neighborhood,
    this.nearbyLandmark,
    this.latitude,
    this.longitude,
    required this.electricityType,
    required this.waterType,
    required this.sanitaryType,
    required this.kitchenType,
    required this.garage,
    required this.caretaker,
    required this.airConditioning,
    required this.wifi,
    required this.tiledCourtyardOnly,
    required this.photos,
    required this.ownerName,
    required this.callPhone,
    required this.whatsappPhone,
  });
  final String id,
      title,
      description,
      status,
      propertyType,
      city,
      neighborhood,
      electricityType,
      waterType,
      sanitaryType,
      kitchenType,
      ownerName,
      callPhone,
      whatsappPhone;
  final String? nearbyLandmark;
  final double? latitude, longitude;
  final int? bedroomCount;
  final num monthlyPrice, visitFee, totalEntryAmount;
  final int depositMonths;
  final bool garage, caretaker, airConditioning, wifi, tiledCourtyardOnly;
  final List<String> photos;

  factory Listing.fromJson(Map<String, dynamic> j) => Listing(
    id: j['id'],
    title: j['title'],
    description: j['description'],
    monthlyPrice: j['monthlyPrice'],
    status: j['status'],
    propertyType: j['propertyType'],
    bedroomCount: (j['bedroomCount'] as num?)?.toInt(),
    depositMonths: j['depositMonths'],
    visitFee: j['visitFee'],
    totalEntryAmount: j['totalEntryAmount'],
    city: j['city'],
    neighborhood: j['neighborhood'],
    nearbyLandmark: j['nearbyLandmark'],
    latitude: (j['latitude'] as num?)?.toDouble(),
    longitude: (j['longitude'] as num?)?.toDouble(),
    electricityType: j['electricityType'],
    waterType: j['waterType'],
    sanitaryType: j['sanitaryType'],
    kitchenType: j['kitchenType'],
    garage: j['garage'],
    caretaker: j['caretaker'],
    airConditioning: j['airConditioning'],
    wifi: j['wifi'],
    tiledCourtyardOnly: j['tiledCourtyardOnly'],
    photos: List<String>.from(j['photos']),
    ownerName: j['ownerName'],
    callPhone: j['callPhone'],
    whatsappPhone: j['whatsappPhone'],
  );
}

class ListingFilters {
  const ListingFilters({
    this.type,
    this.city,
    this.neighborhood,
    this.maxPrice,
    this.electricity,
    this.sanitary,
    this.garage,
    this.maxDepositMonths,
    this.latitude,
    this.longitude,
    this.radiusKm,
  });
  final String? type, city, neighborhood, electricity, sanitary;
  final num? maxPrice;
  final double? latitude, longitude, radiusKm;
  final bool? garage;
  final int? maxDepositMonths;
  Map<String, dynamic> toQuery() => {
    if (type != null) 'type': type,
    if (city?.isNotEmpty == true) 'city': city,
    if (neighborhood?.isNotEmpty == true) 'neighborhood': neighborhood,
    if (maxPrice != null) 'maxPrice': maxPrice,
    if (electricity != null) 'electricity': electricity,
    if (sanitary != null) 'sanitary': sanitary,
    if (garage != null) 'garage': garage,
    if (maxDepositMonths != null) 'maxDepositMonths': maxDepositMonths,
    if (latitude != null) 'latitude': latitude,
    if (longitude != null) 'longitude': longitude,
    if (radiusKm != null) 'radiusKm': radiusKm,
    'sort': 'publishedAt,desc',
  };
}
