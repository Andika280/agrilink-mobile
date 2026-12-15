import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../models/product_model.dart';

class ProductDetailPage extends StatelessWidget {
  final ProductModel product;

  const ProductDetailPage({
    super.key,
    required this.product,
  });

  String _formatNomorWa(String rawPhone) {
    String digits = rawPhone.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.startsWith('0')) {
      digits = '62${digits.substring(1)}';
    }
    return digits;
  }

  Future<void> _hubungiPenjualViaWa(BuildContext context) async {
    final nomorWa = _formatNomorWa(product.noWaPetani);
    if (nomorWa.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nomor WhatsApp penjual belum tersedia.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final pesan =
        'Halo ${product.namaPetani}, saya tertarik dengan produk *${product.namaProduk}* di Agrilink ID. Stok masih ada?';
    final waUri = Uri.parse(
      'https://wa.me/$nomorWa?text=${Uri.encodeComponent(pesan)}',
    );

    final berhasil = await launchUrl(
      waUri,
      mode: LaunchMode.externalApplication,
    );

    if (!berhasil && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tidak dapat membuka aplikasi WhatsApp.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Komoditas'),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Foto Produk
            Container(
              width: double.infinity,
              height: 240,
              color: Colors.grey.shade200,
              child: Image.network(
                product.fotoUrl,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.eco, size: 54, color: Colors.green.shade300),
                        const SizedBox(height: 6),
                        Text(
                          product.namaProduk,
                          style: TextStyle(color: Colors.grey.shade600),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Kategori & Status Stok
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8F5E9),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          product.kategori,
                          style: const TextStyle(
                            color: Color(0xFF2E7D32),
                            fontWeight: FontWeight.w600,
                            fontSize: 12.5,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: product.isTersedia
                              ? const Color(0xFF2E7D32)
                              : Colors.red.shade700,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          product.isTersedia ? 'Tersedia' : 'Tidak Tersedia',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Nama & Harga Produk
                  Text(
                    product.namaProduk,
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1F2937),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        product.formattedHarga,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2E7D32),
                        ),
                      ),
                      const Text(
                        ' /kg',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Info Stok & Tanggal Posting
                  Row(
                    children: [
                      const Icon(Icons.inventory_2_outlined,
                          size: 18, color: Colors.black54),
                      const SizedBox(width: 6),
                      Text(
                        'Stok: ${product.stok} kg',
                        style: const TextStyle(fontSize: 13.5),
                      ),
                      const SizedBox(width: 18),
                      const Icon(Icons.calendar_today_outlined,
                          size: 16, color: Colors.black54),
                      const SizedBox(width: 6),
                      Text(
                        product.tanggalPosting,
                        style: const TextStyle(fontSize: 13.5),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Kartu Informasi Penjual
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF4F7F4),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildInfoRow(
                          Icons.person_outline,
                          'Penjual',
                          product.namaPetani,
                        ),
                        const SizedBox(height: 8),
                        _buildInfoRow(
                          Icons.location_on_outlined,
                          'Lokasi',
                          product.alamatPetani,
                        ),
                        const SizedBox(height: 8),
                        _buildInfoRow(
                          Icons.phone_android_outlined,
                          'WhatsApp',
                          product.noWaPetani.isNotEmpty
                              ? product.noWaPetani
                              : '-',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Deskripsi Produk
                  const Text(
                    'Deskripsi',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    product.deskripsi.isNotEmpty
                        ? product.deskripsi
                        : 'Tidak ada deskripsi tambahan untuk komoditas ini.',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade700,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: SizedBox(
            height: 50,
            child: ElevatedButton.icon(
              onPressed: () => _hubungiPenjualViaWa(context),
              icon: const Icon(Icons.chat_rounded),
              label: const Text(
                'Hubungi Penjual via WA',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF25D366), // Hijau khas WhatsApp
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: const Color(0xFF2E7D32)),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontSize: 13.5),
          ),
        ),
      ],
    );
  }
}