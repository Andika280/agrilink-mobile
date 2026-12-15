import '../services/api_config.dart';

class ProductModel {
  final int id;
  final int userId;
  final String namaProduk;
  final String kategori;
  final int harga;
  final int stok;
  final String deskripsi;
  final String fotoUrl;
  final String namaPetani;
  final String noWaPetani;
  final String alamatPetani;
  final String tanggalPosting;

  ProductModel({
    required this.id,
    required this.userId,
    required this.namaProduk,
    required this.kategori,
    required this.harga,
    required this.stok,
    required this.deskripsi,
    required this.fotoUrl,
    required this.namaPetani,
    required this.noWaPetani,
    required this.alamatPetani,
    required this.tanggalPosting,
  });

  bool get isTersedia => stok > 0;

  String get formattedHarga {
    final angka = harga.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
    return 'Rp $angka';
  }

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    final petaniMap =
        json['petani'] is Map<String, dynamic> ? json['petani'] as Map<String, dynamic> : {};

    // Format tanggal sederhana dari created_at (YYYY-MM-DD)
    String tgl = '-';
    if (json['created_at'] != null) {
      final rawDate = json['created_at'].toString();
      tgl = rawDate.length >= 10 ? rawDate.substring(0, 10) : rawDate;
    }

    return ProductModel(
      id: int.tryParse(json['id'].toString()) ?? 0,
      userId: int.tryParse(
            (json['user_id'] ?? petaniMap['id'] ?? 0).toString(),
          ) ??
          0,
      namaProduk: (json['nama_produk'] ?? json['name'] ?? '').toString(),
      kategori: (json['kategori'] ?? json['category'] ?? 'Sayuran').toString(),
      harga: int.tryParse(double.tryParse((json['harga'] ?? 0).toString())?.toInt().toString() ?? '0') ?? 0,
      stok: int.tryParse((json['stok'] ?? json['stock'] ?? 0).toString()) ?? 0,
      deskripsi: (json['deskripsi'] ?? json['description'] ?? '').toString(),
      fotoUrl: ApiConfig.formatImageUrl(
        (json['foto_url'] ?? json['foto'] ?? json['image'] ?? '').toString(),
      ),
      namaPetani: (petaniMap['name'] ?? json['farmer_name'] ?? 'Petani Agrilink').toString(),
      noWaPetani: (petaniMap['no_wa'] ?? petaniMap['phone'] ?? json['farmer_phone'] ?? '').toString(),
      alamatPetani: (petaniMap['alamat'] ?? '-').toString(),
      tanggalPosting: tgl,
    );
  }
}