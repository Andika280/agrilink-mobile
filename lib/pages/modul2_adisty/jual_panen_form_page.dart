import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/product_model.dart';
import '../../services/petani_produk_service.dart';

class JualPanenFormPage extends StatefulWidget {
  final ProductModel? product;

  const JualPanenFormPage({
    super.key,
    this.product,
  });

  @override
  State<JualPanenFormPage> createState() => _JualPanenFormPageState();
}

class _JualPanenFormPageState extends State<JualPanenFormPage> {
  final _formKey = GlobalKey<FormState>();
  final PetaniProdukService _produkService = PetaniProdukService();
  final ImagePicker _picker = ImagePicker();

  late final TextEditingController _namaController;
  late final TextEditingController _hargaController;
  late final TextEditingController _stokController;
  late final TextEditingController _deskripsiController;

  final List<String> _kategoriOptions = [
    'Beras & Palawija',
    'Sayuran',
    'Buah-buahan',
    'Rempah & Herbal',
    'Hasil Perkebunan',
  ];

  String _selectedKategori = 'Beras & Palawija';
  XFile? _selectedImage;
  bool _isSubmitting = false;

  bool get _isEditMode => widget.product != null;

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    _namaController = TextEditingController(text: p?.namaProduk ?? '');
    _hargaController = TextEditingController(
      text: p != null ? p.harga.toInt().toString() : '',
    );
    _stokController = TextEditingController(
      text: p != null ? p.stok.toString() : '',
    );
    _deskripsiController = TextEditingController(text: p?.deskripsi ?? '');

    if (p != null && p.kategori.isNotEmpty) {
      if (!_kategoriOptions.contains(p.kategori)) {
        _kategoriOptions.add(p.kategori);
      }
      _selectedKategori = p.kategori;
    }
  }

  @override
  void dispose() {
    _namaController.dispose();
    _hargaController.dispose();
    _stokController.dispose();
    _deskripsiController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? picked = await _picker.pickImage(
        source: source,
        maxWidth: 1280,
        maxHeight: 1280,
        imageQuality: 80, // Menjaga ukuran file aman di bawah batas 2MB Laravel
      );
      if (picked != null && mounted) {
        setState(() {
          _selectedImage = picked;
        });
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memilih foto: $e')),
      );
    }
  }

  void _showImagePickerSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Pilih Sumber Foto Panen',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 10),
              ListTile(
                leading: const Icon(Icons.photo_library,
                    color: Color(0xFF2E7D32)),
                title: const Text('Pilih dari Galeri HP'),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickImage(ImageSource.gallery);
                },
              ),
              ListTile(
                leading:
                    const Icon(Icons.camera_alt, color: Color(0xFFFF9800)),
                title: const Text('Ambil Foto dengan Kamera'),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickImage(ImageSource.camera);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSubmitting = true;
    });

    final response = _isEditMode
        ? await _produkService.updateProduct(
            id: widget.product!.id,
            namaProduk: _namaController.text,
            kategori: _selectedKategori,
            harga: _hargaController.text,
            stok: _stokController.text,
            deskripsi: _deskripsiController.text,
            imageFile: _selectedImage,
          )
        : await _produkService.createProduct(
            namaProduk: _namaController.text,
            kategori: _selectedKategori,
            harga: _hargaController.text,
            stok: _stokController.text,
            deskripsi: _deskripsiController.text,
            imageFile: _selectedImage,
          );

    if (!mounted) return;
    setState(() {
      _isSubmitting = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(response.message),
        backgroundColor:
            response.success ? const Color(0xFF2E7D32) : Colors.red.shade700,
      ),
    );

    if (response.success) {
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool hasExistingRemoteImage = _isEditMode &&
        widget.product!.fotoUrl.isNotEmpty &&
        !widget.product!.fotoUrl.contains('placehold.co');

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
        title: Text(
          _isEditMode ? 'Edit Produk Panen' : 'Tambah Jual Panen',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // KARTU UPLOAD FOTO PRODUK
              Card(
                color: Colors.white,
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Foto Hasil Panen',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Format JPG/PNG/WEBP, maksimal 2 MB.',
                        style: TextStyle(
                            fontSize: 12, color: Colors.grey.shade600),
                      ),
                      const SizedBox(height: 12),
                      InkWell(
                        onTap: _isSubmitting ? null : _showImagePickerSheet,
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          height: 170,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: const Color(0xFF2E7D32)
                                  .withValues(alpha: 0.4),
                            ),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: _selectedImage != null
                              ? (kIsWeb
                                  ? Image.network(_selectedImage!.path,
webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
                                      fit: BoxFit.cover)
                                  : Image.file(File(_selectedImage!.path),
                                      fit: BoxFit.cover))
                              : (hasExistingRemoteImage
                                  ? Image.network(
                                      widget.product!.fotoUrl,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) =>
                                          _buildPlaceholderUpload(),
                                    )
                                  : _buildPlaceholderUpload()),
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed:
                              _isSubmitting ? null : _showImagePickerSheet,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF2E7D32),
                            side: const BorderSide(color: Color(0xFF2E7D32)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          icon: const Icon(Icons.add_a_photo_outlined, size: 18),
                          label: Text(
                            (_selectedImage != null || hasExistingRemoteImage)
                                ? 'Ganti Foto Produk'
                                : 'Pilih Foto Produk',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // KARTU FORM INPUT DETAIL PANEN
              Card(
                color: Colors.white,
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Informasi Produk Panen',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Nama Produk
                      TextFormField(
                        controller: _namaController,
                        textCapitalization: TextCapitalization.words,
                        decoration: _inputDecoration(
                          label: 'Nama Produk Panen *',
                          hint: 'Contoh: Beras Pandan Wangi Organik',
                          icon: Icons.grass,
                        ),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Nama produk wajib diisi';
                          }
                          if (val.trim().length > 255) {
                            return 'Nama produk maksimal 255 karakter';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),

                      // Kategori
                      DropdownButtonFormField<String>(
                        initialValue: _selectedKategori,
                        decoration: _inputDecoration(
                          label: 'Kategori Komoditas *',
                          hint: 'Pilih kategori',
                          icon: Icons.category_outlined,
                        ),
                        items: _kategoriOptions.map((cat) {
                          return DropdownMenuItem(
                            value: cat,
                            child: Text(cat),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setState(() {
                              _selectedKategori = val;
                            });
                          }
                        },
                        validator: (val) => (val == null || val.isEmpty)
                            ? 'Kategori wajib dipilih'
                            : null,
                      ),
                      const SizedBox(height: 14),

                      // Harga per Kg & Stok Kg (Responsif berdampingan)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 3,
                            child: TextFormField(
                              controller: _hargaController,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly
                              ],
                              decoration: _inputDecoration(
                                label: 'Harga /kg (Rp) *',
                                hint: '14000',
                                icon: Icons.payments_outlined,
                              ),
                              validator: (val) {
                                if (val == null || val.trim().isEmpty) {
                                  return 'Harga wajib diisi';
                                }
                                final parsed = num.tryParse(val.trim());
                                if (parsed == null || parsed < 0) {
                                  return 'Harga tidak valid';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            flex: 2,
                            child: TextFormField(
                              controller: _stokController,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly
                              ],
                              decoration: _inputDecoration(
                                label: 'Stok (kg) *',
                                hint: '50',
                                icon: Icons.scale_outlined,
                              ),
                              validator: (val) {
                                if (val == null || val.trim().isEmpty) {
                                  return 'Stok wajib diisi';
                                }
                                final parsed = int.tryParse(val.trim());
                                if (parsed == null || parsed < 0) {
                                  return 'Stok tidak valid';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Deskripsi
                      TextFormField(
                        controller: _deskripsiController,
                        maxLines: 4,
                        decoration: _inputDecoration(
                          label: 'Deskripsi Panen (Opsional)',
                          hint:
                              'Jelaskan kualitas panen, masa panen, atau minimal pemesanan...',
                          icon: Icons.description_outlined,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // TOMBOL SIMPAN
              SizedBox(
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _isSubmitting ? null : _submitForm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2E7D32),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: _isSubmitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.check_circle_outline),
                  label: Text(
                    _isSubmitting
                        ? 'Menyimpan Data...'
                        : (_isEditMode
                            ? 'Simpan Perubahan'
                            : 'Publikasikan Panen'),
                    style: const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlaceholderUpload() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(
          Icons.cloud_upload_outlined,
          size: 42,
          color: Color(0xFF2E7D32),
        ),
        const SizedBox(height: 8),
        Text(
          'Ketuk untuk unggah foto hasil panen',
          style: TextStyle(
            fontSize: 13,
            color: Colors.grey.shade700,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  InputDecoration _inputDecoration({
    required String label,
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon, color: const Color(0xFF2E7D32), size: 20),
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF2E7D32), width: 1.6),
      ),
    );
  }
}