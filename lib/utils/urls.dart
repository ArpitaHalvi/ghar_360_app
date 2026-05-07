// ------------- BASE URL ---------------
const String baseUrl = "http://10.0.2.2:8090";

// ------------- AUTH ROUTES ------------
final Uri loginUrl = Uri.parse("$baseUrl/auth/login");
final Uri logoutUrl = Uri.parse("$baseUrl/auth/logout");

// ------------- PROPERTIES ROUTES ------------
final Uri propertiesUrl = Uri.parse("$baseUrl/api/properties/my");


