class EdukasiModel {
  final int id;
  final String judul;
  final String kategori;
  final String ringkasan;
  final String konten;
  final String penulis;
  final String? sumber;
  final String? videoUrl;
  final String fotoUrl;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const EdukasiModel({
    required this.id,
    required this.judul,
    required this.kategori,
    required this.ringkasan,
    required this.konten,
    required this.penulis,
    this.sumber,
    this.videoUrl,
    this.fotoUrl = '',
    this.createdAt,
    this.updatedAt,
  });

  static const String _storageBaseUrl = 'https://agrilinkid.sikc.my.id/storage';

  /// Foto cover jika ada, kalau tidak pakai thumbnail YouTube.
  String get thumbnailUrl {
    if (fotoUrl.isNotEmpty && !fotoUrl.contains('placehold')) return fotoUrl;
    final match = RegExp(
      r'(?:youtu\.be/|youtube\.com/(?:watch\?(?:[^#\s]*&)?v=|shorts/|embed/|live/))([A-Za-z0-9_-]{11})',
    ).firstMatch(videoUrl ?? '');
    return match == null
        ? ''
        : 'https://img.youtube.com/vi/${match.group(1)}/hqdefault.jpg';
  }

  factory EdukasiModel.fromJson(Map<String, dynamic> json) {
    final rawSumber = json['sumber']?.toString().trim();
    final rawVideoUrl =
        (json['video_url'] ?? json['videoUrl'])?.toString().trim();
    final rawFoto = (json['foto_url'] ?? json['fotoUrl'] ?? json['foto'])
            ?.toString()
            .trim() ??
        '';

    return EdukasiModel(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      judul: json['judul']?.toString() ?? '',
      kategori: json['kategori']?.toString() ?? '',
      ringkasan: json['ringkasan']?.toString() ?? '',
      konten: json['konten']?.toString() ?? '',
      penulis: json['penulis']?.toString() ?? '',
      sumber: (rawSumber != null && rawSumber.isNotEmpty) ? rawSumber : null,
      videoUrl: (rawVideoUrl != null && rawVideoUrl.isNotEmpty)
          ? rawVideoUrl
          : null,
      fotoUrl: _normalizeImageUrl(rawFoto),
      createdAt: _parseDate(json['created_at'] ?? json['createdAt']),
      updatedAt: _parseDate(json['updated_at'] ?? json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'judul': judul,
      'kategori': kategori,
      'ringkasan': ringkasan,
      'konten': konten,
      'penulis': penulis,
      'sumber': sumber,
      'video_url': videoUrl,
      'foto_url': fotoUrl,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  static String _normalizeImageUrl(String raw) {
    if (raw.isEmpty) return '';
    final lower = raw.toLowerCase();
    if (lower.startsWith('http://') || lower.startsWith('https://')) {
      return raw;
    }
    var cleaned = raw.replaceFirst(RegExp(r'^/+'), '');
    if (cleaned.toLowerCase().startsWith('storage/')) {
      cleaned = cleaned.substring('storage/'.length);
    }
    return '$_storageBaseUrl/$cleaned';
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }
}