import 'package:flutter/material.dart';
import '../../models/product_model.dart';
import '../../services/petani_produk_service.dart';
import 'jual_panen_form_page.dart';

class PetaniDashboardPage extends StatefulWidget {
  const PetaniDashboardPage({super.key});

  @override
  State<PetaniDashboardPage> createState() => _PetaniDashboardPageState();
}

class _PetaniDashboardPageState extends State<PetaniDashboardPage> {
  final PetaniProdukService _service = PetaniProdukService();
  List<ProductModel> _items = [];
  bool _isLoading = true;
  String _emptyMessage = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final result = await _service.getMyProducts();
    if (!mounted) return;
    setState(() {
      _items = result.items;
      _emptyMessage = result.success ? 'Belum ada produk.' : result.message;
      _isLoading = false;
    });
  }

  Future<void> _openForm([ProductModel? product]) async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      clipBehavior: Clip.antiAlias,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => FractionallySizedBox(
        heightFactor: 0.92,
        child: JualPanenFormPage(product: product),
      ),
    );
    if (saved == true) _load();
  }

  Future<void> _delete(ProductModel product) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Produk'),
        content: Text('Yakin ingin menghapus "${product.namaProduk}"?'),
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
    final result = await _service.deleteProduct(product.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(result.message)));
    if (result.success) _load();
  }

  Widget _stat(String label, int value, Color color) {
    return Expanded(
      child: Card(
        color: Colors.white,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            children: [
              Text(
                '$value',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              Text(label, style: const TextStyle(fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final aktif = _items.where((p) => p.isTersedia).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Petani'),
        backgroundColor: const Color(0xFF1B5E20),
        foregroundColor: Colors.white,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _load),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Produk'),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 80),
                children: [
                  Row(
                    children: [
                      _stat('Total Produk', _items.length,
                          const Color(0xFF2E7D32)),
                      _stat('Aktif', aktif, Colors.teal),
                      _stat('Habis', _items.length - aktif, Colors.red),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (_items.isEmpty) Center(child: Text(_emptyMessage)),
                  ..._items.map(
                          (p) => Card(
                            child: ListTile(
                              leading: Image.network(
                                p.fotoUrl,
                                webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
                                width: 56,
                                height: 56,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) =>
                                    const Icon(Icons.eco),
                              ),
                              title: Text(p.namaProduk),
                              subtitle: Text(
                                  '${p.formattedHarga}/kg • Stok: ${p.stok} kg'),
                              onTap: () => _openForm(p),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit,
                                        color: Colors.blue),
                                    onPressed: () => _openForm(p),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete,
                                        color: Colors.red),
                                    onPressed: () => _delete(p),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                ],
              ),
            ),
    );
  }
}