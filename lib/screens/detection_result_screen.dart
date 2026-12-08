import 'dart:typed_data';

import 'package:flutter/material.dart';

import 'app_common.dart';
import 'app_state.dart';
import 'product_detail_screen.dart';
import 'product_list_screen.dart';

/// Hasil deteksi (FR9-FR12, FR35, FR36).
class DetectionResultScreen extends StatelessWidget {
  final String plant;
  final Uint8List photo;
  final DetectionResult result;

  const DetectionResultScreen({
    super.key,
    required this.plant,
    required this.photo,
    required this.result,
  });

  Widget _numbered(List<String> items) {
    return Column(
      children: [
        for (int i = 0; i < items.length; i++)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 22,
                  height: 22,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: TS.green,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '${i + 1}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      items[i],
                      style: const TextStyle(
                        fontSize: 13,
                        color: TS.textSoft,
                        height: 1.4,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _label(String t) {
    return Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 2),
      child: Text(
        t,
        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
      ),
    );
  }

  Product? _alternative(Product p) {
    for (final Product q in AppState.I.products) {
      if (q.category == p.category && q.stock > 0 && q.id != p.id) return q;
    }
    return null;
  }

  Future<void> _add(BuildContext context, Product p) async {
    if (!await requireLogin(context)) return;
    if (!context.mounted) return;
    final String? err = await AppState.I.addToCartRemote(p);
    showMsg(context, err ?? '${p.name} masuk keranjang');
  }

  void _open(BuildContext context, Product p) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ProductDetailScreen(product: p)),
    );
  }

  Widget _productTile(BuildContext context, Product p) {
    final bool out = p.stock <= 0;
    final Product? alt = out ? _alternative(p) : null;
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: TS.bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDCE5D9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () => _open(context, p),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: TS.greenMid,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.science, color: TS.green),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p.name,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Row(
                        children: [
                          Text(
                            rupiah(p.effectivePrice),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: TS.price,
                            ),
                          ),
                          if (p.promoPrice != null) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 1,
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
                          ],
                        ],
                      ),
                      Text(
                        out ? 'Stok habis' : 'Stok ${p.stock}',
                        style: TextStyle(
                          fontSize: 12,
                          color: out ? TS.red : TS.textSoft,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (out && alt != null) ...[
            const SizedBox(height: 8),
            Text(
              'Alternatif: ${alt.name} (${rupiah(alt.effectivePrice)})',
              style: const TextStyle(fontSize: 12, color: TS.green),
            ),
          ],
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            height: 40,
            child: ElevatedButton(
              style: tsPrimaryButton(radius: 12),
              onPressed: out ? null : () => _add(context, p),
              child: Text(
                out ? 'Stok Habis' : '+ Keranjang',
                style: const TextStyle(fontSize: 13),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _lowConfidence(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF4DC),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Color(0xFF7A4A0B)),
              SizedBox(width: 8),
              Text(
                'Hasil kurang pasti',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Tingkat keyakinan hanya ${(result.confidence * 100).round()}%, atau tanaman pada foto tidak sesuai dengan yang dipilih. Ulangi foto dengan daun yang jelas, cukup cahaya, dan sesuai tanaman ($plant).',
            style: const TextStyle(
              fontSize: 13,
              color: TS.textSoft,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              style: tsPrimaryButton(),
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.camera_alt, size: 18),
              label: const Text('Foto Ulang'),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Disease d = result.disease;
    final bool low = result.confidence < DetectionService.minConfidence;
    final int pct = (result.confidence * 100).round();
    return Scaffold(
      backgroundColor: TS.bg,
      appBar: tsAppBar(context, 'Hasil Deteksi'),
      body: ListenableBuilder(
        listenable: AppState.I,
        builder: (context, _) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: Image.memory(
                    photo,
                    height: 180,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: 14),
                if (!AppState.I.loggedIn) ...[
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF4DC),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.info_outline,
                          color: Color(0xFF7A4A0B),
                        ),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Text(
                            'Hasil deteksi tamu tidak disimpan. Masuk untuk menyimpan riwayat dan membeli obat.',
                            style: TextStyle(fontSize: 12, height: 1.4),
                          ),
                        ),
                        TextButton(
                          onPressed: () => requireLogin(context),
                          child: const Text('Masuk'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
                if (low)
                  _lowConfidence(context)
                else ...[
                  Container(
                    width: double.infinity,
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: kCardShadow,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(height: 5, color: TS.red),
                        Padding(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'HASIL DIAGNOSA AI',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.6,
                                      color: TS.textSoft,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: TS.redLight,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      'Akurasi $pct%',
                                      style: const TextStyle(
                                        color: Color(0xFF9B2C1C),
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                d.name,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '$plant • Daun',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: TS.textSoft,
                                ),
                              ),
                              const SizedBox(height: 10),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: LinearProgressIndicator(
                                  value: result.confidence,
                                  minHeight: 8,
                                  color: TS.green,
                                  backgroundColor: TS.line,
                                ),
                              ),
                              _label('Gejala'),
                              Text(
                                d.symptoms,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: TS.textSoft,
                                  height: 1.5,
                                ),
                              ),
                              _label('Penyebab'),
                              Text(
                                d.cause,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: TS.textSoft,
                                  height: 1.5,
                                ),
                              ),
                              _label('Cara Penanganan'),
                              _numbered(d.handling),
                              const SizedBox(height: 12),
                              const Text(
                                'Hasil ini bersifat saran awal dan bukan pengganti konsultasi dengan penyuluh pertanian.',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: TS.muted,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                              const Divider(height: 28, color: TS.line),
                              const Text(
                                'Rekomendasi Obat / Solusi',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 14,
                                ),
                              ),
                              for (final String id in d.productIds)
                                if (AppState.I.productById(id) != null)
                                  _productTile(
                                    context,
                                    AppState.I.productById(id)!,
                                  ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton.icon(
                      style: tsPrimaryButton(),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ProductListScreen(),
                        ),
                      ),
                      icon: const Icon(Icons.shopping_bag, size: 20),
                      label: const Text('Buka Toko Obat'),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
