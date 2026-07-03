class MediaModel {
  final int id;
  final int propertyId;
  final String? userCode;
  final String mediaType; // IMAGE, VIDEO, VR360
  final String url;
  final String? publicId;
  final String? createdAt;

  MediaModel({
    required this.id,
    required this.propertyId,
    this.userCode,
    required this.mediaType,
    required this.url,
    this.publicId,
    this.createdAt,
  });

  factory MediaModel.fromJson(Map<String, dynamic> json) {
    return MediaModel(
      id: json['id'],
      propertyId: json['propertyId'],
      userCode: json['userCode'],
      mediaType: json['mediaType'] ?? '',
      url: json['url'] ?? '',
      publicId: json['publicId'],
      createdAt: json['createdAt'],
    );
  }
}
