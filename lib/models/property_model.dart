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
    );
  }
}