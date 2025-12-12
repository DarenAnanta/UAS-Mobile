class PlantModel {
  final String id;
  final String blok;
  final String varietas;
  final DateTime tanggalTanam;
  final double luas;

  PlantModel({
    required this.id,
    required this.blok,
    required this.varietas,
    required this.tanggalTanam,
    required this.luas,
  });

  // LOGIKA CERDAS 1: Hitung Umur dalam Bulan
  int get umurBulan {
    final now = DateTime.now();
    int months = (now.year - tanggalTanam.year) * 12 + now.month - tanggalTanam.month;
    if (now.day < tanggalTanam.day) months--;
    return months < 0 ? 0 : months;
  }

  // LOGIKA CERDAS 2: Hitung Progress Kematangan (Asumsi panen ideal 12 bulan)
  double get progress {
    double prog = umurBulan / 12.0;
    return prog > 1.0 ? 1.0 : prog;
  }

  // LOGIKA CERDAS 3: Prediksi Tanggal Panen (Tanggal Tanam + 1 Tahun)
  DateTime get estimasiPanen {
    return DateTime(tanggalTanam.year + 1, tanggalTanam.month, tanggalTanam.day);
  }

  factory PlantModel.fromJson(Map<String, dynamic> json) {
    return PlantModel(
      id: (json['id'] ?? json['ID']).toString(),
      blok: json['blok'],
      varietas: json['varietas'],
      // Parsing tanggal dari String ke DateTime
      tanggalTanam: DateTime.parse(json['tanggal_tanam']),
      luas: double.parse(json['luas'].toString()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'blok': blok,
      'varietas': varietas,
      'tanggal_tanam': tanggalTanam.toIso8601String(),
      'luas': luas,
    };
  }
}