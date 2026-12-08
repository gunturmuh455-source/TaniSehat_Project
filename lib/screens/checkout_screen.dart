import 'package:flutter/material.dart';

import 'account_screens.dart';
import 'app_common.dart';
import 'app_state.dart';
import 'orders_screen.dart';

/// Checkout (FR17): pilih alamat, metode bayar (COD / transfer manual).
class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  int _pay = 0; // 0 = COD, 1 = Transfer manual
  int _addr = 0;

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      boxShadow: kCardShadow,
    );
  }

  int _addrIndex() {
    final int n = AppState.I.addresses.length;
    return _addr >= n ? 0 : _addr;
  }

  void _chooseAddress() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Pilih Alamat',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
            ),
            for (int i = 0; i < AppState.I.addresses.length; i++)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  i == _addrIndex()
                      ? Icons.check_circle
                      : Icons.radio_button_unchecked,
                  color: TS.green,
                ),
                title: Text(AppState.I.addresses[i].name),
                subtitle: Text(AppState.I.addresses[i].full),
                onTap: () {
                  setState(() => _addr = i);
                  Navigator.pop(ctx);
                },
              ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.edit_location_alt, color: TS.green),
              title: const Text('Kelola alamat'),
              onTap: () {
                Navigator.pop(ctx);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AddressScreen()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _addressCard() {
    final List<ShipAddress> list = AppState.I.addresses;
    if (list.isEmpty) {
      return GestureDetector(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddressScreen()),
        ),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: _cardDecoration(),
          child: const Row(
            children: [
              Icon(Icons.add_location_alt, color: TS.green),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Belum ada alamat. Ketuk untuk menambah alamat pengiriman.',
                  style: TextStyle(fontSize: 13, color: TS.textSoft),
                ),
              ),
            ],
          ),
        ),
      );
    }
    final ShipAddress a = list[_addrIndex()];
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.location_on, size: 16, color: TS.red),
                  SizedBox(width: 4),
                  Text(
                    'ALAMAT PENGIRIMAN',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                      color: TS.green,
                    ),
                  ),
                ],
              ),
              TextButton(onPressed: _chooseAddress, child: const Text('Ganti')),
            ],
          ),
          Text(
            a.name,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
          ),
          const SizedBox(height: 4),
          Text(
            '${a.full}\n${a.phone}',
            style: const TextStyle(
              color: TS.textSoft,
              fontSize: 12,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _paymentOption(int value, String title, String subtitle) {
    final bool selected = _pay == value;
    final Color borderColor = selected ? TS.green : const Color(0xFFDCE5D9);
    return GestureDetector(
      onTap: () => setState(() => _pay = value),
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFEAF4E8) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor, width: selected ? 2 : 1),
        ),
        child: Row(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: selected ? TS.green : Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: borderColor, width: 2),
              ),
              child: selected
                  ? const Icon(Icons.check, size: 14, color: Colors.white)
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(fontSize: 12, color: TS.textSoft),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 13, color: TS.textSoft)),
          Text(
            value,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Future<void> _placeOrder() async {
    final List<ShipAddress> list = AppState.I.addresses;
    if (list.isEmpty) {
      showMsg(context, 'Tambahkan alamat pengiriman terlebih dahulu');
      return;
    }
    final ShipAddress a = list[_addrIndex()];
    final String pay = _pay == 0 ? 'COD' : 'Transfer Manual';
    final String? err = await AppState.I.placeOrderRemote(payment: pay, address: a);
    if (err != null) {
      showMsg(context, err);
      return;
    }
    if (!mounted) return;
    final NavigatorState nav = Navigator.of(context);
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Pesanan Berhasil Dibuat!'),
        content: Text(
          'Pesanan tersimpan di backend.\nMetode: $pay\nStatus: berhasil dibuat.'
          '${_pay == 1 ? '\n\nUnggah bukti pembayaran di menu Pesanan agar admin dapat mengonfirmasi.' : ''}',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              nav.popUntil((route) => route.isFirst);
            },
            child: const Text('Beranda'),
          ),
          ElevatedButton(
            style: tsPrimaryButton(radius: 12),
            onPressed: () {
              Navigator.pop(dialogContext);
              nav.popUntil((route) => route.isFirst);
              nav.push(MaterialPageRoute(builder: (_) => const OrdersScreen()));
            },
            child: const Text('Lihat Pesanan'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: TS.bg,
      appBar: tsAppBar(context, 'Pengiriman & Bayar'),
      body: ListenableBuilder(
        listenable: AppState.I,
        builder: (context, _) {
          final List<CartItem> cart = AppState.I.cart;
          if (cart.isEmpty) {
            return const EmptyState(
              icon: Icons.shopping_cart_outlined,
              text: 'Keranjang kosong',
            );
          }
          final int sub = AppState.I.cartTotal;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _addressCard(),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: _cardDecoration(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Ringkasan Produk',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      for (final CartItem c in cart)
                        Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: Row(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: TS.greenMid,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.science,
                                  color: TS.green,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      c.product.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    Text(
                                      '${c.qty}x ${rupiah(c.product.effectivePrice)}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: TS.textSoft,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                const Padding(
                  padding: EdgeInsets.only(bottom: 10),
                  child: Text(
                    'Pilih Metode Pembayaran',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                  ),
                ),
                _paymentOption(
                  0,
                  'Bayar di Tempat (COD)',
                  'Bayar tunai saat kurir tiba',
                ),
                _paymentOption(
                  1,
                  'Transfer Manual',
                  'Unggah bukti, lalu admin mengonfirmasi',
                ),
                const SizedBox(height: 6),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: _cardDecoration(),
                  child: Column(
                    children: [
                      _row('Subtotal Produk', rupiah(sub)),
                      _row('Ongkos Kirim', rupiah(kShippingCost)),
                      const SizedBox(height: 12),
                      const Divider(height: 1, color: TS.line),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total Pembayaran',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            rupiah(sub + kShippingCost),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: TS.green,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: TS.line)),
        ),
        padding: const EdgeInsets.all(16),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 52,
            child: ElevatedButton(
              style: tsPrimaryButton(),
              onPressed: _placeOrder,
              child: const Text('Buat Pesanan Sekarang'),
            ),
          ),
        ),
      ),
    );
  }
}
