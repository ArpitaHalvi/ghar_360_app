import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/property_model.dart';
import '../utils/urls.dart'; // Ensure propertyUrl is defined here

class PropertyService {
  static Future<List<PropertyModel>?> getDealerProperties(
    String token, {
    String propertyId = "",
    String city = "",
    String state = "",
    double? minPrice,
    double? maxPrice,
    int page = 0,
    int size = 10,
  }) async {
    try {
      final response = await http.post(
        propertiesUrl,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: jsonEncode({
          "propertyId": propertyId,
          "type": "",
          "ownerName": "",
          "city": city,
          "state": state,
          "locality": "",
          "minPrice": minPrice,
          "maxPrice": maxPrice,
          "startDate": null,
          "endDate": null,
          "isAdmin": "",
          "page": page,
          "size": size,
        }),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> body = jsonDecode(response.body);
        if (body['success'] == true) {
          List<dynamic> data = body['data'];
          return data.map((item) => PropertyModel.fromJson(item)).toList();
        }
      }
      return null;
    } catch (e) {
      print("API Error: $e");
      return null;
    }
  }
}