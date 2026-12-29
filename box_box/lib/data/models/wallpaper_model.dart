class WallpaperModel {
  final String id;
  final String title;
  final String category;
  final String team;
  final String imageUrl;
  final String thumbnailUrl;
  final int width;
  final int height;
  final String format;
  final int bytes;
  final int downloads;
  final bool isFeatured;
  final DateTime createdAt;

  const WallpaperModel({
    required this.id,
    required this.title,
    required this.category,
    required this.team,
    required this.imageUrl,
    required this.thumbnailUrl,
    required this.width,
    required this.height,
    required this.format,
    required this.bytes,
    required this.downloads,
    required this.isFeatured,
    required this.createdAt,
  });

  String get resolutionLabel {
    final maxDim = width > height ? width : height;
    if (maxDim >= 3200) return '4K';
    if (maxDim >= 2200) return '2K';
    if (maxDim >= 1200) return 'HD';
    return 'STD';
  }

  String get formattedSize {
    if (bytes <= 0) return '';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).round()} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  WallpaperModel copyWith({int? downloads}) => WallpaperModel(
    id: id,
    title: title,
    category: category,
    team: team,
    imageUrl: imageUrl,
    thumbnailUrl: thumbnailUrl,
    width: width,
    height: height,
    format: format,
    bytes: bytes,
    downloads: downloads ?? this.downloads,
    isFeatured: isFeatured,
    createdAt: createdAt,
  );

  factory WallpaperModel.fromJson(Map<String, dynamic> json) {
    final imageUrl = (json['imageUrl'] ?? '') as String;
    return WallpaperModel(
      id: (json['_id'] ?? json['id'] ?? '') as String,
      title: (json['title'] ?? 'F1 Wallpaper') as String,
      category: (json['category'] ?? 'Cars') as String,
      team: (json['team'] ?? '') as String,
      imageUrl: imageUrl,
      thumbnailUrl: (json['thumbnailUrl'] ?? imageUrl) as String,
      width: (json['width'] as num?)?.toInt() ?? 0,
      height: (json['height'] as num?)?.toInt() ?? 0,
      format: (json['format'] ?? 'jpg') as String,
      bytes: (json['bytes'] as num?)?.toInt() ?? 0,
      downloads: (json['downloads'] as num?)?.toInt() ?? 0,
      isFeatured: json['isFeatured'] == true,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'] as String) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
    '_id': id,
    'title': title,
    'category': category,
    'team': team,
    'imageUrl': imageUrl,
    'thumbnailUrl': thumbnailUrl,
    'width': width,
    'height': height,
    'format': format,
    'bytes': bytes,
    'downloads': downloads,
    'isFeatured': isFeatured,
    'createdAt': createdAt.toIso8601String(),
  };
}
