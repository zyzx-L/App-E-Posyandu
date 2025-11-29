// file: lib/features/anak/models/anak_model.dart

class AnakModel {
  final String? id;
  final String namaAnak; // agar cocok dengan child.namaAnak di UI
  final DateTime tanggalLahir;
  final String jenisKelamin;
  final String? posyanduTerdaftar;

  // Data awal lahir
  final double beratLahirKg;
  final double tinggiLahirCm;

  // Data kondisi terkini (untuk ditampilkan di KMS)
  final double beratBadan; // agar cocok dengan child.beratBadan
  final double tinggiBadan; // agar cocok dengan child.tinggiBadan

  AnakModel({
    this.id,
    required this.namaAnak,
    required this.tanggalLahir,
    required this.jenisKelamin,
    this.posyanduTerdaftar,
    required this.beratLahirKg,
    required this.tinggiLahirCm,
    required this.beratBadan,
    required this.tinggiBadan,
  });

  // --------------------------
  // PARSING DARI DATABASE
  // --------------------------
  factory AnakModel.fromJson(Map<String, dynamic> json) {
    return AnakModel(
      id: json['id'] as String?,
      namaAnak: json['nama_lengkap'], // mapping dari kolom database

      tanggalLahir: DateTime.parse(json['tanggal_lahir']).toLocal(),
      jenisKelamin: json['jenis_kelamin'],

      posyanduTerdaftar: json['posyandu_terdaftar'],

      // Data lahir
      beratLahirKg: (json['berat_lahir_kg'] as num).toDouble(),
      tinggiLahirCm: (json['tinggi_lahir_cm'] as num).toDouble(),

      // Data kondisi terkini — Sesuaikan kolom Supabase
      beratBadan: (json['berat_badan'] as num?)?.toDouble() ?? 0,
      tinggiBadan: (json['tinggi_badan'] as num?)?.toDouble() ?? 0,
    );
  }

  // --------------------------
  // UNTUK INSERT/UPDATE
  // --------------------------
  Map<String, dynamic> toJson() {
    return {
      'nama_lengkap': namaAnak,
      'tanggal_lahir': tanggalLahir.toIso8601String().split('T').first,
      'jenis_kelamin': jenisKelamin,
      'posyandu_terdaftar': posyanduTerdaftar,
      'berat_lahir_kg': beratLahirKg,
      'tinggi_lahir_cm': tinggiLahirCm,

      // kolom harus ada di Supabase
      'berat_badan': beratBadan,
      'tinggi_badan': tinggiBadan,
    };
  }
}
