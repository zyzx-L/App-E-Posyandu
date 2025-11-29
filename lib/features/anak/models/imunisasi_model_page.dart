// file: lib/features/anak/models/imunisasi_model.dart (Baru)

class ImunisasiModel {
  final String imunisasiName;
  final DateTime scheduleDate;
  final bool isCompleted;

  ImunisasiModel({
    required this.imunisasiName,
    required this.scheduleDate,
    required this.isCompleted,
  });

  factory ImunisasiModel.fromJson(Map<String, dynamic> json) {
    return ImunisasiModel(
      imunisasiName: json['imunisasi_name'] as String,
      scheduleDate: DateTime.parse(json['schedule_date'] as String),
      isCompleted: json['is_completed'] as bool,
    );
  }
}
