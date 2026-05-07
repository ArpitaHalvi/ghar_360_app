class UserModel {
  // Authentication & Meta
  final int? id;
  final String? accessToken;
  final String? tokenType;
  final int? expiresIn;
  final bool? isFirstTimeLogin;
  final bool? isActive;
  final String? resourceCode;
  final String? timestamp;

  // Personal Info
  final String? username;
  final String? firstname;
  final String? lastname;
  final String? salutation;
  final String? email;
  final String? phoneNo;
  final String? alternativeNo;
  final String? userType;

  // Address & Location
  final String? address;
  final String? city;
  final String? state;
  final String? country;
  final double? lat;
  final double? longitude;

  UserModel({
    this.id, this.accessToken, this.tokenType, this.expiresIn,
    this.isFirstTimeLogin, this.isActive, this.resourceCode,
    this.timestamp, this.username, this.firstname, this.lastname,
    this.salutation, this.email, this.phoneNo, this.alternativeNo,
    this.userType, this.address, this.city, this.state,
    this.country, this.lat, this.longitude,
  });

  // Complete mapping from your JSON response
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      accessToken: json['accessToken'],
      tokenType: json['tokenType'],
      expiresIn: json['expiresIn'],
      isFirstTimeLogin: json['isFirstTimeLogin'],
      isActive: json['isActive'],
      resourceCode: json['resourceCode'],
      username: json['username'],
      firstname: json['firstname'],
      lastname: json['lastname'],
      salutation: json['salutation'],
      email: json['email'],
      phoneNo: json['phoneNo'],
      alternativeNo: json['alternativeNo'],
      userType: json['userType'],
      address: json['address'],
      city: json['city'],
      state: json['state'],
      country: json['country'],
      lat: json['lat'] != null ? (json['lat'] as num).toDouble() : null,
      longitude: json['longitude'] != null ? (json['longitude'] as num).toDouble() : null,
    );
  }

  // To save to Shared Preferences as a String
  Map<String, dynamic> toJson() => {
    "id": id,
    "accessToken": accessToken,
    "username": username,
    "firstname": firstname,
    "lastname": lastname,
    "salutation": salutation,
    "email": email,
    "phoneNo": phoneNo,
    "alternativeNo": alternativeNo,
    "userType": userType,
    "address": address,
    "city": city,
    "state": state,
    "country": country,
    "lat": lat,
    "longitude": longitude,
    "resourceCode": resourceCode,
  };
}