// file: lib/features/stok_vitamin/models/stok_model.dart

class StokModel {
  final String id;
  final String name;
  final String category;
  final int quantity;
  final int lowThreshold;

  StokModel({
    required this.id,
    required this.name,
    required this.category,
    required this.quantity,
    required this.lowThreshold,
  });

  factory StokModel.fromJson(Map<String, dynamic> json) {
    return StokModel(
      id: json['id'] as String,
      name: json['name'] as String,
      category: json['category'] as String,
      quantity: json['quantity'] as int,
      lowThreshold: json['low_threshold'] as int,
    );
  }

  // Getter untuk menentukan status
  String get status {
    if (quantity <= 0) return 'Habis';
    if (quantity <= lowThreshold) return 'Stok Rendah';
    return 'Tersedia';
  }
}
