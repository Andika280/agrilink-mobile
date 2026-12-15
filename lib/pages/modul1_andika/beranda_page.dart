import 'dart:async';
import 'package:flutter/material.dart';
import '../../models/product_model.dart';
import '../../models/user_model.dart';
import '../../services/product_service.dart';
import 'product_detail_page.dart';

class BerandaPage extends StatefulWidget {
  final UserModel? currentUser;
  final void Function(int tabIndex, {bool focusSearch}) onNavigateTab;

  const BerandaPage({
    super.key,
    this.currentUser,
    required this.onNavigateTab,
  });

  @override
  State<BerandaPage> createState() => _BerandaPageState();
}

class _BerandaPageState extends State<BerandaPage> {
  final PageController _pageController = PageController();
  final ProductService _productService = ProductService();

  Timer? _carouselTimer;
  int _currentSlide = 0;

  bool _isLoadingProducts = true;
  List<ProductModel> _latestProducts = [];

  final List<String> _heroImages = [
    'assets/images/Gambar_1.jpg',
    'assets/images/Gambar_2.jpg',
    'assets/images/Gambar_3.jpg',
  ];

  @override
  void initState() {
    super.initState();
    _startAutoSlide();
    _loadLatestProducts();
  }

  void _startAutoSlide() {
    _carouselTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted || !_pageController.hasClients) return;
      final nextPage = (_currentSlide + 1) % _heroImages.length;
            _pageController.animateToPage(
        nextPage,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOut,
      );
    });
  }

  Future<void> _loadLatestProducts() async {
    final products = await _productService.getProducts();
    if (!mounted) return;
    setState(() {
      _latestProducts = products.take(6).toList();
      _isLoadingProducts = false;
    });
  }

  @override
  void dispose() {
    _carouselTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final String badgeText = widget.currentUser != null
        ? '👋 Halo, ${widget.currentUser!.name}'
        : '🌱 Agrilink ID';

    return RefreshIndicator(
      color: const Color(0xFF2E7D32),
      onRefresh: _loadLatestProducts,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. HERO BANNER (LURUS RATA TANPA BORDER RADIUS)
            SizedBox(
              height: 290,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Layer 1: Background Foto yang Bergeser Otomatis
                  PageView.builder(
                    controller: _pageController,
                    itemCount: _heroImages.length,
                    onPageChanged: (index) {
                      setState(() {
                        _currentSlide = index;
                      });
                    },
                    itemBuilder: (context, index) {
                      return Image.asset(
                        _heroImages[index],
                        fit: BoxFit.cover,
                        alignment: const Alignment(0.0, 0.35),
                        errorBuilder: (_, __, ___) => Container(
                          color: const Color(0xFF1B5E20),
                        ),
                      );
                    },
                  ),

                  // Layer 2: Gradasi Gelap Tipis
                  IgnorePointer(
                    child: Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: [0.0, 0.5, 1.0],
                          colors: [
                            Color(0x4D000000),
                            Color(0x730D3311),
                            Color(0xB30B2E0F),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Layer 3: Teks & Tombol CTA
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0x33FFFFFF),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: const Color(0x4DFFFFFF),
                            ),
                          ),
                          child: Text(
                            badgeText,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Selamat Datang di\nAgrilink ID',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            height: 1.2,
                            shadows: [
                              Shadow(
                                color: Color(0x80000000),
                                blurRadius: 8,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Mewujudkan masa depan pertanian digital yang lebih cerdas dan terhubung.',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13.5,
                            color: Color(0xFFE8F5E9),
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: () => widget.onNavigateTab(1),
                          icon: const Icon(
                            Icons.storefront_rounded,
                            size: 19,
                          ),
                          label: const Text(
                            'Mulai Sekarang',
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFF9800),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 11,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 4,
                            shadowColor: const Color(0x66000000),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Layer 4: Indikator Titik Slide
                  Positioned(
                    bottom: 14,
                    left: 20,
                    child: Row(
                      children: List.generate(_heroImages.length, (idx) {
                        final active = _currentSlide == idx;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          margin: const EdgeInsets.only(right: 6),
                          height: 7,
                          width: active ? 22 : 7,
                          decoration: BoxDecoration(
                            color: active
                                ? const Color(0xFFFF9800)
                                : Colors.white60,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        );
                      }),
                    ),
                  ),
                ],
              ),
            ),

            // 2. SEARCH BAR PUTIH DI BAWAH HERO BANNER DENGAN JARAK LEGA
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 6),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => widget.onNavigateTab(1, focusSearch: true),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 13,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.grey.shade300),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x0F000000),
                        blurRadius: 10,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.search, color: Color(0xFF2E7D32)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Cari beras, jagung, sayuran segar...',
                          style: TextStyle(
                            color: Colors.grey.shade500,
                            fontSize: 13.5,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8F5E9),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'Cari',
                          style: TextStyle(
                            color: Color(0xFF2E7D32),
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // 3. LAYANAN UTAMA AGRILINK ID
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Layanan Utama Agrilink ID',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1B5E20),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Akses langsung komoditas petani, prakiraan cuaca, dan panduan bertani.',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildFeatureCard(
                    icon: Icons.store_mall_directory_rounded,
                    iconBg: const Color(0xFFE8F5E9),
                    iconColor: const Color(0xFF2E7D32),
                    title: 'Marketplace',
                    subtitle:
                        'Jual beli hasil panen langsung dari petani ke konsumen.',
                    onTap: () => widget.onNavigateTab(1),
                  ),
                  const SizedBox(height: 10),
                  _buildFeatureCard(
                    icon: Icons.wb_sunny_rounded,
                    iconBg: const Color(0xFFFFF3E0),
                    iconColor: const Color(0xFFFF9800),
                    title: 'Info Cuaca',
                    subtitle:
                        'Pantau prakiraan cuaca akurat untuk jadwal tanam optimal.',
                    onTap: () => widget.onNavigateTab(2),
                  ),
                  const SizedBox(height: 10),
                  _buildFeatureCard(
                    icon: Icons.ondemand_video_rounded,
                    iconBg: const Color(0xFFE3F2FD),
                    iconColor: const Color(0xFF1565C0),
                    title: 'Edukasi',
                    subtitle:
                        'Pelajari teknik bertani modern melalui video panduan.',
                    onTap: () => widget.onNavigateTab(3),
                  ),
                ],
              ),
            ),

            // 4. SECTION KOMODITAS TERBARU (HORIZONTAL SCROLL)
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Komoditas Terbaru',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1B5E20),
                    ),
                  ),
                  TextButton(
                    onPressed: () => widget.onNavigateTab(1),
                    child: const Text(
                      'Lihat Semua',
                      style: TextStyle(
                        color: Color(0xFFFF9800),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(
              height: _latestProducts.isEmpty ? 90 : 215,
              child: _isLoadingProducts
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF2E7D32),
                      ),
                    )
                  : _latestProducts.isEmpty
                      ? Center(
                          child: Text(
                            'Belum ada komoditas tersedia.',
                            style: TextStyle(color: Colors.grey.shade600),
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(18, 2, 18, 18),
                          scrollDirection: Axis.horizontal,
                          itemCount: _latestProducts.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(width: 12),
                          itemBuilder: (context, index) {
                            final product = _latestProducts[index];
                            return _buildLatestProductCard(product);
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureCard({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    color: iconBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, size: 26, color: iconColor),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1F2937),
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: Colors.grey.shade600,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: Colors.grey.shade400,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLatestProductCard(ProductModel product) {
    final bool hasRemoteImage = product.fotoUrl.isNotEmpty &&
        !product.fotoUrl.contains('placehold.co');

    return SizedBox(
      width: 155,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0A000000),
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ProductDetailPage(product: product),
              ),
            );
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 100,
                width: double.infinity,
                child: hasRemoteImage
                    ? Image.network(
                        product.fotoUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Image.asset(
                          'assets/images/BgMarketplace.jpeg',
                          fit: BoxFit.cover,
                        ),
                      )
                    : Image.asset(
                        'assets/images/BgMarketplace.jpeg',
                        fit: BoxFit.cover,
                      ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.namaProduk,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${product.formattedHarga} /kg',
                        style: const TextStyle(
                          color: Color(0xFF2E7D32),
                          fontWeight: FontWeight.bold,
                          fontSize: 12.5,
                        ),
                      ),
                      const Spacer(),
                      Row(
                        children: [
                          const Icon(
                            Icons.person_outline,
                            size: 13,
                            color: Colors.grey,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              product.namaPetani,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}