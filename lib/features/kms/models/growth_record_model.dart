class GrowthRecordModel {
  final String id;
  final String anakId;
  final double berat;
  final double tinggi;
  final double lingkarKepala;
  final DateTime tanggal;

  GrowthRecordModel({
    required this.id,
    required this.anakId,
    required this.berat,
    required this.tinggi,
    required this.lingkarKepala,
    required this.tanggal,
  });

  factory GrowthRecordModel.fromJson(Map<String, dynamic> json) {
    return GrowthRecordModel(
      id: json['id'],
      anakId: json['anak_id'],
      berat: (json['berat'] ?? 0).toDouble(),
      tinggi: (json['tinggi'] ?? 0).toDouble(),
      lingkarKepala: (json['lingkar_kepala'] ?? 0).toDouble(),
      tanggal: DateTime.parse(json['tanggal']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'anak_id': anakId,
      'berat': berat,
      'tinggi': tinggi,
      'lingkar_kepala': lingkarKepala,
      'tanggal': tanggal.toIso8601String(),
    };
  }
}
