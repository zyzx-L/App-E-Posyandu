// lib/features/bidan/models/schedule_model.dart

class ScheduleModel {
  final String id;
  final String childName;
  final DateTime appointmentTime;
  final String notes;
  final String? parentName;

  ScheduleModel({
    required this.id,
    required this.childName,
    required this.appointmentTime,
    this.notes = '',
    this.parentName,
  });

  factory ScheduleModel.fromJson(Map<String, dynamic> json) {
    return ScheduleModel(
      id: json['id']?.toString() ?? '',
      childName: json['child_name'] ?? json['nama_anak'] ?? 'Anak',
      appointmentTime: DateTime.parse(json['appointment_time'] ??
          json['tanggal'] ??
          DateTime.now().toIso8601String()),
      notes: json['notes'] ?? json['catatan'] ?? '',
      parentName: json['parent_name'] ?? json['nama_orangtua'],
    );
  }

  String get formattedDate =>
      '${appointmentTime.day} ${_getMonthName(appointmentTime.month)} ${appointmentTime.year}';
  String get formattedTime =>
      '${appointmentTime.hour.toString().padLeft(2, '0')}:${appointmentTime.minute.toString().padLeft(2, '0')}';

  String _getMonthName(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des'
    ];
    return months[month - 1];
  }
}
