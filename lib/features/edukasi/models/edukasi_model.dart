class EdukasiModel {
  final String id;
  final String title;
  final String description;
  final String contentUrl;
  final String creatorName;
  final String thumbnailUrl;

  EdukasiModel({
    required this.id,
    required this.title,
    required this.description,
    required this.contentUrl,
    required this.creatorName,
    required this.thumbnailUrl,
  });

  factory EdukasiModel.fromJson(Map<String, dynamic> json) {
    return EdukasiModel(
      id: json['id'] as String,
      title: json['title'] as String? ?? 'Edukasi Tanpa Judul',
      description: json['description'] as String? ?? '',
      contentUrl: json['content_url'] as String? ?? '',
      creatorName: json['creator_name'] as String? ?? 'Admin Posyandu',
      thumbnailUrl: json['thumbnail_url'] as String? ?? '',
    );
  }
}
