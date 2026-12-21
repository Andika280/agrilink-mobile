import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../models/edukasi_models.dart';
import '../../services/edukasi_service.dart';

class EdukasiDetailPage extends StatefulWidget {
  final int edukasiId;
  final EdukasiModel? initialData;

  const EdukasiDetailPage({
    super.key,
    required this.edukasiId,
    this.initialData,
  });

  @override
  State<EdukasiDetailPage> createState() => _EdukasiDetailPageState();
}

class _EdukasiDetailPageState extends State<EdukasiDetailPage> {
  final EdukasiService _edukasiService = EdukasiService();

  EdukasiModel? _edukasi;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _edukasi = widget.initialData;
    _fetchDetail();
  }

  Future<void> _fetchDetail() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final result = await _edukasiService.getEdukasiDetail(widget.edukasiId);

    if (!mounted) return;

    final bool hasNewItem = result.success && result.item != null;
    final String fallbackMessage = result.message.trim().isNotEmpty
        ? result.message.trim()
        : 'Gagal memuat detail materi edukasi. Silakan coba lagi.';

    setState(() {
      _isLoading = false;
      if (hasNewItem) {
        _edukasi = result.item;
      } else if (_edukasi == null) {
        _errorMessage = fallbackMessage;
      }
    });

    if (!hasNewItem && _edukasi != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(fallbackMessage),
          backgroundColor: Colors.red.shade700,
        ),
      );
    }
  }

  Future<void> _openVideoUrl(String rawUrl) async {
    final uri = Uri.tryParse(rawUrl.trim());
    final scheme = uri?.scheme.toLowerCase();
    final isValidScheme = scheme == 'http' || scheme == 'https';

    if (uri == null || !isValidScheme || uri.host.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tautan video tidak valid.')),
      );
      return;
    }

    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!launched && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tidak dapat membuka tautan video.')),
        );
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal membuka tautan video.')),
      );
    }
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

  Widget _buildFallbackBanner(String kategori) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF1B5E20),
            Color(0xFF2E7D32),
          ],
        ),
      ),
      alignment: Alignment.center,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.menu_book_rounded,
            size: 56,
            color: Colors.white,
          ),
          const SizedBox(height: 8),
          Text(
            kategori.trim().isNotEmpty
                ? kategori.trim()
                : 'Materi Edukasi Pertanian',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
        title: const Text(
          'Detail Materi Edukasi',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading && _edukasi == null) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF2E7D32)),
      );
    }

    if (_errorMessage != null && _edukasi == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline, size: 54, color: Colors.red.shade400),
              const SizedBox(height: 12),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _fetchDetail,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2E7D32),
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(Icons.refresh),
                label: const Text('Muat Ulang'),
              ),
            ],
          ),
        ),
      );
    }

    final item = _edukasi!;
    final String imageUrl = item.thumbnailUrl.trim();
    final bool hasValidImage = _isValidNetworkImage(imageUrl);
    final bool hasVideo =
        item.videoUrl != null && item.videoUrl!.trim().isNotEmpty;

    return RefreshIndicator(
      color: const Color(0xFF2E7D32),
      onRefresh: _fetchDetail,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // BANNER GAMBAR ARTIKEL
            SizedBox(
              height: 210,
              width: double.infinity,
              child: hasValidImage
                  ? Image.network(
                      imageUrl,
                      webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                          _buildFallbackBanner(item.kategori),
                    )
                  : _buildFallbackBanner(item.kategori),
            ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // BADGE KATEGORI
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F5E9),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      item.kategori,
                      style: const TextStyle(
                        color: Color(0xFF2E7D32),
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),

                  // JUDUL MATERI
                  Text(
                    item.judul,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0F172A),
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 10),

                  // PENULIS & SUMBER
                  Row(
                    children: [
                      const Icon(Icons.account_circle_outlined,
                          size: 18, color: Color(0xFF2E7D32)),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Oleh ${item.penulis}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey.shade700,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (item.sumber != null && item.sumber!.trim().isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.menu_book_outlined,
                            size: 17, color: Colors.grey),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Sumber: ${item.sumber}',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12.5,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],

                  // TOMBOL VIDEO PANDUAN (JIKA ADA video_url DI BACKEND)
                  if (hasVideo) ...[
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: ElevatedButton.icon(
                        onPressed: () => _openVideoUrl(item.videoUrl!),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFF9800),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: const Icon(Icons.play_circle_outline, size: 22),
                        label: const Text(
                          'Tonton Video Panduan',
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(height: 16),

                  // RINGKASAN (JIKA ADA)
                  if (item.ringkasan.trim().isNotEmpty) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F5E9).withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color:
                              const Color(0xFF2E7D32).withValues(alpha: 0.25),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Ringkasan Materi',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13.5,
                              color: Color(0xFF1B5E20),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            item.ringkasan,
                            style: const TextStyle(
                              fontSize: 13.5,
                              color: Color(0xFF1E293B),
                              height: 1.45,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],

                  // ISI ARTIKEL UTAMA
                  Card(
                    color: Colors.white,
                    elevation: 1.5,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: SelectableText(
                        item.konten.trim().isNotEmpty
                            ? item.konten
                            : 'Konten materi belum tersedia.',
                        style: const TextStyle(
                          fontSize: 14.5,
                          color: Color(0xFF1E293B),
                          height: 1.65,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}