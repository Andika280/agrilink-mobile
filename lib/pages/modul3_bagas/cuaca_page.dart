import 'package:flutter/material.dart';

import '../../services/modul3_service.dart';

class CuacaPage extends StatefulWidget {
  const CuacaPage({super.key});

  @override
  State<CuacaPage> createState() => _CuacaPageState();
}

class _CuacaPageState extends State<CuacaPage> {
  final Modul3Service _service = Modul3Service();
  final TextEditingController _kotaController = TextEditingController(
    text: 'Bandung',
  );

  String _kotaAktif = 'Bandung';
  bool _isLoading = true;
  String? _errorMessage;
  int _requestId = 0;

  Map<String, dynamic>? _weather;
  List<dynamic> _prakiraan = [];

  final List<String> _kotaCepat = [
    'Bandung',
    'Jakarta Pusat',
    'Bogor',
    'Batu',
    'Yogyakarta',
    'Surabaya',
  ];

  @override
  void initState() {
    super.initState();
    _fetchAllWeather();
  }

  @override
  void dispose() {
    _kotaController.dispose();
    super.dispose();
  }

  num? _toNum(dynamic value) {
    if (value is num) return value;
    if (value is String) return num.tryParse(value.trim());
    return null;
  }

  String _formatSuhu(dynamic value) {
    final number = _toNum(value);
    return number != null ? number.round().toString() : '-';
  }

  String _formatUpdateTime(dynamic raw) {
    if (raw == null) return '-';
    final parsed = DateTime.tryParse(raw.toString());
    if (parsed == null) return '-';

    final wib = parsed.toUtc().add(const Duration(hours: 7));
    final d = wib.day.toString().padLeft(2, '0');
    final m = wib.month.toString().padLeft(2, '0');
    final y = wib.year.toString();
    final hh = wib.hour.toString().padLeft(2, '0');
    final mm = wib.minute.toString().padLeft(2, '0');
    return '$d/$m/$y, $hh:$mm WIB';
  }

  Future<void> _fetchAllWeather() async {
    final reqId = ++_requestId;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final results = await Future.wait([
      _service.getCuaca(_kotaAktif),
      _service.getPrakiraan(_kotaAktif),
    ]);

    if (!mounted || reqId != _requestId) return;

    final resCuaca = results[0];
    final resPrakiraan = results[1];
    final cuacaData = resCuaca.data;
    final prData = resPrakiraan.data;

    if (resCuaca.success && cuacaData is Map) {
      final parsedPrakiraan =
          (resPrakiraan.success &&
                  prData is Map &&
                  prData['prakiraan'] is List)
              ? (prData['prakiraan'] as List)
                  .whereType()
                  .map((e) => Map<String, dynamic>.from(e))
                  .toList()
              : [];

      setState(() {
        _weather = Map<String, dynamic>.from(cuacaData);
        _prakiraan = parsedPrakiraan;
        _isLoading = false;
      });
    } else {
      setState(() {
        _weather = null;
        _prakiraan = [];
        _errorMessage = resCuaca.message;
        _isLoading = false;
      });
    }
  }

  void _cariKota([String? kotaBaru]) {
    final target = (kotaBaru ?? _kotaController.text).trim();
    if (target.isEmpty) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _kotaController.text = target;
      _kotaAktif = target;
    });
    _fetchAllWeather();
  }

  IconData _getWeatherIcon(String kondisi) {
    final text = kondisi.toLowerCase();
    if (text.contains('petir') || text.contains('badai')) {
      return Icons.thunderstorm_rounded;
    }
    if (text.contains('hujan')) return Icons.water_drop_rounded;
    if (text.contains('kabut') ||
        text.contains('kabur') ||
        text.contains('asap')) {
      return Icons.foggy;
    }
    if (text.contains('berawan') && text.contains('cerah')) {
      return Icons.wb_cloudy_rounded;
    }
    if (text.contains('berawan') || text.contains('mendung')) {
      return Icons.cloud_rounded;
    }
    if (text.contains('cerah')) return Icons.wb_sunny_rounded;
    return Icons.wb_cloudy_rounded;
  }

  IconData _mapBootstrapIcon(String? biClass) {
    final icon = (biClass ?? '').toLowerCase();
    if (icon.contains('droplet')) return Icons.water_drop_rounded;
    if (icon.contains('sun') || icon.contains('brightness')) {
      return Icons.wb_sunny_rounded;
    }
    if (icon.contains('snow')) return Icons.ac_unit_rounded;
    if (icon.contains('fire')) return Icons.local_fire_department_rounded;
    if (icon.contains('flower')) return Icons.local_florist_rounded;
    return Icons.eco_rounded;
  }

  Color _parseHexColor(String? hex, Color fallback) {
    if (hex == null || hex.isEmpty) return fallback;
    final clean = hex.replaceAll('#', '');
    if (clean.length == 6) {
      final val = int.tryParse('FF$clean', radix: 16);
      if (val != null) return Color(val);
    }
    return fallback;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // HEADER PENCARIAN KOTA (MENYATU DENGAN STYLE MARKETPLACE)
        ClipRRect(
          borderRadius: const BorderRadius.only(
            bottomLeft: Radius.circular(22),
            bottomRight: Radius.circular(22),
          ),
          child: Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF2E7D32), Color(0xFF1B5E20)],
              ),
            ),
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Info Cuaca & Tanam',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 3),
                const Text(
                  'Pantau kondisi cuaca real-time untuk hasil panen maksimal.',
                  style: TextStyle(fontSize: 12.5, color: Colors.white70),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _kotaController,
                        textInputAction: TextInputAction.search,
                        onSubmitted: (_) => _cariKota(),
                        decoration: InputDecoration(
                          hintText: 'Cari kota (misal: Bandung, Jakarta Pusat)...',
                          hintStyle: TextStyle(
                            color: Colors.grey.shade500,
                            fontSize: 13.5,
                          ),
                          prefixIcon: const Icon(
                            Icons.location_city_rounded,
                            color: Color(0xFF2E7D32),
                          ),
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 0,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      height: 48,
                      child: ElevatedButton.icon(
                        onPressed: _isLoading ? null : () => _cariKota(),
                        icon: const Icon(Icons.search, size: 19),
                        label: const Text(
                          'Cari',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFF9800),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 34,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _kotaCepat.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final k = _kotaCepat[index];
                      final selected =
                          _kotaAktif.toLowerCase() == k.toLowerCase();
                      return ChoiceChip(
                        label: Text(k),
                        selected: selected,
                        selectedColor: const Color(0xFFFF9800),
                        backgroundColor: Colors.white,
                        labelStyle: TextStyle(
                          color: selected
                              ? Colors.white
                              : const Color(0xFF1B5E20),
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                        onSelected: (_) => _cariKota(k),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),

        // KONTEN CUACA
        Expanded(
          child: _isLoading
              ? const Center(
                  child: CircularProgressIndicator(color: Color(0xFF2E7D32)),
                )
              : _errorMessage != null || _weather == null
                  ? _buildErrorState()
                  : RefreshIndicator(
                      color: const Color(0xFF2E7D32),
                      onRefresh: _fetchAllWeather,
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildCurrentWeatherCard(_weather!),
                            const SizedBox(height: 18),
                            _buildRekomendasiKomoditasSection(_weather!),
                            if (_prakiraan.isNotEmpty) ...[
                              const SizedBox(height: 18),
                              _buildPrakiraanSection(_weather!, _prakiraan),
                            ],
                            const SizedBox(height: 16),
                          ],
                        ),
                      ),
                    ),
        ),
      ],
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cloud_off_rounded,
              size: 60,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 12),
            Text(
              _errorMessage ?? 'Data cuaca tidak tersedia.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _fetchAllWeather,
              icon: const Icon(Icons.refresh),
              label: const Text('Muat Ulang'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2E7D32),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentWeatherCard(Map<String, dynamic> data) {
    final kota = (data['kota'] ?? _kotaAktif).toString();
    final kondisi = (data['kondisi'] ?? '-').toString();
    final suhu = _formatSuhu(data['suhu']);
    final kelembaban = (data['kelembaban'] ?? '-').toString();
    final angin = (data['kecepatan_angin'] ?? '-').toString();
    final elevasi = data['elevasi_mdpl'];
    final soilNum = _toNum(data['kelembaban_tanah']);
    final persenTanah = soilNum != null ? '${(soilNum * 100).round()}%' : null;
    final rekom = (data['rekomendasi_tanam'] ?? '-').toString();
    final sumber = (data['sumber'] ?? '').toString().trim();
    final updateText = _formatUpdateTime(data['updated_at']);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF3E0),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  _getWeatherIcon(kondisi),
                  size: 44,
                  color: const Color(0xFFFF9800),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$suhu°C',
                      style: const TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF1F2937),
                        height: 1.05,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      kondisi,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF2E7D32),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on,
                          size: 14,
                          color: Color(0xFFD32F2F),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            elevasi != null ? '$kota ($elevasi mdpl)' : kota,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12.5,
                              color: Colors.grey.shade700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      sumber.isNotEmpty
                          ? 'Update: $updateText | Sumber: $sumber'
                          : 'Update: $updateText',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 24),
          Row(
            children: [
              Expanded(
                child: _buildMetricTile(
                  label: 'KELEMBAPAN',
                  value: '$kelembaban%',
                  icon: Icons.water_drop_outlined,
                ),
              ),
              Expanded(
                child: _buildMetricTile(
                  label: 'ANGIN',
                  value: '$angin km/jam',
                  icon: Icons.air_rounded,
                ),
              ),
              if (persenTanah != null)
                Expanded(
                  child: _buildMetricTile(
                    label: 'TANAH',
                    value: persenTanah,
                    icon: Icons.grass_rounded,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F5E9),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFC8E6C9)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'REKOMENDASI AKTIVITAS LAHAN',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.4,
                    color: Color(0xFF1B5E20),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  rekom,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF2E7D32),
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricTile({
    required String label,
    required String value,
    required IconData icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 13, color: Colors.grey.shade600),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1F2937),
          ),
        ),
      ],
    );
  }

  Widget _buildRekomendasiKomoditasSection(Map<String, dynamic> data) {
    final kota = (data['kota'] ?? _kotaAktif).toString();
    final List<dynamic> listKomoditas =
        (data['rekomendasi_komoditas'] is List)
            ? (data['rekomendasi_komoditas'] as List)
                .whereType()
                .map((e) => Map<String, dynamic>.from(e))
                .toList()
            : [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Rekomendasi Tanam Minggu Ini ($kota)',
          style: const TextStyle(
            fontSize: 16.5,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1B5E20),
          ),
        ),
        const SizedBox(height: 10),
        if (listKomoditas.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              'Belum ada rekomendasi komoditas untuk wilayah ini.',
              style: TextStyle(color: Colors.grey.shade600),
            ),
          )
        else
          ...listKomoditas.map((item) {
            final nama = (item['nama'] ?? '-').toString();
            final status = (item['status'] ?? 'Cocok').toString();
            final deskripsi = (item['deskripsi'] ?? '').toString();
            final iconData = _mapBootstrapIcon(item['icon']?.toString());
            final iconColor = _parseHexColor(
              item['icon_color']?.toString(),
              const Color(0xFF2E7D32),
            );
            final iconBg = _parseHexColor(
              item['icon_bg']?.toString(),
              const Color(0xFFE8F5E9),
            );
            final isWarning = status.toLowerCase().contains('waspada');

            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.grey.shade200),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x08000000),
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      color: iconBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(iconData, color: iconColor, size: 26),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                nama,
                                style: const TextStyle(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1F2937),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: isWarning
                                    ? const Color(0xFFFFE0B2)
                                    : const Color(0xFFC8E6C9),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                status,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: isWarning
                                      ? const Color(0xFFE65100)
                                      : const Color(0xFF1B5E20),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          deskripsi,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: Colors.grey.shade700,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }

  Widget _buildPrakiraanSection(
    Map<String, dynamic> weather,
    List<dynamic> prakiraan,
  ) {
    final kota = (weather['kota'] ?? _kotaAktif).toString();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Prakiraan Cuaca ${prakiraan.length} Hari ($kota)',
          style: const TextStyle(
            fontSize: 16.5,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1B5E20),
          ),
        ),
        const SizedBox(height: 10),
        ...prakiraan.map((item) {
          final hari = (item['hari'] ?? '-').toString();
          final kondisi = (item['kondisi'] ?? '-').toString();
          final suhuMin = (item['suhu_min'] ?? '-').toString();
          final suhuMax = (item['suhu_max'] ?? '-').toString();
          final kelembaban = (item['kelembaban'] ?? '-').toString();

          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F5E9),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    _getWeatherIcon(kondisi),
                    color: const Color(0xFF2E7D32),
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        hari,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13.5,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$kondisi • Kelembapan $kelembaban%',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '$suhuMin° - $suhuMax°C',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: Color(0xFF2E7D32),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}