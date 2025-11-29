class BidanModel {
  final String? id;
  final String userId;
  final String email;
  final String namaLengkap;
  final String? nomorBidan;
  final String? posyanduTerdaftar;
  final String? fotoUrl;

  BidanModel({
    this.id,
    required this.userId,
    required this.email,
    required this.namaLengkap,
    this.nomorBidan,
    this.posyanduTerdaftar,
    this.fotoUrl,
  });

  factory BidanModel.fromJson(Map<String, dynamic> json, String email) {
    return BidanModel(
      id: json['id'] as String?,
      userId: json['user_id'] as String,
      email: email,
      namaLengkap: json['nama_lengkap'] as String? ?? 'Nama Bidan',
      nomorBidan: json['nomor_bidan'] as String?,
      posyanduTerdaftar: json['posyandu_terdaftar'] as String?,
      fotoUrl: json['foto_url'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nama_lengkap': namaLengkap,
      'nomor_bidan': nomorBidan,
      'posyandu_terdaftar': posyanduTerdaftar,
      'foto_url': fotoUrl,
    };
  }
}
