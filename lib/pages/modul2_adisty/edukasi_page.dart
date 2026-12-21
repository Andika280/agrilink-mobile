import 'package:flutter/material.dart';

import '../../models/edukasi_models.dart';
import '../../services/auth_service.dart';
import '../../services/edukasi_service.dart';
import 'edukasi_detail_page.dart';
import 'edukasi_form_page.dart';

class EdukasiPage extends StatefulWidget {
  const EdukasiPage({super.key});

  @override
  State<EdukasiPage> createState() => _EdukasiPageState();
}

class _EdukasiPageState extends State<EdukasiPage> {
  final EdukasiService _service = EdukasiService();
  List<EdukasiModel> _items = [];
  bool _isAdmin = false;
  bool _isLoading = true;
  String _emptyMessage = '';
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  String _kategori = 'Semua';

  List<String> get _kategoriList =>
      {'Semua', ..._items.map((e) => e.kategori)}.toList();

  List<EdukasiModel> get _filtered {
    final q = _query.trim().toLowerCase();
    return _items.where((e) {
      final cocokKategori = _kategori == 'Semua' || e.kategori == _kategori;
      final cocokCari =
          q.isEmpty ||
          e.judul.toLowerCase().contains(q) ||
          e.ringkasan.toLowerCase().contains(q);
      return cocokKategori && cocokCari;
    }).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final user = await AuthService().getCurrentUser();
    final result = await _service.getEdukasiList();
    if (!mounted) return;
    setState(() {
      _isAdmin = user?.isAdmin ?? false;
      _items = result.items;
      _emptyMessage = result.success ? 'Belum ada materi.' : result.message;
      _isLoading = false;
      if (!_kategoriList.contains(_kategori)) _kategori = 'Semua';
    });
  }

  Future<void> _openForm([EdukasiModel? item]) async {
    final saved = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => EdukasiFormPage(edukasi: item)),
    );
    if (saved == true) _load();
  }

  Future<void> _delete(EdukasiModel item) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Materi'),
        content: Text('Yakin ingin menghapus "${item.judul}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final result = await _service.deleteEdukasi(item.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(result.message)));
    if (result.success) _load();
  }

  Widget _fallback() => Container(
    color: const Color(0xFFE8F5E9),
    alignment: Alignment.center,
    child: const Icon(Icons.menu_book, size: 44, color: Color(0xFF2E7D32)),
  );

  Widget _card(EdukasiModel item) {
    final adaVideo = (item.videoUrl ?? '').isNotEmpty;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Card(
          margin: const EdgeInsets.only(bottom: 16),
          color: Colors.white,
          elevation: 2,
          shadowColor: Colors.black26,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    EdukasiDetailPage(edukasiId: item.id, initialData: item),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Thumbnail 16:9
                AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      item.thumbnailUrl.isEmpty
                          ? _fallback()
                          : Image.network(
                              item.thumbnailUrl,
                              webHtmlElementStrategy:
                                  WebHtmlElementStrategy.fallback,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => _fallback(),
                            ),
                      if (adaVideo)
                        const Center(
                          child: CircleAvatar(
                            radius: 22,
                            backgroundColor: Colors.black54,
                            child: Icon(
                              Icons.play_arrow,
                              size: 28,
                              color: Colors.white,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                // Avatar, judul, dan info
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 4, 14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const CircleAvatar(
                        radius: 18,
                        backgroundColor: Color(0xFF2E7D32),
                        child: Icon(Icons.eco, size: 20, color: Colors.white),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.judul,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                height: 1.3,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${item.kategori} • ${item.ringkasan}',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12.5,
                                height: 1.4,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (_isAdmin)
                        PopupMenuButton<String>(
                          padding: EdgeInsets.zero,
                          onSelected: (v) =>
                              v == 'edit' ? _openForm(item) : _delete(item),
                          itemBuilder: (_) => const [
                            PopupMenuItem(value: 'edit', child: Text('Edit')),
                            PopupMenuItem(value: 'hapus', child: Text('Hapus')),
                          ],
                        )
                      else
                        const SizedBox(width: 8),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final page = Column(
      children: [
        // Header Banner BgEdukasi.jpg
        ClipRRect(
          borderRadius: const BorderRadius.only(
            bottomLeft: Radius.circular(22),
            bottomRight: Radius.circular(22),
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: Image.asset(
                  'assets/images/BgEdukasi.jpg',
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) =>
                      Container(color: const Color(0xFF2E7D32)),
                ),
              ),
              Positioned.fill(
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0x331B5E20), Color(0xB31B5E20)],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 22, 18, 16),
                child: SizedBox(
                  width: double.infinity,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Pusat Video Edukasi',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Pelajari teknik bertani modern dan manajemen bisnis pertanian.',
                        style: TextStyle(fontSize: 12.5, color: Colors.white70),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: _searchController,
                        onChanged: (v) => setState(() => _query = v),
                        decoration: InputDecoration(
                          hintText: 'Cari materi edukasi...',
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: _query.isEmpty
                              ? null
                              : IconButton(
                                  icon: const Icon(Icons.clear),
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() => _query = '');
                                  },
                                ),
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: EdgeInsets.zero,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: _kategoriList
                              .map(
                                (k) => Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: ChoiceChip(
                                    label: Text(k),
                                    selected: _kategori == k,
                                    selectedColor: Colors.orange,
                                    backgroundColor: Colors.white,
                                    onSelected: (_) =>
                                        setState(() => _kategori = k),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        // Daftar Kartu Edukasi
        Expanded(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
                    children: _filtered.isEmpty
                        ? [
                            Center(
                              child: Text(
                                _items.isEmpty
                                    ? _emptyMessage
                                    : 'Materi tidak ditemukan.',
                              ),
                            ),
                          ]
                        : _filtered.map(_card).toList(),
                  ),
                ),
        ),
      ],
    );

    return Scaffold(
      body: page,
      floatingActionButton: _isAdmin
          ? FloatingActionButton.extended(
              onPressed: () => _openForm(),
              backgroundColor: const Color(0xFF2E7D32),
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add),
              label: const Text('Tambah Materi'),
            )
          : null,
    );
}
}