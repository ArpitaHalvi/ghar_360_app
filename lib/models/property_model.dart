class PropertyModel {
  final int id;
  final String type;
  final String ownerName;
  final String ownerContact;
  final String locality;
  final String address;
  final String? city;
  final String? state;
  final double lat;
  final double longitude;
  final double price;
  final String dealerCode;
  final String? thumbnailUrl;
  // Not yet returned by the backend — parsed defensively so these switch
  // from placeholder to real values automatically once it is updated.
  final int? bedrooms;
  final int? bathrooms;
  final double? areaSqft;
  final int? parking;

  PropertyModel({
    required this.id,
    required this.type,
    required this.ownerName,
    required this.ownerContact,
    required this.locality,
    required this.address,
    this.city,
    this.state,
    required this.lat,
    required this.longitude,
    required this.price,
    required this.dealerCode,
    this.thumbnailUrl,
    this.bedrooms,
    this.bathrooms,
    this.areaSqft,
    this.parking,
  });

  factory PropertyModel.fromJson(Map<String, dynamic> json) {
    return PropertyModel(
      id: json['id'],
      type: json['type'] ?? '',
      ownerName: json['ownerName'] ?? '',
      ownerContact: json['ownerContact'] ?? '',
      locality: json['locality'] ?? '',
      address: json['address'] ?? '',
      city: json['city'],
      state: json['state'],
      lat: (json['lat'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      dealerCode: json['dealerCode'] ?? '',
      thumbnailUrl: json['thumbnailUrl'],
      bedrooms: (json['bedrooms'] as num?)?.toInt(),
      bathrooms: (json['bathrooms'] as num?)?.toInt(),
      areaSqft: (json['areaSqft'] as num?)?.toDouble(),
      parking: (json['parking'] as num?)?.toInt(),
    );
  }

  // Placeholder values until the backend sends real bedrooms/bathrooms/area
  // — deterministic per property so cards don't all show identical numbers.
  int get displayBedrooms => bedrooms ?? (2 + id % 4);
  int get displayBathrooms => bathrooms ?? (1 + id % 3);
  double get displayAreaSqft => areaSqft ?? (1200 + (id % 10) * 300).toDouble();
  int get displayParking => parking ?? (1 + id % 2);
}
