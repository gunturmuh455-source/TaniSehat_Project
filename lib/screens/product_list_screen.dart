import 'package:flutter/material.dart';

import 'app_common.dart';
import 'app_state.dart';
import 'product_detail_screen.dart';

/// Toko Obat: katalog, pencarian, dan filter kategori (FR14, FR15).
class ProductListScreen extends StatefulWidget {
  final String initialQuery;

  const ProductListScreen({super.key, this.initialQuery = ''});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  late final TextEditingController _c = TextEditingController(
    text: widget.initialQuery,
  );
  String _cat = 'Semua';

  @override
  void initState() {
    super.initState();
    AppState.I.loadProducts();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  bool _matches(Product p, String q) {
    if (_cat != 'Semua' && p.category != _cat) return false;
    if (q.isEmpty) return true;
    if (p.name.toLowerCase().contains(q)) return true;
    if (p.category.toLowerCase().contains(q)) return true;
    // Cari berdasarkan penyakit yang ditangani.
    return kDiseases.any(
      (Disease d) =>
          d.name.toLowerCase().contains(q) && d.productIds.contains(p.id),
    );
  }

  Widget _chip(String label) {
    final bool sel = _cat == label;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Material(
        color: sel ? TS.green : Colors.white,
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: () => setState(() => _cat = label),
          child: Container(
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            alignment: Alignment.center,
            child: Text(
              label,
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

  @override
  Widget build(BuildContext context) {
    final String q = _c.text.trim().toLowerCase();
    return Scaffold(
      backgroundColor: TS.bg,
      appBar: tsAppBar(
        context,
        'Toko Obat',
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Center(child: CartIconButton(background: TS.greenLight)),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: AppState.I,
        builder: (context, _) {
          final List<Product> list = AppState.I.products
              .where((p) => _matches(p, q))
              .toList();
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                child: TextField(
                  controller: _c,
                  onChanged: (_) => setState(() {}),
                  style: const TextStyle(fontSize: 14),
                  decoration: InputDecoration(
                    hintText: 'Cari nama obat, kategori, atau penyakit',
                    hintStyle: const TextStyle(fontSize: 13, color: TS.muted),
                    prefixIcon: const Icon(Icons.search, color: TS.muted),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(20, 12, 12, 8),
                child: Row(
                  children: [
                    _chip('Semua'),
                    for (final String c in kCategories) _chip(c),
                  ],
                ),
              ),
              Expanded(
                child: list.isEmpty
                    ? const EmptyState(
                        icon: Icons.search_off,
                        text: 'Produk tidak ditemukan',
                      )
                    : GridView.builder(
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                              mainAxisExtent: 252,
                            ),
                        itemCount: list.length,
                        itemBuilder: (_, i) => ProductCard(product: list[i]),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Kartu produk yang dipakai di beranda dan toko. Tinggi disarankan 252.
class ProductCard extends StatelessWidget {
  final Product product;

  const ProductCard({super.key, required this.product});

  static IconData iconFor(String category) {
    if (category == 'Pupuk') return Icons.eco;
    if (category == 'Insektisida') return Icons.bug_report;
    return Icons.science;
  }

  Future<void> _add(BuildContext context) async {
    if (!await requireLogin(context)) return;
    if (!context.mounted) return;
    final String? err = await AppState.I.addToCartRemote(product);
    showMsg(context, err ?? '${product.name} masuk keranjang');
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.I,
      builder: (context, _) {
        final Product p = product;
        final bool out = p.stock <= 0;
        return GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => ProductDetailScreen(product: p)),
          ),
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: kCardShadow,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    Container(
                      height: 92,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: p.category == 'Insektisida'
                            ? TS.redLight
                            : TS.greenLight,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        iconFor(p.category),
                        size: 40,
                        color: TS.green,
                      ),
                    ),
                    if (p.promoPrice != null)
                      Positioned(
                        top: 6,
                        left: 6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: TS.amber,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'PROMO',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: TS.greenDark,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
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
                    ],
                  ),
                ),
                SizedBox(
                  width: double.infinity,
                  height: 40,
                  child: ElevatedButton(
                    style: tsPrimaryButton(radius: 12),
                    onPressed: out ? null : () => _add(context),
                    child: Text(
                      out ? 'Stok Habis' : '+ Keranjang',
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
