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
  final double? squareFeet;
  final int? parkings;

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
    this.squareFeet,
    this.parkings,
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
      squareFeet: (json['squareFeet'] as num?)?.toDouble(),
      parkings: (json['parkings'] as num?)?.toInt(),
    );
  }

  /// UI display helpers for the detail page.
  ///
  /// Backend may return these as null; in that case show `N/A`.
  ///
  /// Note: `PropertyDetailScreen` currently expects numeric getters.
  /// We keep numeric getters as 0 when null, and expose string getters
  /// for `N/A` handling.
  int get displayBedroomsNumeric => bedrooms ?? 0;
  int get displayBathroomsNumeric => bathrooms ?? 0;
  double get displaySquareFeetNumeric => squareFeet ?? 0.0;
  int get displayParkingNumeric => parkings ?? 0;

  String get displayBedrooms => bedrooms == null ? 'N/A' : '$bedrooms';
  String get displayBathrooms => bathrooms == null ? 'N/A' : '$bathrooms';
  String get displaySquareFeet =>
      squareFeet == null ? 'N/A' : '${squareFeet!.toInt()}';
  String get displayParking => parkings == null ? 'N/A' : '$parkings';
}
