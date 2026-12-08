import 'package:flutter/material.dart';

import 'app_common.dart';
import 'app_state.dart';
import 'checkout_screen.dart';
import 'product_list_screen.dart';

/// Keranjang belanja (FR16): ubah jumlah, hapus item, lanjut ke checkout.
class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  Future<void> _checkout(BuildContext context) async {
    if (!await requireLogin(context)) return;
    if (!context.mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CheckoutScreen()),
    );
  }

  Future<void> _changeQty(BuildContext context, CartItem c, int q) async {
    final String? err = await AppState.I.setQtyRemote(c, q);
    if (err != null && context.mounted) showMsg(context, err);
  }

  Widget _qtyButton({required IconData icon, required VoidCallback? onTap}) {
    return Material(
      color: onTap == null ? const Color(0xFFD5DDD7) : TS.greenLight,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: SizedBox(
          width: 32,
          height: 32,
          child: Icon(
            icon,
            size: 18,
            color: onTap == null ? TS.muted : TS.green,
          ),
        ),
      ),
    );
  }

  Widget _itemCard(BuildContext context, CartItem c) {
    final Product p = c.product;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: kCardShadow,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: p.category == 'Insektisida' ? TS.redLight : TS.greenLight,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              ProductCard.iconFor(p.category),
              color: TS.green,
              size: 30,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  p.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Wrap(
                  spacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      rupiah(p.effectivePrice),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: TS.price,
                      ),
                    ),
                    if (p.promoPrice != null)
                      Text(
                        rupiah(p.price),
                        style: const TextStyle(
                          fontSize: 11,
                          color: TS.muted,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _qtyButton(
                      icon: Icons.remove,
                      onTap: c.qty > 1
                          ? () => _changeQty(context, c, c.qty - 1)
                          : null,
                    ),
                    Container(
                      width: 40,
                      alignment: Alignment.center,
                      child: Text(
                        '${c.qty}',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    _qtyButton(
                      icon: Icons.add,
                      onTap: () => _changeQty(context, c, c.qty + 1),
                    ),
                    const Spacer(),
                    Text(
                      rupiah(p.effectivePrice * c.qty),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Hapus',
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.delete_outline, color: TS.red, size: 22),
            onPressed: () {
              AppState.I.removeFromCartRemote(c).then((err) {
                if (!context.mounted) return;
                showMsg(context, err ?? '${p.name} dihapus dari keranjang');
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _bottomBar(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: TS.line)),
      ),
      padding: const EdgeInsets.all(16),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Subtotal',
                    style: TextStyle(fontSize: 12, color: TS.textSoft),
                  ),
                  Text(
                    rupiah(AppState.I.cartTotal),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: TS.green,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 52,
              child: ElevatedButton(
                style: tsPrimaryButton().copyWith(
                  padding: const WidgetStatePropertyAll(
                    EdgeInsets.symmetric(horizontal: 28),
                  ),
                ),
                onPressed: () => _checkout(context),
                child: Text('Checkout (${AppState.I.cartCount})'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.I,
      builder: (context, _) {
        final List<CartItem> cart = AppState.I.cart;

        Widget body;
        if (!AppState.I.loggedIn) {
          body = EmptyState(
            icon: Icons.lock_outline,
            text: 'Masuk untuk melihat dan mengisi keranjang',
            actionLabel: 'Masuk / Daftar',
            onAction: () => requireLogin(context),
          );
        } else if (cart.isEmpty) {
          body = EmptyState(
            icon: Icons.shopping_cart_outlined,
            text: 'Keranjang masih kosong',
            actionLabel: 'Belanja Sekarang',
            onAction: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProductListScreen()),
            ),
          );
        } else {
          body = ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: cart.length,
            itemBuilder: (_, i) => _itemCard(context, cart[i]),
          );
        }

        return Scaffold(
          backgroundColor: TS.bg,
          appBar: tsAppBar(context, 'Keranjang'),
          body: body,
          bottomNavigationBar: (AppState.I.loggedIn && cart.isNotEmpty)
              ? _bottomBar(context)
              : null,
        );
      },
    );
  }
}
