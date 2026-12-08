import 'package:flutter/material.dart';

import 'app_common.dart';
import 'app_state.dart';

/// Kelola alamat pengiriman (FR3): tambah, ubah, hapus; boleh lebih dari satu.
class AddressScreen extends StatelessWidget {
  const AddressScreen({super.key});

  void _form(BuildContext context, {int? index}) {
    final ShipAddress? old = index == null ? null : AppState.I.addresses[index];
    final TextEditingController name = TextEditingController(
      text: old?.name ?? '',
    );
    final TextEditingController phone = TextEditingController(
      text: old?.phone ?? '',
    );
    final TextEditingController full = TextEditingController(
      text: old?.full ?? '',
    );
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(index == null ? 'Tambah Alamat' : 'Ubah Alamat'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: name,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Nama penerima'),
              ),
              TextField(
                controller: phone,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'No. HP'),
              ),
              TextField(
                controller: full,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Alamat lengkap'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: tsPrimaryButton(radius: 12),
            onPressed: () async {
              if (name.text.trim().isEmpty ||
                  phone.text.trim().isEmpty ||
                  full.text.trim().isEmpty) {
                showMsg(ctx, 'Semua kolom wajib diisi');
                return;
              }
              if (index == null) {
                final err = await AppState.I.addAddressRemote(ShipAddress(
                  name.text.trim(), phone.text.trim(), full.text.trim()));
                if (err != null) { showMsg(ctx, err); return; }
              } else {
                final err = await AppState.I.updateAddressRemote(index, name.text.trim(), phone.text.trim(), full.text.trim());
                if (err != null) { showMsg(ctx, err); return; }
              }
              Navigator.pop(ctx);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: TS.bg,
      appBar: tsAppBar(context, 'Alamat Pengiriman'),
      body: ListenableBuilder(
        listenable: AppState.I,
        builder: (context, _) {
          final List<ShipAddress> list = AppState.I.addresses;
          if (list.isEmpty) {
            return const EmptyState(
              icon: Icons.location_off_outlined,
              text: 'Belum ada alamat pengiriman',
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: list.length,
            itemBuilder: (_, i) {
              final ShipAddress a = list[i];
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: kCardShadow,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.location_on, color: TS.red),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            a.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${a.full}\n${a.phone}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: TS.textSoft,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Ubah',
                      icon: const Icon(Icons.edit, color: TS.green, size: 20),
                      onPressed: () => _form(context, index: i),
                    ),
                    IconButton(
                      tooltip: 'Hapus',
                      icon: const Icon(
                        Icons.delete_outline,
                        color: TS.red,
                        size: 20,
                      ),
                      onPressed: () async {
                        final err = await AppState.I.removeAddressRemote(i);
                        if (err != null && context.mounted) showMsg(context, err);
                      },
                    ),
                  ],
                ),
              );
            },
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
            child: ElevatedButton.icon(
              style: tsPrimaryButton(),
              onPressed: () => _form(context),
              icon: const Icon(Icons.add_location_alt, size: 20),
              label: const Text('Tambah Alamat'),
            ),
          ),
        ),
      ),
    );
  }
}

/// Riwayat deteksi pengguna yang login (FR13).
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: TS.bg,
      appBar: tsAppBar(context, 'Riwayat Deteksi'),
      body: ListenableBuilder(
        listenable: AppState.I,
        builder: (context, _) {
          final List<DetectionRecord> list = AppState.I.history;
          if (list.isEmpty) {
            return const EmptyState(
              icon: Icons.history,
              text: 'Belum ada riwayat deteksi. Coba scan daun tanaman Anda.',
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: list.length,
            itemBuilder: (_, i) {
              final DetectionRecord r = list[i];
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: kCardShadow,
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.memory(
                        r.photo,
                        width: 64,
                        height: 64,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            r.disease,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            '${r.plant} • Daun • ${(r.confidence * 100).round()}%',
                            style: const TextStyle(
                              fontSize: 12,
                              color: TS.textSoft,
                            ),
                          ),
                          Text(
                            fmtDate(r.time),
                            style: const TextStyle(
                              fontSize: 11,
                              color: TS.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

/// Notifikasi pesanan (FR24).
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: TS.bg,
      appBar: tsAppBar(context, 'Notifikasi'),
      body: ListenableBuilder(
        listenable: AppState.I,
        builder: (context, _) {
          final List<AppNotice> list = AppState.I.notices;
          if (list.isEmpty) {
            return const EmptyState(
              icon: Icons.notifications_none,
              text: 'Belum ada notifikasi',
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: list.length,
            itemBuilder: (_, i) {
              final AppNotice n = list[i];
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: kCardShadow,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.local_shipping, color: TS.green),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(n.text, style: const TextStyle(fontSize: 13)),
                          const SizedBox(height: 2),
                          Text(
                            fmtDate(n.time),
                            style: const TextStyle(
                              fontSize: 11,
                              color: TS.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
