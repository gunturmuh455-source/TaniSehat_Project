import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'app_common.dart';
import 'app_state.dart';
import 'detection_result_screen.dart';

/// Layar "Scan Tanaman": pilih/cari tanaman, ambil atau upload foto daun,
/// lalu tekan Konfirmasi (sesuai sketsa dan SRS FR4-FR8).
class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  String? _plant = 'Cabai';
  Uint8List? _bytes;
  bool _busy = false;

  Future<void> _choosePlant() async {
    final String? res = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (_) => const _PlantSheet(),
    );
    if (res != null && mounted) setState(() => _plant = res);
  }

  Future<void> _pick(ImageSource source) async {
    final Uint8List? b = await pickValidImage(context, source);
    if (b != null && mounted) setState(() => _bytes = b);
  }

  Future<void> _confirm() async {
    final String? plant = _plant;
    final Uint8List? bytes = _bytes;
    if (plant == null) {
      showMsg(context, 'Pilih tanaman terlebih dahulu');
      return;
    }
    if (bytes == null) {
      showMsg(context, 'Ambil atau upload foto daun terlebih dahulu');
      return;
    }
    setState(() => _busy = true);
    late final DetectionResult result;
    try {
      result = await DetectionService.detect(plant: plant, bytes: bytes);
    } catch (error) {
      if (!mounted) return;
      setState(() => _busy = false);
      showMsg(context, 'Deteksi gagal: $error');
      return;
    }
    if (!mounted) return;
    setState(() => _busy = false);
    // FR13/FR35: hanya pengguna login yang riwayatnya disimpan.
    if (AppState.I.loggedIn &&
        result.confidence >= DetectionService.minConfidence) {
      AppState.I.addDetection(
        DetectionRecord(
          plant: plant,
          disease: result.disease.name,
          confidence: result.confidence,
          time: DateTime.now(),
          photo: bytes,
        ),
      );
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            DetectionResultScreen(plant: plant, photo: bytes, result: result),
      ),
    );
  }

  Widget _plantField() {
    final bool chosen = _plant != null;
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: _choosePlant,
        child: Container(
          height: 56,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: chosen ? TS.green : TS.line,
              width: chosen ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              const Icon(Icons.eco, color: TS.green),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  _plant ?? 'Pilih Tanaman',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: chosen ? TS.text : TS.muted,
                  ),
                ),
              ),
              const Icon(Icons.keyboard_arrow_down, color: TS.muted),
            ],
          ),
        ),
      ),
    );
  }

  Widget _photoArea() {
    return GestureDetector(
      onTap: () => _pick(ImageSource.camera),
      child: Container(
        height: 280,
        width: double.infinity,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: const Color(0x801F6B3A), width: 1.5),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFDCEBD8), Color(0xFFBFD9BA)],
          ),
        ),
        child: _bytes == null
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 76,
                    height: 76,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.camera_alt,
                      size: 36,
                      color: TS.green,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Ketuk untuk memotret daun',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'atau pilih foto dari galeri',
                    style: TextStyle(fontSize: 12, color: TS.textSoft),
                  ),
                ],
              )
            : Stack(
                fit: StackFit.expand,
                children: [
                  Image.memory(_bytes!, fit: BoxFit.cover),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: CircleIconButton(
                      icon: Icons.close,
                      label: 'Hapus foto',
                      color: TS.red,
                      onTap: () => setState(() => _bytes = null),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool ready = _plant != null && _bytes != null;
    return Scaffold(
      backgroundColor: TS.bg,
      appBar: tsAppBar(
        context,
        'Scan Tanaman',
        back: Navigator.canPop(context),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _plantField(),
                const SizedBox(height: 8),
                const Row(
                  children: [
                    Icon(Icons.info_outline, size: 14, color: TS.muted),
                    SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Mode utama: scan daun cabai. Tanaman lain yang masih didukung: Tomat dan Jagung.',
                        style: TextStyle(fontSize: 11, color: TS.muted),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _photoArea(),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: TS.green,
                      backgroundColor: Colors.white,
                      side: const BorderSide(color: TS.green, width: 1.5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      textStyle: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                    onPressed: () => _pick(ImageSource.gallery),
                    icon: const Icon(Icons.upload, size: 20),
                    label: const Text('Upload Foto'),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    style: tsPrimaryButton().copyWith(
                      backgroundColor: WidgetStatePropertyAll(
                        ready ? TS.green : const Color(0xFF9DB5A4),
                      ),
                    ),
                    onPressed: _busy ? null : _confirm,
                    child: const Text('Konfirmasi'),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  AppState.I.loggedIn
                      ? 'Format JPG/PNG, maksimal 5 MB. Hasil disimpan ke riwayat deteksi.'
                      : 'Format JPG/PNG, maksimal 5 MB. Tanpa login, hasil deteksi tidak disimpan.',
                  style: const TextStyle(fontSize: 11, color: TS.muted),
                ),
              ],
            ),
          ),
          if (_busy)
            Positioned.fill(
              child: Container(
                color: const Color(0x80000000),
                alignment: Alignment.center,
                child: const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: Colors.white),
                    SizedBox(height: 12),
                    Text(
                      'Menganalisis foto...',
                      style: TextStyle(color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: 1),
    );
  }
}

class _PlantSheet extends StatefulWidget {
  const _PlantSheet();

  @override
  State<_PlantSheet> createState() => _PlantSheetState();
}

class _PlantSheetState extends State<_PlantSheet> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final List<Plant> list = kPlants
        .where((p) => p.name.toLowerCase().contains(_q.trim().toLowerCase()))
        .toList();
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Pilih Tanaman',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
            ),
            const SizedBox(height: 12),
            TextField(
              onChanged: (v) => setState(() => _q = v),
              decoration: InputDecoration(
                hintText: 'Cari tanaman (cabai, tomat, jagung)',
                hintStyle: const TextStyle(fontSize: 13),
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: TS.bg,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 8),
            if (list.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Text(
                  'Tanaman belum didukung. Saat ini tersedia Cabai, Tomat, dan Jagung.',
                  style: TextStyle(color: TS.textSoft),
                ),
              )
            else
              for (final Plant p in list)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: TS.greenLight,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.eco, color: TS.green),
                  ),
                  title: Text(
                    p.name,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(p.note),
                  onTap: () => Navigator.pop(context, p.name),
                ),
          ],
        ),
      ),
    );
  }
}
