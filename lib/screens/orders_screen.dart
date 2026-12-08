import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'app_common.dart';
import 'app_state.dart';
import 'product_list_screen.dart';

/// Riwayat dan status pesanan (FR18, FR25). Status diubah admin lewat
/// panel admin / API, bukan dari aplikasi pembeli.
class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  static const List<String> _tabs = ['Semua', ...kStatuses];
  int _tab = 0;

  Color _fg(String s) {
    if (s == 'Menunggu Pembayaran') return const Color(0xFF7A4A0B);
    if (s == 'Diproses') return const Color(0xFF1F4E8C);
    if (s == 'Dikirim') return const Color(0xFF5B3A8C);
    if (s == 'Dibatalkan') return const Color(0xFF9B2C1C);
    return TS.green;
  }

  Color _bg(String s) {
    if (s == 'Menunggu Pembayaran') return const Color(0xFFFBF0DA);
    if (s == 'Diproses') return const Color(0xFFE3EDFA);
    if (s == 'Dikirim') return const Color(0xFFEFE6FA);
    if (s == 'Dibatalkan') return TS.redLight;
    return TS.greenLight;
  }

  Future<void> _uploadProof(ShopOrder o) async {
    final Uint8List? b = await pickValidImage(context, ImageSource.gallery);
    if (b == null || !mounted) return;
    AppState.I.uploadProof(o);
    showMsg(context, 'Bukti terunggah, menunggu konfirmasi admin');
  }

  void _detail(ShopOrder o) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Pesanan ${o.no}'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(fmtDate(o.time), style: const TextStyle(color: TS.textSoft)),
              const SizedBox(height: 10),
              for (final OrderItem it in o.items)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text('${it.qty}x ${it.name} (${rupiah(it.price)})'),
                ),
              const SizedBox(height: 8),
              Text('Pembayaran: ${o.payment}'),
              Text('Status: ${o.status}'),
              if (o.payment == 'Transfer Manual')
                Text(
                  o.proofUploaded
                      ? 'Bukti pembayaran: sudah diunggah'
                      : 'Bukti pembayaran: belum diunggah',
                ),
              const SizedBox(height: 8),
              Text('Alamat:\n${o.address}'),
              const SizedBox(height: 8),
              Text(
                'Total: ${rupiah(o.total)}',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ],
          ),
        ),
        actions: [
          if (o.status == 'Menunggu Pembayaran')
            TextButton(
              onPressed: () {
                AppState.I.cancelOrder(o);
                Navigator.pop(ctx);
              },
              child: const Text(
                'Batalkan Pesanan',
                style: TextStyle(color: TS.red),
              ),
            ),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  Widget _tabChip(int i) {
    final bool sel = _tab == i;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Material(
        color: sel ? TS.green : Colors.white,
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: () => setState(() => _tab = i),
          child: Container(
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            alignment: Alignment.center,
            child: Text(
              _tabs[i],
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: sel ? Colors.white : TS.textSoft,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _card(ShopOrder o) {
    final bool needProof =
        o.status == 'Menunggu Pembayaran' &&
        o.payment == 'Transfer Manual' &&
        !o.proofUploaded;
    final String summary = o.items.length == 1
        ? o.items.first.name
        : '${o.items.first.name} +${o.items.length - 1} lainnya';
    final int qty = o.items.fold(0, (int s, OrderItem i) => s + i.qty);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: kCardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${o.no} • ${fmtDate(o.time)}',
                style: const TextStyle(fontSize: 12, color: TS.textSoft),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: _bg(o.status),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  o.status,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: _fg(o.status),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: TS.greenMid,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.science, color: TS.green, size: 26),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      summary,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '$qty barang • ${o.payment}',
                      style: const TextStyle(fontSize: 12, color: TS.textSoft),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: Divider(height: 1, color: TS.line),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Total',
                    style: TextStyle(fontSize: 11, color: TS.textSoft),
                  ),
                  Text(
                    rupiah(o.total),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: TS.green,
                  minimumSize: const Size(0, 40),
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  side: const BorderSide(color: TS.green, width: 1.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  textStyle: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
                onPressed: () => needProof ? _uploadProof(o) : _detail(o),
                child: Text(needProof ? 'Unggah Bukti' : 'Lihat Detail'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: TS.bg,
      appBar: tsAppBar(context, 'Pesanan Saya', back: false),
      body: ListenableBuilder(
        listenable: AppState.I,
        builder: (context, _) {
          if (!AppState.I.loggedIn) {
            return EmptyState(
              icon: Icons.lock_outline,
              text: 'Masuk untuk melihat riwayat dan status pesanan',
              actionLabel: 'Masuk / Daftar',
              onAction: () => requireLogin(context),
            );
          }
          final List<ShopOrder> shown = _tab == 0
              ? AppState.I.orders
              : AppState.I.orders
                    .where((o) => o.status == _tabs[_tab])
                    .toList();
          return Column(
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(20, 12, 12, 8),
                child: Row(
                  children: [
                    for (int i = 0; i < _tabs.length; i++) _tabChip(i),
                  ],
                ),
              ),
              Expanded(
                child: shown.isEmpty
                    ? EmptyState(
                        icon: Icons.inventory_2_outlined,
                        text: 'Belum ada pesanan',
                        actionLabel: _tab == 0 ? 'Belanja Sekarang' : null,
                        onAction: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ProductListScreen(),
                          ),
                        ),
                      )
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                        children: [for (final ShopOrder o in shown) _card(o)],
                      ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: 2),
    );
  }
}
