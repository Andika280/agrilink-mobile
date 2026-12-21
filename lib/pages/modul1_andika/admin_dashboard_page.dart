import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/product_model.dart';
import '../../models/user_model.dart';
import '../../services/admin_service.dart';
import '../../services/product_service.dart';

class AdminDashboardPage extends StatefulWidget {
  final UserModel currentUser;
  final VoidCallback onLogout;

  const AdminDashboardPage({
    super.key,
    required this.currentUser,
    required this.onLogout,
  });

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final ProductService _productService = ProductService();
  final AdminService _adminService = AdminService();

  bool _isLoading = true;
  List<ProductModel> _products = [];
  List<UserModel> _farmers = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (mounted) setState(() {});
    });
    _loadAllData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadAllData() async {
    setState(() {
      _isLoading = true;
    });

    final produkData = await _productService.getProducts();
    final petaniData = await _adminService.getPetaniList();

    if (!mounted) return;
    setState(() {
      _products = produkData;
      _farmers = petaniData;
      _isLoading = false;
    });
  }

  void _showSnack(String msg, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? Colors.red.shade700 : const Color(0xFF2E7D32),
      ),
    );
  }

  // ==================== FORM MODAL PRODUK ====================
  void _showProductForm({ProductModel? product}) {
    final nameCtrl = TextEditingController(text: product?.namaProduk ?? '');
    final priceCtrl =
        TextEditingController(text: product != null ? '${product.harga}' : '');
    final stockCtrl =
        TextEditingController(text: product != null ? '${product.stok}' : '');
    final descCtrl = TextEditingController(text: product?.deskripsi ?? '');

    String selectedCategory = product?.kategori ?? 'Beras & Palawija';
    if (!['Beras & Palawija', 'Sayuran', 'Buah-buahan']
        .contains(selectedCategory)) {
      selectedCategory = 'Beras & Palawija';
    }

    int? selectedFarmerId =
        _farmers.isNotEmpty ? _farmers.first.id : widget.currentUser.id;
    XFile? pickedImage;
    bool isSaving = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                20,
                20,
                MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product == null
                          ? 'Tambah Produk Baru (Admin)'
                          : 'Edit Produk: ${product.namaProduk}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1B5E20),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Nama Produk',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: selectedCategory,
                      decoration: const InputDecoration(
                        labelText: 'Kategori',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(
                            value: 'Beras & Palawija',
                            child: Text('Beras & Palawija')),
                        DropdownMenuItem(
                            value: 'Sayuran', child: Text('Sayuran')),
                        DropdownMenuItem(
                            value: 'Buah-buahan', child: Text('Buah-buahan')),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          setModalState(() => selectedCategory = val);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: priceCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Harga (Rp / kg)',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: stockCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Stok (kg)',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (product == null && _farmers.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      DropdownButtonFormField<int>(
                        value: selectedFarmerId,
                        decoration: const InputDecoration(
                          labelText: 'Petani Pemilik',
                          border: OutlineInputBorder(),
                        ),
                        items: _farmers
                            .map((f) => DropdownMenuItem(
                                  value: f.id,
                                  child: Text(f.name),
                                ))
                            .toList(),
                        onChanged: (val) {
                          setModalState(() => selectedFarmerId = val);
                        },
                      ),
                    ],
                    const SizedBox(height: 12),
                    TextField(
                      controller: descCtrl,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Deskripsi',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () async {
                        final picker = ImagePicker();
                        final picked = await picker.pickImage(
                          source: ImageSource.gallery,
                          imageQuality: 80,
                        );
                        if (picked != null) {
                          setModalState(() {
                            pickedImage = picked;
                          });
                        }
                      },
                      icon: const Icon(Icons.image_outlined),
                      label: Text(
                        pickedImage != null
                            ? 'Foto dipilih: ${pickedImage!.name}'
                            : (product == null
                                ? 'Pilih Foto Produk'
                                : 'Ganti Foto (Opsional)'),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2E7D32),
                          foregroundColor: Colors.white,
                        ),
                        onPressed: isSaving
                            ? null
                            : () async {
                                if (nameCtrl.text.trim().isEmpty ||
                                    priceCtrl.text.trim().isEmpty ||
                                    stockCtrl.text.trim().isEmpty) {
                                  _showSnack(
                                    'Nama, harga, dan stok wajib diisi!',
                                    isError: true,
                                  );
                                  return;
                                }
                                setModalState(() => isSaving = true);

                                final res = product == null
                                    ? await _productService.tambahProduk(
                                        namaProduk: nameCtrl.text.trim(),
                                        kategori: selectedCategory,
                                        harga: priceCtrl.text.trim(),
                                        stok: stockCtrl.text.trim(),
                                        deskripsi: descCtrl.text.trim(),
                                        userId: selectedFarmerId,
                                        fotoFile: pickedImage,
                                      )
                                    : await _productService.updateProduk(
                                        id: product.id,
                                        namaProduk: nameCtrl.text.trim(),
                                        kategori: selectedCategory,
                                        harga: priceCtrl.text.trim(),
                                        stok: stockCtrl.text.trim(),
                                        deskripsi: descCtrl.text.trim(),
                                        fotoFile: pickedImage,
                                      );

                                if (ctx.mounted) Navigator.pop(ctx);
                                _showSnack(res.message, isError: !res.success);
                                if (res.success) _loadAllData();
                              },
                        child: Text(isSaving ? 'Menyimpan...' : 'Simpan Produk'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _confirmDeleteProduct(ProductModel product) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Produk'),
        content: Text('Yakin ingin menghapus "${product.namaProduk}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.pop(ctx);
              final res = await _productService.hapusProduk(product.id);
              _showSnack(res.message, isError: !res.success);
              if (res.success) _loadAllData();
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // ==================== FORM MODAL AKUN PETANI ====================
  void _showFarmerForm({UserModel? farmer}) {
    final nameCtrl = TextEditingController(text: farmer?.name ?? '');
    final emailCtrl = TextEditingController(text: farmer?.email ?? '');
    final waCtrl = TextEditingController(text: farmer?.noWa ?? '');
    final alamatCtrl = TextEditingController(
      text: (farmer?.alamat == '-' ? '' : farmer?.alamat) ?? '',
    );
    final passCtrl = TextEditingController();
    bool isSaving = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                20,
                20,
                MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      farmer == null
                          ? 'Tambah Akun Petani'
                          : 'Edit Akun Petani',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1B5E20),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Nama Lengkap',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: waCtrl,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Nomor WhatsApp (cth: 62812...)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: alamatCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Alamat',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: passCtrl,
                      obscureText: true,
                      decoration: InputDecoration(
                        labelText: farmer == null
                            ? 'Password'
                            : 'Password Baru (Kosongkan jika tetap)',
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2E7D32),
                          foregroundColor: Colors.white,
                        ),
                        onPressed: isSaving
                            ? null
                            : () async {
                                if (nameCtrl.text.trim().isEmpty ||
                                    emailCtrl.text.trim().isEmpty ||
                                    waCtrl.text.trim().isEmpty) {
                                  _showSnack(
                                    'Nama, email, dan nomor WA wajib diisi!',
                                    isError: true,
                                  );
                                  return;
                                }
                                if (farmer == null &&
                                    passCtrl.text.trim().isEmpty) {
                                  _showSnack(
                                    'Password wajib diisi untuk akun baru!',
                                    isError: true,
                                  );
                                  return;
                                }
                                setModalState(() => isSaving = true);

                                final res = farmer == null
                                    ? await _adminService.tambahPetani(
                                        name: nameCtrl.text,
                                        email: emailCtrl.text,
                                        noWa: waCtrl.text,
                                        alamat: alamatCtrl.text,
                                        password: passCtrl.text,
                                      )
                                    : await _adminService.updatePetani(
                                        id: farmer.id,
                                        name: nameCtrl.text,
                                        email: emailCtrl.text,
                                        noWa: waCtrl.text,
                                        alamat: alamatCtrl.text,
                                        password: passCtrl.text,
                                      );

                                if (ctx.mounted) Navigator.pop(ctx);
                                _showSnack(res.message, isError: !res.success);
                                if (res.success) _loadAllData();
                              },
                        child: Text(isSaving ? 'Menyimpan...' : 'Simpan Akun'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _confirmDeleteFarmer(UserModel farmer) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Akun Petani'),
        content: Text('Yakin ingin menghapus akun "${farmer.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.pop(ctx);
              final res = await _adminService.hapusPetani(farmer.id);
              _showSnack(res.message, isError: !res.success);
              if (res.success) _loadAllData();
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalProduk = _products.length;
    final produkAktif = _products.where((p) => p.stok > 0).length;
    final stokHabis = totalProduk - produkAktif;
    final totalPetani = _farmers.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Admin'),
        backgroundColor: const Color(0xFF1B5E20),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Muat Ulang',
            onPressed: _loadAllData,
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: widget.onLogout,
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: const Color(0xFFFF9800),
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(icon: Icon(Icons.inventory_2_outlined), text: 'Kelola Produk'),
            Tab(icon: Icon(Icons.people_outline), text: 'Kelola Petani'),
          ],
        ),
      ),
      body: Column(
        children: [
          // Ringkasan Statistik Sistem
          Container(
            padding: const EdgeInsets.all(12),
            color: const Color(0xFFE8F5E9),
            child: Row(
              children: [
                _buildStatBox('Total Produk', '$totalProduk', const Color(0xFF2E7D32)),
                const SizedBox(width: 8),
                _buildStatBox('Aktif', '$produkAktif', Colors.teal),
                const SizedBox(width: 8),
                _buildStatBox('Habis', '$stokHabis', Colors.red.shade700),
                const SizedBox(width: 8),
                _buildStatBox('Petani', '$totalPetani', const Color(0xFFFF9800)),
              ],
            ),
          ),

          // Isi Tab
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Color(0xFF2E7D32)),
                  )
                : TabBarView(
                    controller: _tabController,
                    children: [
                      _buildProductTab(),
                      _buildFarmerTab(),
                    ],
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
        onPressed: () {
          if (_tabController.index == 0) {
            _showProductForm();
          } else {
            _showFarmerForm();
          }
        },
        icon: Icon(_tabController.index == 0 ? Icons.add : Icons.person_add),
        label: Text(
          _tabController.index == 0 ? 'Tambah Produk' : 'Tambah Petani',
        ),
      ),
    );
  }

  Widget _buildStatBox(String label, String value, Color accent) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border(left: BorderSide(color: accent, width: 3.5)),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: accent,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(fontSize: 11, color: Colors.black54),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductTab() {
    if (_products.isEmpty) {
      return const Center(child: Text('Belum ada produk di sistem.'));
    }

    return RefreshIndicator(
      onRefresh: _loadAllData,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 80),
        itemCount: _products.length,
        itemBuilder: (context, index) {
          final p = _products[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.all(10),
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  p.fotoUrl,
                  webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
                  width: 56,
                  height: 56,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: 56,
                    height: 56,
                    color: const Color(0xFFE8F5E9),
                    child: const Icon(Icons.eco, color: Color(0xFF2E7D32)),
                  ),
                ),
              ),
              title: Text(
                p.namaProduk,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                '${p.formattedHarga}/kg • Stok: ${p.stok} kg\nPenjual: ${p.namaPetani}',
              ),
              isThreeLine: true,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit, color: Colors.blue),
                    onPressed: () => _showProductForm(product: p),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => _confirmDeleteProduct(p),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildFarmerTab() {
    if (_farmers.isEmpty) {
      return const Center(child: Text('Belum ada akun petani di sistem.'));
    }

    return RefreshIndicator(
      onRefresh: _loadAllData,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 80),
        itemCount: _farmers.length,
        itemBuilder: (context, index) {
          final f = _farmers[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: const Color(0xFF2E7D32),
                child: Text(
                  f.name.isNotEmpty ? f.name[0].toUpperCase() : 'P',
                  style: const TextStyle(color: Colors.white),
                ),
              ),
              title: Text(
                f.name,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text('${f.email}\nWA: ${f.noWa} • ${f.alamat}'),
              isThreeLine: true,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit, color: Colors.blue),
                    onPressed: () => _showFarmerForm(farmer: f),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => _confirmDeleteFarmer(f),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}