class UserModel {
  String? username;
  String? password;
  String? firstname;
  String? lastname;
  String? salutation;
  String? userType;
  String? email;
  String? phoneNo;
  String? alternativeNo;
  String? address;
  String? city;
  String? state;
  String? country;
  double? lat;
  double? longitude;
  String? resourceCode;

  UserModel({
    this.username, this.password, this.firstname, this.lastname,
    this.salutation, this.userType = "USER", this.email,
    this.phoneNo, this.alternativeNo, this.address,
    this.city, this.state, this.country,
    this.lat, this.longitude, this.resourceCode,
  });

  Map<String, dynamic> toJson() => {
    "username": username,
    "password": password,
    "firstname": firstname,
    "lastname": lastname,
    "salutation": salutation,
    "userType": userType,
    "email": email,
    "phoneNo": phoneNo,
    "alternativeNo": alternativeNo,
    "address": address,
    "city": city,
    "state": state,
    "country": country,
    "lat": lat,
    "longitude": longitude,
    "resourceCode": resourceCode,
  };
}