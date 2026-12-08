import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'app_state.dart';
import 'cart_screen.dart';
import 'login_screen.dart';
import 'orders_screen.dart';
import 'profile_screen.dart';
import 'scan_screen.dart';

/// Warna dan gaya bersama untuk seluruh layar TaniSehat.
class TS {
  static const Color green = Color(0xFF1F6B3A);
  static const Color greenDark = Color(0xFF123D22);
  static const Color greenLight = Color(0xFFE3F0E1);
  static const Color greenMid = Color(0xFFCFE3D2);
  static const Color bg = Color(0xFFF4F7F2);
  static const Color text = Color(0xFF17261C);
  static const Color textSoft = Color(0xFF4A5A4F);
  static const Color muted = Color(0xFF6B7A70);
  static const Color line = Color(0xFFE3EAE0);
  static const Color amber = Color(0xFFE8A23B);
  static const Color red = Color(0xFFC2412D);
  static const Color redLight = Color(0xFFFBEAE6);
  static const Color price = Color(0xFFB8501F);
}

const List<BoxShadow> kCardShadow = [
  BoxShadow(color: Color(0x14123D22), blurRadius: 10, offset: Offset(0, 2)),
];

void showMsg(BuildContext context, String msg) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(msg)));
}

ButtonStyle tsPrimaryButton({double radius = 16}) {
  return ElevatedButton.styleFrom(
    backgroundColor: TS.green,
    foregroundColor: Colors.white,
    disabledBackgroundColor: const Color(0xFFD5DDD7),
    elevation: 0,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius)),
    textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
  );
}

/// Jika belum login, buka halaman login. Mengembalikan true bila sudah login.
Future<bool> requireLogin(BuildContext context) async {
  if (AppState.I.loggedIn) return true;
  final bool? ok = await Navigator.push<bool>(
    context,
    MaterialPageRoute(builder: (_) => const LoginScreen()),
  );
  return ok == true;
}

/// FR5/FR6/FR7: ambil foto (kamera/galeri) dan validasi format + ukuran.
Future<Uint8List?> pickValidImage(
  BuildContext context,
  ImageSource source,
) async {
  try {
    final XFile? f = await ImagePicker().pickImage(
      source: source,
      imageQuality: 90,
      maxWidth: 1600,
    );
    if (f == null) return null;
    final String name = f.name.toLowerCase();
    final bool okFormat =
        name.endsWith('.jpg') ||
        name.endsWith('.jpeg') ||
        name.endsWith('.png');
    if (!okFormat) {
      if (context.mounted) showMsg(context, 'Format foto harus JPG atau PNG');
      return null;
    }
    final Uint8List bytes = await f.readAsBytes();
    if (bytes.length > kMaxImageBytes) {
      if (context.mounted) showMsg(context, 'Ukuran foto maksimal 5 MB');
      return null;
    }
    return bytes;
  } catch (_) {
    if (context.mounted) {
      showMsg(
        context,
        source == ImageSource.camera
            ? 'Kamera tidak dapat dibuka. Cek izin kamera.'
            : 'Galeri tidak dapat dibuka',
      );
    }
    return null;
  }
}

PreferredSizeWidget tsAppBar(
  BuildContext context,
  String title, {
  bool back = true,
  List<Widget>? actions,
}) {
  return AppBar(
    backgroundColor: Colors.white,
    elevation: 0,
    scrolledUnderElevation: 0,
    centerTitle: true,
    automaticallyImplyLeading: false,
    leadingWidth: 72,
    leading: back
        ? Padding(
            padding: const EdgeInsets.only(left: 16),
            child: Center(
              child: CircleIconButton(
                icon: Icons.arrow_back,
                label: 'Kembali',
                background: TS.greenLight,
                onTap: () => Navigator.maybePop(context),
              ),
            ),
          )
        : null,
    title: Text(
      title,
      style: const TextStyle(
        color: TS.text,
        fontSize: 17,
        fontWeight: FontWeight.w800,
      ),
    ),
    actions: actions,
  );
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String text;
  final String? actionLabel;
  final VoidCallback? onAction;

  const EmptyState({
    super.key,
    required this.icon,
    required this.text,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: TS.greenMid),
            const SizedBox(height: 12),
            Text(
              text,
              textAlign: TextAlign.center,
              style: const TextStyle(color: TS.textSoft, fontSize: 14),
            ),
            if (actionLabel != null) ...[
              const SizedBox(height: 16),
              ElevatedButton(
                style: tsPrimaryButton(radius: 14),
                onPressed: onAction,
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class CircleIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final String label;
  final Color background;
  final Color color;

  const CircleIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    required this.label,
    this.background = Colors.white,
    this.color = TS.green,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      child: Material(
        color: background,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Icon(icon, size: 22, color: color),
          ),
        ),
      ),
    );
  }
}

class SquareIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final String label;

  const SquareIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      child: Material(
        color: const Color(0x2EFFFFFF),
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Icon(icon, size: 22, color: Colors.white),
          ),
        ),
      ),
    );
  }
}

/// Tombol keranjang dengan badge jumlah item.
class CartIconButton extends StatelessWidget {
  final bool dark; // true = gaya kotak transparan untuk header hijau
  final Color background;

  const CartIconButton({
    super.key,
    this.dark = false,
    this.background = Colors.white,
  });

  void _open(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CartScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.I,
      builder: (context, _) {
        final int n = AppState.I.cartCount;
        final Widget btn = dark
            ? SquareIconButton(
                icon: Icons.shopping_cart,
                label: 'Keranjang',
                onTap: () => _open(context),
              )
            : CircleIconButton(
                icon: Icons.shopping_cart_outlined,
                label: 'Keranjang',
                background: background,
                onTap: () => _open(context),
              );
        return Stack(
          clipBehavior: Clip.none,
          children: [
            btn,
            if (n > 0)
              Positioned(
                right: -2,
                top: -2,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: TS.red,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '$n',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Menu bawah: 0 Beranda, 1 Scan Tanaman, 2 Pesanan, 3 Profil.
class AppBottomNav extends StatelessWidget {
  final int currentIndex;

  const AppBottomNav({super.key, required this.currentIndex});

  static const List<IconData> _icons = [
    Icons.home,
    Icons.camera_alt,
    Icons.inventory_2,
    Icons.person,
  ];
  static const List<String> _labels = [
    'Beranda',
    'Scan Tanaman',
    'Pesanan',
    'Profil',
  ];

  void _go(BuildContext context, int index) {
    if (index == currentIndex) return;
    if (index == 0) {
      Navigator.of(context).popUntil((route) => route.isFirst);
      return;
    }
    final Widget page = index == 1
        ? const ScanScreen()
        : index == 2
        ? const OrdersScreen()
        : const ProfileScreen();
    final route = MaterialPageRoute(builder: (_) => page);
    if (currentIndex == 0) {
      Navigator.of(context).push(route);
    } else {
      Navigator.of(context).pushReplacement(route);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: TS.line)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: [
              for (int i = 0; i < _labels.length; i++)
                Expanded(
                  child: InkWell(
                    onTap: () => _go(context, i),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _icons[i],
                          size: 24,
                          color: i == currentIndex ? TS.green : TS.muted,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _labels[i],
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: i == currentIndex
                                ? FontWeight.w800
                                : FontWeight.w500,
                            color: i == currentIndex ? TS.green : TS.muted,
                          ),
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
