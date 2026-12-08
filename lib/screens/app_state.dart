
import 'package:flutter/foundation.dart';
import '../services/detection_service.dart' as api_detection;
import '../services/api_service.dart';

// ---------------------------------------------------------------------------
// Konstanta
// ---------------------------------------------------------------------------
const int kMaxImageBytes = 5 * 1024 * 1024; // FR7: ukuran maksimum foto (5 MB)
const int kShippingCost = 12000;
const List<String> kStatuses = [
  'Menunggu Pembayaran',
  'Diproses',
  'Dikirim',
  'Selesai',
  'Dibatalkan',
]; // FR18
const List<String> kCategories = ['Fungisida', 'Insektisida', 'Pupuk']; // FR15

String rupiah(int v) {
  final String s = v.toString();
  final StringBuffer b = StringBuffer();
  for (int i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
    b.write(s[i]);
  }
  return 'Rp $b';
}

String fmtDate(DateTime d) {
  const List<String> m = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];
  final String h = d.hour.toString().padLeft(2, '0');
  final String mi = d.minute.toString().padLeft(2, '0');
  return '${d.day} ${m[d.month - 1]} ${d.year}, $h:$mi';
}

// ---------------------------------------------------------------------------
// Model
// ---------------------------------------------------------------------------
class Plant {
  final String name;
  final String note;
  const Plant(this.name, this.note);
}

// Tanaman yang didukung oleh backend saat ini.
const List<Plant> kPlants = [
  Plant('Tomat', 'Tanaman utama'),
  Plant('Jagung', 'Tanaman tambahan'),
  Plant('Cabai', 'Tanaman utama'),
];

class Product {
  final String id;
  final String name;
  final String category;
  final String desc;
  final List<String> usage;
  final int price;
  final int? promoPrice;
  int stock;

  Product({
    required this.id,
    required this.name,
    required this.category,
    required this.desc,
    required this.usage,
    required this.price,
    required this.stock,
    this.promoPrice,
  });

  int get effectivePrice => promoPrice ?? price;
}

class Disease {
  final String plant;
  final String name;
  final String symptoms;
  final String cause;
  final List<String> handling;
  final List<String> productIds;

  const Disease({
    required this.plant,
    required this.name,
    required this.symptoms,
    required this.cause,
    required this.handling,
    required this.productIds,
  });
}

// CONTOH DATA SEMENTARA. Daftar penyakit final mengikuti dataset tim Sistem Cerdas.
const List<Disease> kDiseases = [
  Disease(
    plant: 'Tomat',
    name: 'Hawar Daun (Late Blight)',
    symptoms: 'Bercak coklat kehitaman tidak beraturan pada daun, tepi bercak tampak basah, lalu daun mengering.',
    cause: 'Jamur sejenis Phytophthora infestans yang berkembang saat udara lembap dan sejuk.',
    handling: [
      'Buang dan musnahkan daun yang terinfeksi.',
      'Atur jarak tanam agar sirkulasi udara baik.',
      'Semprot fungisida sesuai aturan pakai pada pagi hari.',
      'Hindari menyiram bagian daun pada sore hari.',
    ],
    productIds: ['p1', 'p2', 'p3'],
  ),
  Disease(
    plant: 'Jagung',
    name: 'Hawar Daun Northern (Northern Leaf Blight)',
    symptoms: 'Bercak memanjang seperti cerutu berwarna abu-abu kehijauan hingga coklat pada daun.',
    cause: 'Jamur Exserohilum turcicum yang berkembang saat kelembapan tinggi.',
    handling: [
      'Buang sisa tanaman yang terinfeksi.',
      'Lakukan rotasi tanaman pada musim berikutnya.',
      'Semprot fungisida sesuai aturan pakai.',
    ],
    productIds: ['p1', 'p2'],
  ),
  Disease(
    plant: 'Cabai',
    name: 'Bercak Bakteri (Bacterial Spot)',
    symptoms: 'Bercak kecil berair yang dapat berubah cokelat/kehitaman pada daun; hasil citra perlu dikonfirmasi di lapangan.',
    cause: 'Kelas model menunjukkan gejala yang berkaitan dengan bercak bakteri; penyebab pasti perlu pemeriksaan lapangan.',
    handling: [
      'Gunakan bibit sehat dan hindari bekerja pada tanaman saat daun basah.',
      'Buang bagian tanaman yang terinfeksi dan bersihkan alat.',
      'Kurangi percikan air serta lakukan rotasi tanaman.',
    ],
    productIds: [],
  ),
];

class DetectionResult {
  final Disease disease;
  final double confidence;
  const DetectionResult(this.disease, this.confidence);
}

class DetectionService {
  /// FR9: di bawah ambang ini hasil dianggap kurang pasti.
  static const double minConfidence = 0.70;

  /// Prediksi nyata melalui FastAPI. Detail penyakit dan rekomendasi
  /// diambil dari SQLite melalui respons endpoint /predict.
  static Future<DetectionResult> detect({
    required String plant,
    required Uint8List bytes,
  }) async {
    final Map<String, dynamic> data = await api_detection.DetectionService.detect(
      plant: plant,
      bytes: bytes,
    );
    final List<dynamic> rawHandling = data['handling'] is List
        ? data['handling'] as List<dynamic>
        : <dynamic>[];
    final List<dynamic> rawProducts = data['recommended_products'] is List
        ? data['recommended_products'] as List<dynamic>
        : <dynamic>[];
    final Disease disease = Disease(
      plant: plant,
      name: data['disease_name']?.toString() ?? 'Tidak diketahui',
      symptoms: data['symptoms']?.toString() ?? 'Informasi gejala belum tersedia.',
      cause: data['cause']?.toString() ?? 'Informasi penyebab belum tersedia.',
      handling: rawHandling.map((e) => e.toString()).toList(),
      productIds: rawProducts
          .whereType<Map>()
          .map((e) => e['kode']?.toString() ?? '')
          .where((e) => e.isNotEmpty)
          .toList(),
    );
    final double confidence = ((data['confidence'] as num?)?.toDouble() ?? 0) / 100;
    return DetectionResult(disease, confidence);
  }
}

class DetectionRecord {
  final String plant;
  final String disease;
  final double confidence;
  final DateTime time;
  final Uint8List photo;
  const DetectionRecord({
    required this.plant,
    required this.disease,
    required this.confidence,
    required this.time,
    required this.photo,
  });
}

class CartItem {
  final Product product;
  int qty;
  CartItem(this.product, this.qty);
}

class ShipAddress {
  String name;
  String phone;
  String full;
  int? id;
  ShipAddress(this.name, this.phone, this.full, {this.id});
}

class OrderItem {
  final String productId;
  final String name;
  final int qty;
  final int price;
  const OrderItem(this.productId, this.name, this.qty, this.price);
}

class ShopOrder {
  final String no;
  final DateTime time;
  String status;
  final List<OrderItem> items;
  final int total;
  final String payment;
  final String address;
  bool proofUploaded;

  ShopOrder({
    required this.no,
    required this.time,
    required this.status,
    required this.items,
    required this.total,
    required this.payment,
    required this.address,
    this.proofUploaded = false,
  });
}

class AppNotice {
  final String text;
  final DateTime time;
  const AppNotice(this.text, this.time);
}

class _Account {
  final String name;
  final String password;
  const _Account(this.name, this.password);
}

List<Product> _seedProducts() {
  return [
    Product(
      id: 'p1',
      name: 'Fungisida Pembasmi Jamur 500ml',
      category: 'Fungisida',
      desc: 'Obat semprot khusus mengatasi jamur Bercak Daun / Busuk.',
      usage: [
        'Campurkan 2 tutup botol ke 1 liter air.',
        'Semprotkan secara merata pada pagi hari.',
      ],
      price: 45000,
      promoPrice: 39000,
      stock: 25,
    ),
    Product(
      id: 'p2',
      name: 'Fungisida Antrasol 250gr',
      category: 'Fungisida',
      desc:
          'Fungisida untuk mengendalikan jamur penyebab bercak dan hawar daun.',
      usage: [
        'Larutkan 2 sendok makan ke 1 liter air.',
        'Semprot rata ke seluruh permukaan daun.',
      ],
      price: 52000,
      stock: 12,
    ),
    Product(
      id: 'p3',
      name: 'Fungisida Tembaga Cair 500ml',
      category: 'Fungisida',
      desc:
          'Fungisida berbahan tembaga untuk pencegahan dan pengendalian jamur.',
      usage: [
        'Campurkan 3 tutup botol ke 1 liter air.',
        'Semprotkan setiap 7 hari sekali.',
      ],
      price: 38000,
      stock: 0,
    ),
    Product(
      id: 'p4',
      name: 'Pestisida Hama 500ml',
      category: 'Insektisida',
      desc: 'Insektisida untuk mengendalikan hama pengganggu daun.',
      usage: [
        'Campurkan 2 tutup botol ke 1 liter air.',
        'Semprotkan pada sore hari.',
      ],
      price: 50000,
      stock: 30,
    ),
    Product(
      id: 'p5',
      name: 'Insektisida Ulat Daun 250ml',
      category: 'Insektisida',
      desc: 'Insektisida khusus untuk ulat pemakan daun.',
      usage: [
        'Campurkan 1 tutup botol ke 1 liter air.',
        'Semprotkan saat ulat mulai terlihat.',
      ],
      price: 42000,
      stock: 18,
    ),
    Product(
      id: 'p6',
      name: 'Pupuk NPK 1kg',
      category: 'Pupuk',
      desc: 'Pupuk majemuk untuk menunjang pertumbuhan dan hasil panen.',
      usage: [
        'Taburkan di sekitar pangkal tanaman.',
        'Siram setelah penaburan.',
      ],
      price: 35000,
      stock: 40,
    ),
    Product(
      id: 'p7',
      name: 'Pupuk Organik Cair 1L',
      category: 'Pupuk',
      desc: 'Pupuk organik cair untuk menyuburkan tanah dan tanaman.',
      usage: [
        'Campurkan 1 tutup botol ke 1 liter air.',
        'Siramkan ke tanah di sekitar tanaman.',
      ],
      price: 30000,
      promoPrice: 25000,
      stock: 22,
    ),
  ];
}

// ---------------------------------------------------------------------------
// State aplikasi (di memori). Ganti dengan REST API + penyimpanan server nanti.
// ---------------------------------------------------------------------------
class AppState extends ChangeNotifier {
  AppState._();
  static final AppState I = AppState._();

  bool loggedIn = false;
  String userName = 'Tamu';
  String userEmail = '';

  final Map<String, _Account> _accounts = {}; // fallback demo bila backend belum tersedia
  final List<Product> products = _seedProducts();
  final List<CartItem> cart = [];
  final List<ShopOrder> orders = [];
  final List<DetectionRecord> history = [];
  final List<ShipAddress> addresses = [];
  final List<AppNotice> notices = [];
  int _orderSeq = 12;

  bool loadingProducts = false;
  String? backendError;

  Future<void> loadProducts() async {
    loadingProducts = true;
    backendError = null;
    notifyListeners();
    try {
      final data = await ApiService.getProducts();
      final raw = data['products'];
      if (raw is List) {
        final loaded = raw.whereType<Map>().map((m) {
          final row = Map<String, dynamic>.from(m);
          return Product(
            id: row['kode'].toString(),
            name: row['nama']?.toString() ?? '',
            category: row['kategori']?.toString() ?? 'Lainnya',
            desc: row['deskripsi']?.toString() ?? '',
            usage: const <String>[],
            price: (row['harga'] as num?)?.toInt() ?? 0,
            promoPrice: (row['harga_promo'] as num?)?.toInt(),
            stock: (row['stok'] as num?)?.toInt() ?? 0,
          );
        }).toList();
        products
          ..clear()
          ..addAll(loaded);
      }
    } catch (e) {
      backendError = e.toString();
    } finally {
      loadingProducts = false;
      notifyListeners();
    }
  }

  Future<String?> loginWithBackend(String email, String password) async {
    try {
      final data = await ApiService.login(email: email.trim(), password: password);
      final user = Map<String, dynamic>.from(data['user'] ?? const {});
      loggedIn = true;
      userName = user['nama']?.toString() ?? 'Pengguna';
      userEmail = user['email']?.toString() ?? email.trim();
      await Future.wait([_loadRemoteCart(), _loadRemoteAddresses(), _loadRemoteOrders()]);
      notifyListeners();
      return null;
    } catch (e) { return _message(e); }
  }

  Future<String?> registerWithBackend(String name, String email, String password) async {
    try {
      final data = await ApiService.register(name: name.trim(), email: email.trim(), password: password);
      final user = Map<String, dynamic>.from(data['user'] ?? const {});
      loggedIn = true;
      userName = user['nama']?.toString() ?? name.trim();
      userEmail = user['email']?.toString() ?? email.trim();
      await Future.wait([_loadRemoteCart(), _loadRemoteAddresses(), _loadRemoteOrders()]);
      notifyListeners();
      return null;
    } catch (e) { return _message(e); }
  }

  String _message(Object e) => e.toString().replaceFirst('Exception: ', '');

  Future<void> _loadRemoteCart() async {
    final data = await ApiService.getCart();
    final raw = data['items'];
    if (raw is! List) return;
    cart.clear();
    for (final item in raw.whereType<Map>()) {
      final row = Map<String, dynamic>.from(item);
      final id = row['kode']?.toString() ?? '';
      var product = productById(id);
      product ??= Product(id: id, name: row['nama']?.toString() ?? id,
        category: row['kategori']?.toString() ?? '', desc: '', usage: const [],
        price: (row['harga'] as num?)?.toInt() ?? 0,
        promoPrice: (row['harga_promo'] as num?)?.toInt(),
        stock: (row['stok'] as num?)?.toInt() ?? 0);
      if (!products.any((p) => p.id == id)) products.add(product);
      cart.add(CartItem(product, (row['jumlah'] as num?)?.toInt() ?? 1));
    }
  }

  Future<void> _loadRemoteAddresses() async {
    final data = await ApiService.getAddresses();
    addresses.clear();
    for (final item in (data['addresses'] as List? ?? const []).whereType<Map>()) {
      final row = Map<String, dynamic>.from(item);
      addresses.add(ShipAddress(row['nama_penerima']?.toString() ?? '',
        row['telepon']?.toString() ?? '', row['alamat_lengkap']?.toString() ?? '',
        id: (row['id'] as num?)?.toInt()));
    }
  }

  Future<String?> addToCartRemote(Product p, {int qty = 1}) async {
    try {
      await ApiService.addCartItem(productCode: p.id, quantity: qty);
      await _loadRemoteCart();
      notifyListeners();
      return null;
    } catch (e) { return _message(e); }
  }

  Future<String?> refreshAccountData() async {
    try {
      await Future.wait([_loadRemoteCart(), _loadRemoteAddresses(), _loadRemoteOrders()]);
      notifyListeners();
      return null;
    } catch (e) { return _message(e); }
  }

  Future<void> _loadRemoteOrders() async {
    final data = await ApiService.getOrders();
    orders.clear();
    for (final item in (data['orders'] as List? ?? const []).whereType<Map>()) {
      final row = Map<String, dynamic>.from(item);
      final items = (row['items'] as List? ?? const []).whereType<Map>().map((x) {
        final v = Map<String, dynamic>.from(x);
        return OrderItem(v['produk_kode']?.toString() ?? '', v['nama_produk']?.toString() ?? '',
          (v['jumlah'] as num?)?.toInt() ?? 0, (v['harga_satuan'] as num?)?.toInt() ?? 0);
      }).toList();
      orders.add(ShopOrder(no: row['nomor']?.toString() ?? '',
        time: DateTime.tryParse(row['dibuat_pada']?.toString() ?? '') ?? DateTime.now(),
        status: row['status']?.toString() ?? 'Diproses', items: items,
        total: (row['total'] as num?)?.toInt() ?? 0,
        payment: row['metode_pembayaran']?.toString() ?? '',
        address: row['alamat_snapshot']?.toString() ?? ''));
    }
  }

  Future<String?> addAddressRemote(ShipAddress address) async {
    try {
      final data = await ApiService.addAddress(recipient: address.name,
        phone: address.phone, fullAddress: address.full, primary: addresses.isEmpty);
      address.id = (data['address_id'] as num?)?.toInt();
      addresses.insert(0, address);
      notifyListeners();
      return null;
    } catch (e) { return _message(e); }
  }

  Future<String?> placeOrderRemote({required String payment, required ShipAddress address}) async {
    if (cart.isEmpty) return 'Keranjang kosong';
    if (address.id == null) return 'Alamat belum tersimpan di server. Simpan ulang alamat.';
    try {
      final data = await ApiService.checkout(addressId: address.id!, paymentMethod: payment);
      await Future.wait([_loadRemoteCart(), _loadRemoteOrders(), loadProducts()]);
      final number = data['nomor']?.toString() ?? 'Pesanan';
      final status = data['status']?.toString() ?? 'Diproses';
      _notice('Pesanan $number dibuat. Status: $status');
      notifyListeners();
      return null;
    } catch (e) { return _message(e); }
  }

  Future<String?> removeFromCartRemote(CartItem item) async {
    try {
      await ApiService.removeCartItem(item.product.id);
      await _loadRemoteCart();
      notifyListeners();
      return null;
    } catch (e) { return _message(e); }
  }

  Future<String?> setQtyRemote(CartItem item, int quantity) async {
    if (quantity < 1) return null;
    try {
      await ApiService.updateCartItem(productCode: item.product.id, quantity: quantity);
      await _loadRemoteCart();
      notifyListeners();
      return null;
    } catch (e) { return _message(e); }
  }

  Product? productById(String id) {
    for (final Product p in products) {
      if (p.id == id) return p;
    }
    return null;
  }

  int get cartCount => cart.fold(0, (int s, CartItem c) => s + c.qty);
  int get cartTotal =>
      cart.fold(0, (int s, CartItem c) => s + c.product.effectivePrice * c.qty);

  // --- Akun (FR1, FR2) ---
  String? register(String name, String email, String pass) {
    final String key = email.trim().toLowerCase();
    if (_accounts.containsKey(key)) return 'Email sudah terdaftar';
    _accounts[key] = _Account(name.trim(), pass);
    return null;
  }

  bool login(String email, String pass) {
    final String key = email.trim().toLowerCase();
    final _Account? acc = _accounts[key];
    if (acc == null || acc.password != pass) return false;
    loggedIn = true;
    userName = acc.name;
    userEmail = key;
    notifyListeners();
    return true;
  }

  void logout() {
    ApiService.logout();
    loggedIn = false;
    userName = 'Tamu';
    userEmail = '';
    cart.clear();
    orders.clear();
    history.clear();
    addresses.clear();
    notices.clear();
    notifyListeners();
  }

  void updateName(String name) {
    userName = name.trim();
    notifyListeners();
  }

  // --- Alamat (FR3) ---
  void addAddress(ShipAddress a) {
    addresses.add(a);
    notifyListeners();
  }

  Future<String?> updateAddressRemote(int i, String name, String phone, String full) async {
    try {
      final address = addresses[i];
      if (address.id == null) return 'Alamat tidak memiliki ID server.';
      await ApiService.updateAddress(address.id!, recipient: name, phone: phone, fullAddress: full);
      address..name = name..phone = phone..full = full;
      notifyListeners();
      return null;
    } catch (e) { return _message(e); }
  }

  Future<String?> removeAddressRemote(int i) async {
    try {
      final address = addresses[i];
      if (address.id == null) return 'Alamat tidak memiliki ID server.';
      await ApiService.deleteAddress(address.id!);
      addresses.removeAt(i);
      notifyListeners();
      return null;
    } catch (e) { return _message(e); }
  }

  // --- Riwayat deteksi (FR13) ---
  void addDetection(DetectionRecord r) {
    history.insert(0, r);
    notifyListeners();
  }

  // --- Keranjang (FR16) ---
  String? addToCart(Product p, {int qty = 1}) {
    if (p.stock <= 0) return 'Stok habis';
    for (final CartItem c in cart) {
      if (c.product.id == p.id) {
        if (c.qty + qty > p.stock) return 'Stok hanya tersisa ${p.stock}';
        c.qty += qty;
        notifyListeners();
        return null;
      }
    }
    cart.add(CartItem(p, qty));
    notifyListeners();
    return null;
  }

  String? setQty(CartItem c, int q) {
    if (q < 1) return null;
    if (q > c.product.stock) return 'Stok hanya tersisa ${c.product.stock}';
    c.qty = q;
    notifyListeners();
    return null;
  }

  void removeFromCart(CartItem c) {
    cart.remove(c);
    notifyListeners();
  }

  // --- Pesanan (FR17, FR18, FR25) ---
  String? placeOrder({required String payment, required String address}) {
    if (cart.isEmpty) return 'Keranjang kosong';
    for (final CartItem c in cart) {
      if (c.qty > c.product.stock) {
        return 'Stok ${c.product.name} tidak cukup';
      }
    }
    for (final CartItem c in cart) {
      c.product.stock -= c.qty;
    }
    _orderSeq++;
    final String no = 'TS-${_orderSeq.toString().padLeft(4, '0')}';
    final List<OrderItem> items = cart
        .map(
          (CartItem c) => OrderItem(
            c.product.id,
            c.product.name,
            c.qty,
            c.product.effectivePrice,
          ),
        )
        .toList();
    final int total = cartTotal + kShippingCost;
    final String status = payment == 'COD' ? 'Diproses' : 'Menunggu Pembayaran';
    orders.insert(
      0,
      ShopOrder(
        no: no,
        time: DateTime.now(),
        status: status,
        items: items,
        total: total,
        payment: payment,
        address: address,
      ),
    );
    cart.clear();
    _notice('Pesanan $no dibuat. Status: $status');
    notifyListeners();
    return null;
  }

  void cancelOrder(ShopOrder o) {
    if (o.status != 'Menunggu Pembayaran') return;
    for (final OrderItem it in o.items) {
      final Product? p = productById(it.productId);
      if (p != null) p.stock += it.qty;
    }
    o.status = 'Dibatalkan';
    _notice('Pesanan ${o.no} dibatalkan');
    notifyListeners();
  }

  void uploadProof(ShopOrder o) {
    o.proofUploaded = true;
    _notice('Bukti pembayaran ${o.no} terunggah, menunggu konfirmasi admin');
    notifyListeners();
  }

  void _notice(String text) {
    notices.insert(0, AppNotice(text, DateTime.now()));
  }
}
