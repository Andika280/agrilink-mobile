import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/edukasi_models.dart';
import '../../services/edukasi_service.dart';

class EdukasiFormPage extends StatefulWidget {
  final EdukasiModel? edukasi;
  final String defaultPenulis;

  const EdukasiFormPage({
    super.key,
    this.edukasi,
    this.defaultPenulis = 'Admin Agrilink',
  });

  @override
  State<EdukasiFormPage> createState() => _EdukasiFormPageState();
}

class _EdukasiFormPageState extends State<EdukasiFormPage> {
  static const int _maxImageBytes = 2 * 1024 * 1024;
  static const Set<String> _allowedExtensions = {'jpg', 'jpeg', 'png'};

  final _formKey = GlobalKey<FormState>();
  final EdukasiService _edukasiService = EdukasiService();
  final ImagePicker _picker = ImagePicker();

  // CATATAN: Cocokkan 'Hama' dan 'Pengendalian Hama' dengan isi kolom
  // kategori di database backend Laravel sebelum menghapus salah satunya.
  final List<String> _kategoriOptions = [
    'Budidaya',
    'Hama',
    'Pengendalian Hama',
    'Pupuk & Tanah',
    'Teknik Tanam',
    'Pascapanen',
    'Bisnis',
    'Teknologi Tani',
  ];

  late final TextEditingController _judulController;
  late final TextEditingController _ringkasanController;
  late final TextEditingController _kontenController;
  late final TextEditingController _penulisController;
  late final TextEditingController _sumberController;
  late final TextEditingController _videoUrlController;

  late String _selectedKategori;
  XFile? _pickedXFile;
  bool _isSubmitting = false;

  bool get _isEditMode => widget.edukasi != null;

  @override
  void initState() {
    super.initState();
    final item = widget.edukasi;
    _judulController = TextEditingController(text: item?.judul ?? '');
    _ringkasanController = TextEditingController(text: item?.ringkasan ?? '');
    _kontenController = TextEditingController(text: item?.konten ?? '');
    _penulisController = TextEditingController(
      text: (item?.penulis.trim().isNotEmpty ?? false)
          ? item!.penulis.trim()
          : widget.defaultPenulis,
    );
    _sumberController = TextEditingController(text: item?.sumber ?? '');
    _videoUrlController = TextEditingController(text: item?.videoUrl ?? '');

    final rawKategori = item?.kategori.trim() ?? '';
    if (rawKategori.isNotEmpty) {
      final matchIndex = _kategoriOptions.indexWhere(
        (k) => k.toLowerCase() == rawKategori.toLowerCase(),
      );
      if (matchIndex != -1) {
        _selectedKategori = _kategoriOptions[matchIndex];
      } else {
        _kategoriOptions.insert(0, rawKategori);
        _selectedKategori = rawKategori;
      }
    } else {
      _selectedKategori = _kategoriOptions.first;
    }
  }

  @override
  void dispose() {
    _judulController.dispose();
    _ringkasanController.dispose();
    _kontenController.dispose();
    _penulisController.dispose();
    _sumberController.dispose();
    _videoUrlController.dispose();
    super.dispose();
  }

  bool _isValidNetworkImage(String url) {
    final trimmed = url.trim();
    if (trimmed.isEmpty) return false;
    final lower = trimmed.toLowerCase();
    if (!lower.startsWith('http://') && !lower.startsWith('https://')) {
      return false;
    }
    final uri = Uri.tryParse(trimmed);
    if (uri == null || uri.host.isEmpty) return false;
    if (lower.contains('placehold.co') ||
        lower.contains('via.placeholder.com') ||
        uri.path.toLowerCase().endsWith('.svg') ||
        lower.endsWith('.svg')) {
      return false;
    }
    return true;
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? picked = await _picker.pickImage(
        source: source,
        maxWidth: 1280,
        maxHeight: 1280,
        imageQuality: 85,
      );
      if (picked == null) return;

      final fileName = picked.name.trim().isNotEmpty ? picked.name : picked.path;
      final cleanName = fileName.split('?').first.toLowerCase();
      final dotIndex = cleanName.lastIndexOf('.');
      final ext = dotIndex != -1 ? cleanName.substring(dotIndex + 1) : '';
      final mime = picked.mimeType?.toLowerCase();
      final bool validMime =
          mime == 'image/jpeg' || mime == 'image/jpg' || mime == 'image/png';
      final bool validExt = _allowedExtensions.contains(ext);

      if (!validExt && !(ext.isEmpty && validMime)) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Format gambar harus JPG, JPEG, atau PNG.'),
            backgroundColor: Colors.red.shade700,
          ),
        );
        return;
      }

      final fileSize = await picked.length();
      if (fileSize > _maxImageBytes) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Ukuran gambar maksimal 2 MB.'),
            backgroundColor: Colors.red.shade700,
          ),
        );
        return;
      }

      if (!mounted) return;
      setState(() {
        _pickedXFile = picked;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memilih gambar: $e')),
      );
    }
  }

  void _showImageSourceSheet() {
    if (_isSubmitting) return;
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Pilih Sumber Gambar Cover',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 8),
              ListTile(
                leading:
                    const Icon(Icons.photo_library, color: Color(0xFF2E7D32)),
                title: const Text('Pilih dari Galeri'),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickImage(ImageSource.gallery);
                },
              ),
              if (!kIsWeb)
                ListTile(
                  leading:
                      const Icon(Icons.camera_alt, color: Color(0xFFFF9800)),
                  title: const Text('Ambil Foto Kamera'),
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
    if (_isSubmitting) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSubmitting = true;
    });

    final response = _isEditMode
        ? await _edukasiService.updateEdukasi(
            id: widget.edukasi!.id,
            judul: _judulController.text.trim(),
            kategori: _selectedKategori.trim(),
            ringkasan: _ringkasanController.text.trim(),
            konten: _kontenController.text.trim(),
            penulis: _penulisController.text.trim(),
            sumber: _sumberController.text.trim(),
            videoUrl: _videoUrlController.text.trim(),
            imageXFile: _pickedXFile,
          )
        : await _edukasiService.createEdukasi(
            judul: _judulController.text.trim(),
            kategori: _selectedKategori.trim(),
            ringkasan: _ringkasanController.text.trim(),
            konten: _kontenController.text.trim(),
            penulis: _penulisController.text.trim(),
            sumber: _sumberController.text.trim(),
            videoUrl: _videoUrlController.text.trim(),
            imageXFile: _pickedXFile,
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
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
        title: Text(
          _isEditMode ? 'Edit Materi Edukasi' : 'Tambah Materi Edukasi',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // UPLOAD COVER MATERI
            GestureDetector(
              onTap: _isSubmitting ? null : _showImageSourceSheet,
              child: Container(
                height: 170,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: const Color(0xFF2E7D32).withValues(alpha: 0.4),
                    width: 1.5,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: _buildImagePreview(),
              ),
            ),
            const SizedBox(height: 16),

            // JUDUL
            _buildInputCard(
              children: [
                TextFormField(
                  controller: _judulController,
                  enabled: !_isSubmitting,
                  decoration: _inputDecoration(
                    label: 'Judul Materi *',
                    hint: 'Contoh: Cara Mengatasi Hama Kutu Daun pada Cabai',
                    icon: Icons.title,
                  ),
                  validator: (val) => (val == null || val.trim().isEmpty)
                      ? 'Judul materi wajib diisi'
                      : null,
                ),
                const SizedBox(height: 14),

                // KATEGORI
                DropdownButtonFormField<String>(
                  initialValue: _selectedKategori,
                  decoration: _inputDecoration(
                    label: 'Kategori *',
                    hint: 'Pilih kategori',
                    icon: Icons.category_outlined,
                  ),
                  items: _kategoriOptions
                      .map((k) => DropdownMenuItem(value: k, child: Text(k)))
                      .toList(),
                  onChanged: _isSubmitting
                      ? null
                      : (val) {
                          if (val != null) {
                            setState(() => _selectedKategori = val);
                          }
                        },
                ),
                const SizedBox(height: 14),

                // RINGKASAN
                TextFormField(
                  controller: _ringkasanController,
                  enabled: !_isSubmitting,
                  maxLines: 2,
                  decoration: _inputDecoration(
                    label: 'Ringkasan Singkat *',
                    hint: 'Tulis ringkasan inti materi edukasi...',
                    icon: Icons.short_text,
                  ),
                  validator: (val) => (val == null || val.trim().isEmpty)
                      ? 'Ringkasan wajib diisi'
                      : null,
                ),
                const SizedBox(height: 14),

                // KONTEN LENGKAP
                TextFormField(
                  controller: _kontenController,
                  enabled: !_isSubmitting,
                  maxLines: 6,
                  decoration: _inputDecoration(
                    label: 'Isi Materi Lengkap *',
                    hint: 'Tuliskan panduan atau langkah-langkah lengkap...',
                    icon: Icons.article_outlined,
                  ),
                  validator: (val) => (val == null || val.trim().isEmpty)
                      ? 'Isi konten wajib diisi'
                      : null,
                ),
              ],
            ),
            const SizedBox(height: 14),

            // INFORMASI TAMBAHAN (PENULIS, SUMBER, VIDEO)
            _buildInputCard(
              children: [
                TextFormField(
                  controller: _penulisController,
                  enabled: !_isSubmitting,
                  decoration: _inputDecoration(
                    label: 'Penulis *',
                    hint: 'Admin Agrilink',
                    icon: Icons.person_outline,
                  ),
                  validator: (val) => (val == null || val.trim().isEmpty)
                      ? 'Nama penulis wajib diisi'
                      : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _sumberController,
                  enabled: !_isSubmitting,
                  decoration: _inputDecoration(
                    label: 'Sumber Referensi (Opsional)',
                    hint: 'Contoh: Balai Penyuluhan Pertanian',
                    icon: Icons.menu_book_outlined,
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _videoUrlController,
                  enabled: !_isSubmitting,
                  keyboardType: TextInputType.url,
                  decoration: _inputDecoration(
                    label: 'Link Video YouTube (Opsional)',
                    hint: 'https://www.youtube.com/watch?v=...',
                    icon: Icons.play_circle_outline,
                  ),
                  validator: (val) {
                    final trimmed = val?.trim() ?? '';
                    if (trimmed.isEmpty) return null;
                    final uri = Uri.tryParse(trimmed);
                    final scheme = uri?.scheme.toLowerCase();
                    final isValidScheme = scheme == 'http' || scheme == 'https';
                    if (uri == null || !isValidScheme || uri.host.isEmpty) {
                      return 'URL video harus diawali http:// atau https://';
                    }
                    return null;
                  },
                ),
              ],
            ),
            const SizedBox(height: 22),

            // TOMBOL SIMPAN
            SizedBox(
              height: 50,
              child: ElevatedButton.icon(
                onPressed: _isSubmitting ? null : _submitForm,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF9800),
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
                    : const Icon(Icons.save_outlined),
                label: Text(
                  _isSubmitting
                      ? 'Menyimpan...'
                      : (_isEditMode
                          ? 'Simpan Perubahan'
                          : 'Publikasikan Materi'),
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildImagePreview() {
    if (_pickedXFile != null) {
      return Stack(
        fit: StackFit.expand,
        children: [
          kIsWeb
              ? Image.network(
                  _pickedXFile!.path,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => _buildEmptyImagePlaceholder(),
                )
              : Image.file(
                  File(_pickedXFile!.path),
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => _buildEmptyImagePlaceholder(),
                ),
          Positioned(
            top: 8,
            right: 8,
            child: Material(
              color: Colors.black87,
              shape: const CircleBorder(),
              child: IconButton(
                onPressed: _isSubmitting
                    ? null
                    : () {
                        setState(() {
                          _pickedXFile = null;
                        });
                      },
                tooltip: 'Hapus gambar pilihan',
                constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
                padding: const EdgeInsets.all(6),
                icon: const Icon(Icons.close, color: Colors.white, size: 18),
              ),
            ),
          ),
          Positioned(
            bottom: 8,
            right: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.black87,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'Ketuk untuk ganti foto',
                style: TextStyle(color: Colors.white, fontSize: 11.5),
              ),
            ),
          ),
        ],
      );
    }

    if (_isEditMode) {
      final existingImageUrl = widget.edukasi!.fotoUrl.trim();
      if (_isValidNetworkImage(existingImageUrl)) {
        return Stack(
          fit: StackFit.expand,
          children: [
            Image.network(
              existingImageUrl,
              webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => _buildEmptyImagePlaceholder(),
            ),
            Positioned(
              bottom: 8,
              right: 8,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.black87,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'Ketuk untuk ganti foto',
                  style: TextStyle(color: Colors.white, fontSize: 11.5),
                ),
              ),
            ),
          ],
        );
      }
    }

    return _buildEmptyImagePlaceholder();
  }

  Widget _buildEmptyImagePlaceholder() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.add_photo_alternate_outlined,
            size: 42, color: Color(0xFF2E7D32)),
        const SizedBox(height: 8),
        const Text(
          'Upload Foto Cover Materi (Opsional)',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: Color(0xFF2E7D32),
            fontSize: 13.5,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          'Format JPG/JPEG/PNG maks. 2 MB',
          style: TextStyle(fontSize: 11.5, color: Colors.grey.shade600),
        ),
      ],
    );
  }

  Widget _buildInputCard({required List<Widget> children}) {
    return Card(
      color: Colors.white,
      elevation: 1.5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(children: children),
      ),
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
      prefixIcon: Icon(icon, color: const Color(0xFF2E7D32)),
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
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
        borderSide: const BorderSide(color: Color(0xFF2E7D32), width: 1.5),
      ),
    );
  }
}