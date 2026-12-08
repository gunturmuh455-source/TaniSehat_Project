import 'package:flutter/material.dart';

import 'app_common.dart';
import 'app_state.dart';
import 'product_detail_screen.dart';

/// Promo dan iklan (FR28, FR29). Bisa dilihat tamu; membeli butuh login.
/// Konten video dan AR/VR bersifat opsional dan belum disertakan.
class PromoScreen extends StatelessWidget {
  const PromoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: TS.bg,
      appBar: tsAppBar(context, 'Promo'),
      body: ListenableBuilder(
        listenable: AppState.I,
        builder: (context, _) {
          final List<Product> promos = AppState.I.products
              .where((p) => p.promoPrice != null)
              .toList();
          if (promos.isEmpty) {
            return const EmptyState(
              icon: Icons.local_offer_outlined,
              text: 'Belum ada promo aktif',
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: promos.length,
            itemBuilder: (_, i) {
              final Product p = promos[i];
              final int off = ((1 - p.promoPrice! / p.price) * 100).round();
              return GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ProductDetailScreen(product: p),
                  ),
                ),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 14),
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
                        right: 22,
                        top: 24,
                        child: Icon(
                          Icons.local_offer,
                          size: 48,
                          color: TS.amber,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: TS.amber,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                'HEMAT $off%',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: TS.greenDark,
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            SizedBox(
                              width: 220,
                              child: Text(
                                p.name,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 17,
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Text(
                                  rupiah(p.promoPrice!),
                                  style: const TextStyle(
                                    color: TS.amber,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 18,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  rupiah(p.price),
                                  style: const TextStyle(
                                    color: TS.greenMid,
                                    fontSize: 12,
                                    decoration: TextDecoration.lineThrough,
                                    decorationColor: TS.greenMid,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Periode: 1 - 7 Nov 2026',
                              style: TextStyle(
                                color: TS.greenMid,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
