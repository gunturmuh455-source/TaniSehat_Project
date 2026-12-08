import 'package:flutter/material.dart';

import 'account_screens.dart';
import 'app_common.dart';
import 'app_state.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Widget _stat(String value, String label) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 18,
              color: Colors.white,
            ),
          ),
          Text(label, style: const TextStyle(fontSize: 11, color: TS.greenMid)),
        ],
      ),
    );
  }

  Widget _menuItem({
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: TS.greenLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 20, color: TS.green),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle,
                      style: const TextStyle(fontSize: 12, color: TS.textSoft),
                    ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, size: 20, color: TS.muted),
          ],
        ),
      ),
    );
  }

  Future<void> _open(BuildContext context, Widget page) async {
    if (!await requireLogin(context)) return;
    if (!context.mounted) return;
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  void _editName(BuildContext context) {
    final TextEditingController c = TextEditingController(
      text: AppState.I.userName,
    );
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ubah Profil'),
        content: TextField(
          controller: c,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'Nama'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: tsPrimaryButton(radius: 12),
            onPressed: () {
              if (c.text.trim().isNotEmpty) AppState.I.updateName(c.text);
              Navigator.pop(ctx);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  void _openHelp(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Bantuan'),
        content: const Text(
          'Butuh bantuan? Hubungi tim Tani Sehat melalui fitur chat di halaman produk.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar dari akun?'),
        content: const Text('Anda akan kembali ke beranda sebagai tamu.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: TS.red,
              foregroundColor: Colors.white,
              elevation: 0,
            ),
            onPressed: () {
              Navigator.pop(ctx);
              AppState.I.logout();
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: TS.bg,
      body: ListenableBuilder(
        listenable: AppState.I,
        builder: (context, _) {
          final AppState s = AppState.I;
          return SingleChildScrollView(
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                  decoration: const BoxDecoration(
                    color: TS.green,
                    borderRadius: BorderRadius.vertical(
                      bottom: Radius.circular(28),
                    ),
                  ),
                  child: SafeArea(
                    bottom: false,
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 68,
                              height: 68,
                              alignment: Alignment.center,
                              decoration: const BoxDecoration(
                                color: TS.amber,
                                shape: BoxShape.circle,
                              ),
                              child: s.loggedIn
                                  ? Text(
                                      s.userName.substring(0, 1).toUpperCase(),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 26,
                                        color: TS.greenDark,
                                      ),
                                    )
                                  : const Icon(
                                      Icons.person,
                                      size: 34,
                                      color: TS.greenDark,
                                    ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    s.userName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 20,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    s.loggedIn ? s.userEmail : 'Masuk untuk menyimpan riwayat dan belanja',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Color(0xE6FFFFFF),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            s.loggedIn
                                ? SquareIconButton(
                                    icon: Icons.edit,
                                    label: 'Ubah profil',
                                    onTap: () => _editName(context),
                                  )
                                : SquareIconButton(
                                    icon: Icons.login,
                                    label: 'Masuk',
                                    onTap: () => requireLogin(context),
                                  ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Container(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            color: const Color(0x1FFFFFFF),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            children: [
                              _stat('${s.orders.length}', 'Pesanan'),
                              _stat('${s.history.length}', 'Deteksi'),
                              _stat('${s.cartCount}', 'Keranjang'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: kCardShadow,
                        ),
                        child: Material(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          clipBehavior: Clip.antiAlias,
                          child: Column(
                            children: [
                              _menuItem(
                                icon: Icons.location_on,
                                title: 'Alamat Pengiriman',
                                subtitle: s.addresses.isEmpty
                                    ? 'Belum ada alamat'
                                    : '${s.addresses.length} alamat tersimpan',
                                onTap: () =>
                                    _open(context, const AddressScreen()),
                              ),
                              const Divider(height: 1, color: TS.line),
                              _menuItem(
                                icon: Icons.eco,
                                title: 'Riwayat Deteksi',
                                subtitle:
                                    '${s.history.length} deteksi tersimpan',
                                onTap: () =>
                                    _open(context, const HistoryScreen()),
                              ),
                              const Divider(height: 1, color: TS.line),
                              _menuItem(
                                icon: Icons.notifications,
                                title: 'Notifikasi',
                                onTap: () =>
                                    _open(context, const NotificationsScreen()),
                              ),
                              const Divider(height: 1, color: TS.line),
                              _menuItem(
                                icon: Icons.help_outline,
                                title: 'Bantuan',
                                onTap: () => _openHelp(context),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (s.loggedIn) ...[
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFFB23A27),
                              backgroundColor: Colors.white,
                              side: const BorderSide(color: TS.red, width: 1.5),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              textStyle: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                              ),
                            ),
                            onPressed: () => _confirmLogout(context),
                            icon: const Icon(Icons.logout, size: 20),
                            label: const Text('Keluar'),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: 3),
    );
  }
}
