// ------------- BASE URL ---------------
const String baseUrl = "https://ghr360.onrender.com";

// ------------- AUTH ROUTES ------------
final Uri loginUrl = Uri.parse("$baseUrl/auth/login");
final Uri logoutUrl = Uri.parse("$baseUrl/auth/logout");

// ------------- PROPERTIES ROUTES ------------
final Uri propertiesUrl = Uri.parse("$baseUrl/api/properties/my");

// ------------- MEDIA AND IMAGES ROUTES ------------
Uri imagesUrl(String propertyId) =>
    Uri.parse("$baseUrl/api/images/$propertyId");

Uri mediaUrl(String propertyId, {String? mediaType}) => Uri.parse(
  "$baseUrl/api/media/$propertyId",
).replace(queryParameters: mediaType != null ? {"mediaType": mediaType} : null);

// ------------- TOUR ROUTES ------------
Uri tourUrl(String propertyId) =>
    Uri.parse("$baseUrl/api/properties/$propertyId/tour");

// ------------- STATES AND CITIES ROUTES ------------
final Uri statesUrl = Uri.parse("$baseUrl/api/location/map/states");
Uri citiesUrl(String stateCode) =>
    Uri.parse("$baseUrl/api/location/map/cities/$stateCode");
