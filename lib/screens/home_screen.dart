import 'package:flutter/material.dart';

import 'account_screens.dart';
import 'app_common.dart';
import 'app_state.dart';
import 'product_list_screen.dart';
import 'profile_screen.dart';
import 'promo_screen.dart';
import 'scan_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  String _greeting() {
    final int h = DateTime.now().hour;
    if (h < 11) return 'Selamat pagi';
    if (h < 15) return 'Selamat siang';
    if (h < 19) return 'Selamat sore';
    return 'Selamat malam';
  }

  void _push(BuildContext context, Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  void _openNotifications(BuildContext context) {
    if (AppState.I.loggedIn) {
      _push(context, const NotificationsScreen());
    } else {
      showMsg(context, 'Masuk untuk melihat notifikasi');
    }
  }

  Widget _buildHeader(BuildContext context) {
    return SizedBox(
      height: 168,
      child: Stack(
        children: [
          Container(
            height: 140,
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            decoration: const BoxDecoration(
              color: TS.green,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
            ),
            child: SafeArea(
              bottom: false,
              child: ListenableBuilder(
                listenable: AppState.I,
                builder: (context, _) {
                  final AppState s = AppState.I;
                  return Row(
                    children: [
                      GestureDetector(
                        onTap: () => _push(context, const ProfileScreen()),
                        child: Container(
                          width: 44,
                          height: 44,
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(
                            color: TS.amber,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            s.loggedIn
                                ? s.userName.substring(0, 1).toUpperCase()
                                : 'T',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              color: TS.greenDark,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _greeting(),
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xD9FFFFFF),
                              ),
                            ),
                            Text(
                              'Halo, ${s.userName}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const CartIconButton(dark: true),
                      const SizedBox(width: 8),
                      SquareIconButton(
                        icon: Icons.notifications,
                        label: 'Notifikasi',
                        onTap: () => _openNotifications(context),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
          Positioned(
            left: 20,
            right: 20,
            bottom: 0,
            child: Container(
              height: 52,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x1F123D22),
                    blurRadius: 16,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: TextField(
                textInputAction: TextInputAction.search,
                onSubmitted: (value) {
                  if (value.trim().isNotEmpty) {
                    _push(
                      context,
                      ProductListScreen(initialQuery: value.trim()),
                    );
                  }
                },
                style: const TextStyle(fontSize: 14),
                decoration: const InputDecoration(
                  hintText: 'Cari obat, pupuk, atau penyakit...',
                  hintStyle: TextStyle(fontSize: 14, color: TS.muted),
                  prefixIcon: Icon(Icons.search, color: TS.muted),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 15),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPromo(BuildContext context) {
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: TS.greenDark,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -16,
            top: -16,
            child: Container(
              width: 120,
              height: 120,
              decoration: const BoxDecoration(
                color: TS.green,
                shape: BoxShape.circle,
              ),
            ),
          ),
          const Positioned(
            right: 20,
            top: 24,
            child: Icon(Icons.eco, size: 52, color: TS.amber),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Diskon Pupuk\nOrganik!',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Khusus pembelian minggu ini',
                  style: TextStyle(color: TS.greenMid, fontSize: 12),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: TS.amber,
                    foregroundColor: TS.greenDark,
                    elevation: 0,
                    minimumSize: const Size(0, 40),
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    shape: const StadiumBorder(),
                    textStyle: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                  onPressed: () => _push(context, const PromoScreen()),
                  child: const Text('Cek Promo'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _pathCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconBg,
    required Color bg,
    required VoidCallback onTap,
  }) {
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 20, color: Colors.white),
              ),
              const SizedBox(height: 10),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: TS.text,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(fontSize: 11, color: TS.textSoft),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Product? a = AppState.I.productById('p1');
    final Product? b = AppState.I.productById('p4');
    return Scaffold(
      backgroundColor: TS.bg,
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildHeader(context),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildPromo(context),
                  const SizedBox(height: 20),
                  const Text(
                    'Layanan Utama',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                  ),
                  const SizedBox(height: 10),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: _pathCard(
                            title: 'Deteksi Penyakit',
                            subtitle: 'Scan daun',
                            icon: Icons.camera_alt,
                            iconBg: TS.red,
                            bg: TS.redLight,
                            onTap: () => _push(context, const ScanScreen()),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _pathCard(
                            title: 'Toko Obat',
                            subtitle: 'Beli obat',
                            icon: Icons.shopping_bag,
                            iconBg: TS.green,
                            bg: TS.greenLight,
                            onTap: () =>
                                _push(context, const ProductListScreen()),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _pathCard(
                            title: 'Promo',
                            subtitle: 'Penawaran',
                            icon: Icons.local_offer,
                            iconBg: TS.amber,
                            bg: const Color(0xFFFFF4DC),
                            onTap: () => _push(context, const PromoScreen()),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Produk Rekomendasi',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                  ),
                  const SizedBox(height: 10),
                  if (a != null && b != null)
                    SizedBox(
                      height: 252,
                      child: Row(
                        children: [
                          Expanded(child: ProductCard(product: a)),
                          const SizedBox(width: 12),
                          Expanded(child: ProductCard(product: b)),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: 0),
    );
  }
}
