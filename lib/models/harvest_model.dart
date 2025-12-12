class HarvestModel {
  final String id;
  final String petani;
  final double berat;
  final String kualitas;
  final double rendemen;

  HarvestModel({
    required this.id,
    required this.petani,
    required this.berat,
    required this.kualitas,
    required this.rendemen,
  });

  factory HarvestModel.fromJson(Map<String, dynamic> json) {
    return HarvestModel(
      // --- PERBAIKAN DI SINI ---
      // Kita coba cari 'id' (kecil). Kalau tidak ada, cari 'ID' (besar).
      // Lalu ubah jadi String.
      id: (json['id'] ?? json['ID']).toString(),

      petani: json['petani'],
      // Pastikan berat aman (int/double/string)
      berat: double.parse(json['berat'].toString()),
      kualitas: json['kualitas'],
      // Pastikan rendemen aman
      rendemen: double.parse(json['rendemen'].toString()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'petani': petani,
      'berat': berat,
      'kualitas': kualitas,
      'rendemen': rendemen,
    };
  }
}