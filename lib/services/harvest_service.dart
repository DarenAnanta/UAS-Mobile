import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/harvest_model.dart';

class HarvestService {
  // ⚠️ PASTIKAN URL INI BENAR SESUAI MOCKAPI ANDA
  // Jangan ada garis miring (/) di paling belakang!
  static const String baseUrl = 'https://6932d964e5a9e342d2710fa8.mockapi.io/laporan';

  // GET (Read)
  Future<List<HarvestModel>> getHarvests() async {
    print("--- MULAI GET DATA ---");
    final response = await http.get(Uri.parse(baseUrl));

    print("Status GET: ${response.statusCode}");

    if (response.statusCode == 200) {
      List<dynamic> list = json.decode(response.body);
      // Debug: Cek apakah data yang ditarik punya ID?
      if (list.isNotEmpty) {
        print("Contoh Data Pertama: ${list.first}");
      }
      return list.map((e) => HarvestModel.fromJson(e)).toList();
    } else {
      throw Exception('Gagal ambil data');
    }
  }

  // POST (Create)
  Future<bool> addHarvest(HarvestModel data) async {
    print("--- MULAI ADD DATA ---");
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(data.toJson()),
    );
    print("Status ADD: ${response.statusCode}");
    return response.statusCode == 201;
  }

  // PUT (Update) - DENGAN DEBUG LENGKAP
  Future<bool> updateHarvest(String id, HarvestModel data) async {
    print("--- MULAI UPDATE DATA ---");
    print("ID yang mau diedit: '$id'"); // Cek apakah ID kosong?

    final url = '$baseUrl/$id';
    print("URL Tujuan: $url"); // Cek apakah URL-nya aneh?

    final response = await http.put(
      Uri.parse(url),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(data.toJson()),
    );

    print("Status UPDATE: ${response.statusCode}");
    print("Pesan Server: ${response.body}"); // Apa kata server?

    return response.statusCode == 200;
  }

  // DELETE (Hapus) - DENGAN DEBUG LENGKAP
  Future<bool> deleteHarvest(String id) async {
    print("--- MULAI DELETE DATA ---");
    print("ID yang mau dihapus: '$id'"); // Cek apakah ID kosong?

    final url = '$baseUrl/$id';
    print("URL Tujuan: $url");

    final response = await http.delete(Uri.parse(url));

    print("Status DELETE: ${response.statusCode}");
    print("Pesan Server: ${response.body}");

    return response.statusCode == 200;
  }
}