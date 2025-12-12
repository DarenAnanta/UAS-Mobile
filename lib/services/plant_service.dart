import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/plant_model.dart';

class PlantService {
  // GANTI URL INI DENGAN RESOURCE 'tanaman' MOCKAPI ANDA
  static const String baseUrl = 'https://6932d964e5a9e342d2710fa8.mockapi.io/tanaman';

  Future<List<PlantModel>> getPlants() async {
    final response = await http.get(Uri.parse(baseUrl));
    if (response.statusCode == 200) {
      List<dynamic> list = json.decode(response.body);
      return list.map((e) => PlantModel.fromJson(e)).toList();
    } else {
      throw Exception('Gagal ambil data tanaman');
    }
  }

  Future<bool> addPlant(PlantModel data) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(data.toJson()),
    );
    return response.statusCode == 201;
  }

  Future<bool> deletePlant(String id) async {
    final response = await http.delete(Uri.parse('$baseUrl/$id'));
    return response.statusCode == 200;
  }
}