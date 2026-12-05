import 'package:flutter/material.dart';
import 'dart:convert';
import '../../algorithms/greedy_algorithm.dart';
import '../../algorithms/searching_algorithm.dart';
import '../../models/barang.dart';
import '../../models/item_keranjang.dart';
import '../../models/transaksi.dart';
import '../../services/app_store.dart';
import '../../services/auth_service.dart';
import '../../services/supabase_store.dart';
import '../../theme/app_theme.dart';
import 'struk_screen.dart';
import '../login_screen.dart';

class KasirPosScreen extends StatefulWidget {
  final bool ownerMode;
  final VoidCallback? onOwnerExit;

  const KasirPosScreen({super.key, this.ownerMode = false, this.onOwnerExit});

  @override
  State<KasirPosScreen> createState() => _KasirPosScreenState();
}

class _KasirPosScreenState extends State<KasirPosScreen> {
  final List<Barang> _masterBarang = AppStore.daftarBarang;

  List<Barang> _filteredBarang = [];
  final List<ItemKeranjang> _keranjang = [];
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _filteredBarang = List.from(_masterBarang);
    AppStore.perubahanBarang.addListener(_syncBarang);
    AppStore.perubahanTransaksi.addListener(_syncTransaksi);
  }

  void _syncBarang() {
    if (!mounted) return;
    setState(() {
      _filteredBarang = cariBarangByKeyword(
        _masterBarang,
        _searchController.text,
      );
    });
  }

  void _syncTransaksi() {
    if (!mounted) return;
    setState(() {});
  }

  @override
  void dispose() {
    AppStore.perubahanBarang.removeListener(_syncBarang);
    AppStore.perubahanTransaksi.removeListener(_syncTransaksi);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    setState(() {
      _filteredBarang = cariBarangByKeyword(_masterBarang, query);
    });
  }

  void _tambahKeKeranjang(Barang barang) {
    final index = _keranjang.indexWhere((item) => item.barang.id == barang.id);
    setState(() {
      if (index >= 0) {
        if (_keranjang[index].jumlah < barang.stok) {
          _keranjang[index].jumlah++;
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Stok ${barang.nama} tidak mencukupi')),
          );
        }
      } else if (barang.stok > 0) {
        _keranjang.add(ItemKeranjang(barang: barang));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${barang.nama} sedang habis')),
        );
      }
    });
  }

  void _kurangiJumlah(ItemKeranjang item) {
    if (item.jumlah > 1) {
      item.jumlah -= 1;
    } else {
      _keranjang.remove(item);
    }
  }

  int get _jumlahItem => _keranjang.fold(0, (sum, item) => sum + item.jumlah);

  String _formatRupiah(int value) {
    final digits = value.toString().replaceAllMapped(
          RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
          (match) => '${match[1]}.',
        );
    return 'Rp $digits';
  }

  Widget _buildFotoProduk(Barang item) {
    if (item.fotoUrl == null || item.fotoUrl!.isEmpty) {
      return Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: const Color(0xFFE8F5E9),
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Icon(
          Icons.inventory_2_outlined,
          size: 38,
          color: AppTheme.primaryGreen,
        ),
      );
    }

    if (item.fotoUrl!.startsWith('data:image')) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Container(
          color: Colors.white,
          width: double.infinity,
          height: double.infinity,
          padding: const EdgeInsets.all(4),
          child: Image.memory(
            base64Decode(item.fotoUrl!.split(',').last),
            width: double.infinity,
            height: double.infinity,
            fit: BoxFit.contain,
            alignment: Alignment.center,
            errorBuilder: (_, __, ___) => const Icon(
              Icons.broken_image_outlined,
              size: 38,
              color: AppTheme.textMuted,
            ),
          ),
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Container(
        color: Colors.white,
        width: double.infinity,
        height: double.infinity,
        padding: const EdgeInsets.all(4),
        child: Image.asset(
          item.fotoUrl!,
          width: double.infinity,
          height: double.infinity,
          fit: BoxFit.contain,
          alignment: Alignment.center,
          errorBuilder: (_, __, ___) => const Icon(
            Icons.broken_image_outlined,
            size: 38,
            color: AppTheme.textMuted,
          ),
        ),
      )
    );
  }

  int get _totalBelanja =>
      _keranjang.fold(0, (sum, item) => sum + item.subtotal);

  void _tampilkanKeranjang() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (sheetContext, setSheetState) {
          void refreshCart(VoidCallback action) {
            setSheetState(action);
            setState(() {});
          }

          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 42,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Keranjang Belanja',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (_keranjang.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 30),
                      child: Center(child: Text('Keranjang masih kosong')),
                    )
                  else
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 360),
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: _keranjang.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (_, index) {
                          final item = _keranjang[index];
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(item.barang.nama,
                                maxLines: 1, overflow: TextOverflow.ellipsis),
                            subtitle: Text(_formatRupiah(item.subtotal)),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  tooltip: 'Kurangi',
                                  onPressed: () =>
                                      refreshCart(() => _kurangiJumlah(item)),
                                  icon: const Icon(Icons.remove_circle_outline),
                                ),
                                Text('${item.jumlah}',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold)),
                                IconButton(
                                  tooltip: 'Tambah',
                                  onPressed: () {
                                    if (item.jumlah < item.barang.stok) {
                                      refreshCart(() => item.jumlah = item.jumlah + 1);
                                    } else {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(content: Text('Stok ${item.barang.nama} hanya tersisa ${item.barang.stok}')),
                                      );
                                    }
                                  },
                                  icon: const Icon(Icons.add_circle_outline),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _bukaModalBayar() {
    if (_keranjang.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Tambahkan produk ke keranjang terlebih dahulu')),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => _DialogPembayaran(
        totalBelanja: _totalBelanja,
        formatRupiah: _formatRupiah,
        onSelesaiTransaksi: (metode, diterima, kembalian) {
          final items = _keranjang
              .map((item) => ItemTransaksi(
                    kode: item.barang.kode,
                    nama: item.barang.nama,
                    harga: item.barang.harga,
                    jumlah: item.jumlah,
                  ))
              .toList(growable: false);
          final transaksi = Transaksi(
            id: 'TRX-${DateTime.now().millisecondsSinceEpoch}',
            tanggal: DateTime.now(),
            metodeBayar: metode,
            total: _totalBelanja,
            uangDiterima: diterima,
            kembalian: kembalian,
            kasir: widget.ownerMode
                ? 'Owner'
                : (AuthService.namaKasir.isNotEmpty
                    ? AuthService.namaKasir
                    : (AuthService.currentUsername.isNotEmpty
                        ? AuthService.currentUsername
                        : 'Kasir')),
            items: items,
          );

          Navigator.pop(ctx);
          setState(() {
            for (final item in _keranjang) {
              item.barang.stok -= item.jumlah;
              SupabaseStore.tambahAtauEditBarang(item.barang);
            }
            _keranjang.clear();
          });
          AppStore.notifyBarangChanged();
          final indexLama = AppStore.riwayatTransaksi
              .indexWhere((trx) => trx.id == transaksi.id);
          if (indexLama == -1) {
            AppStore.riwayatTransaksi.insert(0, transaksi);
          }
          SupabaseStore.simpanTransaksi(transaksi);
          AppStore.notifyTransaksiChanged();
          Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => StrukScreen(transaksi: transaksi)),
          );
        },
      ),
    );
  }

  void _logout() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar dari aplikasi?'),
        content: const Text('Transaksi yang belum diproses akan dibatalkan.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            onPressed: () {
              Navigator.pop(ctx);
              AuthService.logout();
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              );
            },
            child: const Text('KELUAR'),
          ),
        ],
      ),
    );
  }

  void _tampilkanRiwayat() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (sheetContext, setSheetState) {
          final transaksi = AppStore.riwayatTransaksi;

          return SafeArea(
            child: SizedBox(
              height: MediaQuery.of(ctx).size.height * 0.75,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 42,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text('Riwayat Transaksi',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    Expanded(
                      child: transaksi.isEmpty
                          ? const Center(child: Text('Belum ada transaksi'))
                          : ListView.separated(
                              itemCount: transaksi.length,
                              separatorBuilder: (_, __) => const SizedBox(height: 8),
                              itemBuilder: (_, index) {
                                final trx = transaksi[index];
                                final jumlahItem = trx.items.fold<int>(
                                    0, (sum, item) => sum + item.jumlah);
                                return Card(
                                  margin: EdgeInsets.zero,
                                  child: ListTile(
                                    onTap: () {
                                      Navigator.pop(ctx);
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => StrukScreen(transaksi: trx),
                                        ),
                                      );
                                    },
                                    leading: const CircleAvatar(
                                      backgroundColor: AppTheme.lightBgGreen,
                                      child: Icon(Icons.receipt_long_outlined,
                                          color: AppTheme.primaryGreen),
                                    ),
                                    title: Text(trx.id,
                                        style: const TextStyle(fontWeight: FontWeight.bold)),
                                    subtitle: Text(
                                      '${trx.metodeBayar} • $jumlahItem item • Kasir: ${trx.kasir}\n${trx.tanggal.day.toString().padLeft(2, '0')}/${trx.tanggal.month.toString().padLeft(2, '0')}/${trx.tanggal.year} ${trx.tanggal.hour.toString().padLeft(2, '0')}:${trx.tanggal.minute.toString().padLeft(2, '0')}',
                                    ),
                                    isThreeLine: true,
                                    trailing: Text(
                                      _formatRupiah(trx.total),
                                      style: const TextStyle(
                                        color: AppTheme.primaryGreen,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _tampilkanProfilKasir() {
    final nama = TextEditingController(
      text: AuthService.namaKasir.isNotEmpty
          ? AuthService.namaKasir
          : AuthService.currentUsername,
    );
    final telepon = TextEditingController(text: AuthService.noTeleponKasir);
    final alamat = TextEditingController(text: AuthService.alamatKasir);

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Profil Pengguna'),
        content: SizedBox(
          width: 420,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircleAvatar(
                  radius: 34,
                  backgroundColor: AppTheme.lightBgGreen,
                  child: Icon(Icons.person_outline_rounded,
                      size: 38, color: AppTheme.primaryGreen),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: nama,
                  decoration: const InputDecoration(
                    labelText: 'Nama',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: telepon,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Nomor Telepon',
                    prefixIcon: Icon(Icons.phone_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: alamat,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Alamat',
                    prefixIcon: Icon(Icons.location_on_outlined),
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                AuthService.namaKasir = nama.text.trim();
                AuthService.noTeleponKasir = telepon.text.trim();
                AuthService.alamatKasir = alamat.text.trim();
              });
              Navigator.pop(dialogContext);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Profil pengguna berhasil disimpan')),
              );
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final crossAxisCount = width > 900 ? 4 : (width > 600 ? 3 : 2);

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F5),
      appBar: AppBar(
        toolbarHeight: 68,
        elevation: 0,
        titleSpacing: 16,
        backgroundColor: AppTheme.primaryGreen,
        title: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              padding: const EdgeInsets.all(6),
              decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
              child: Image.asset(
                'assets/images/logo.png',
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) =>
                    const Icon(Icons.storefront, color: AppTheme.primaryGreen),
              ),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Toko Barokah', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                  Text('Kasir POS', style: TextStyle(fontSize: 11, color: Colors.white70)),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: _tampilkanProfilKasir,
            style: TextButton.styleFrom(foregroundColor: Colors.white),
            icon: const CircleAvatar(
              radius: 15,
              backgroundColor: AppTheme.lightBgGreen,
              child: Icon(Icons.person_outline_rounded,
                  size: 18, color: AppTheme.primaryGreen),
            ),
            label: Text(
              widget.ownerMode
                  ? 'Owner'
                  : (AuthService.namaKasir.isNotEmpty
                      ? AuthService.namaKasir
                      : (AuthService.currentUsername.isNotEmpty
                          ? AuthService.currentUsername
                          : 'Kasir')),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          IconButton(
            tooltip: 'Riwayat Transaksi',
            icon: const Icon(Icons.receipt_long_rounded),
            onPressed: _tampilkanRiwayat,
          ),
          if (!widget.ownerMode)
            IconButton(
              tooltip: 'Keluar',
              icon: const Icon(Icons.logout),
              onPressed: _logout,
            ),
        ],
      ),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.fromLTRB(12, 12, 12, 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              decoration: const InputDecoration(
                hintText: 'Cari nama barang',
                prefixIcon: Icon(Icons.search_rounded),
                filled: true,
                fillColor: Colors.white,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 17),
              ),
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                childAspectRatio: width > 900 ? 0.82 : 0.78,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemCount: _filteredBarang.length,
              itemBuilder: (context, i) {
                final item = _filteredBarang[i];
                return Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFE5ECE7)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.055),
                        blurRadius: 14,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: InkWell(
                    onTap: () => _tambahKeKeranjang(item),
                    borderRadius: BorderRadius.circular(18),
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Stack(
                            children: [
                              SizedBox(
                                height: 112,
                                width: double.infinity,
                                child: _buildFotoProduk(item),
                              ),
                              Positioned(
                                top: 6,
                                right: 6,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: item.stok <= 10
                                        ? const Color(0xFFFFECEC)
                                        : const Color(0xFFF1F8E9),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    '${item.stok} pcs',
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: item.stok <= 10
                                          ? const Color(0xFFC62828)
                                          : AppTheme.primaryGreen,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            item.kode,
                            style: const TextStyle(fontSize: 10, color: AppTheme.textMuted),
                          ),
                          const SizedBox(height: 3),
                          Expanded(
                            child: Text(
                              item.nama,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                            ),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _formatRupiah(item.harga),
                                style: const TextStyle(
                                  color: AppTheme.primaryGreen,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15,
                                ),
                              ),
                              Container(
                                width: 34,
                                height: 34,
                                decoration: const BoxDecoration(
                                  color: AppTheme.primaryGreen,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.add_rounded,
                                  color: Colors.white,
                                  size: 21,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
                },
              ),
            ),
           
          Container(
            margin: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFE4EAE6)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.10),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: _tampilkanKeranjang,
                    borderRadius: BorderRadius.circular(10),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '$_jumlahItem item • ${_keranjang.length} jenis',
                            style: const TextStyle(
                                color: AppTheme.textMuted, fontSize: 12),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _formatRupiah(_totalBelanja),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primaryGreen,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton.icon(
                  onPressed: _bukaModalBayar,
                  icon: const Icon(Icons.payment_rounded),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(130, 50),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  label: const Text('BAYAR'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DialogPembayaran extends StatefulWidget {
  final int totalBelanja;
  final String Function(int) formatRupiah;
  final void Function(String, int, int) onSelesaiTransaksi;

  const _DialogPembayaran({
    required this.totalBelanja,
    required this.formatRupiah,
    required this.onSelesaiTransaksi,
  });

  @override
  State<_DialogPembayaran> createState() => _DialogPembayaranState();
}

class _DialogPembayaranState extends State<_DialogPembayaran> {
  String _metodeBayar = 'Tunai';
  String _jenisNonTunai = 'QRIS';
  bool _pembayaranDiverifikasi = false;
  final _bayarController = TextEditingController();
  Map<int, int> _pecahanKembalian = {};
  int _kembalianTotal = 0;
  bool _sedangMemproses = false;

  @override
  void dispose() {
    _bayarController.dispose();
    super.dispose();
  }

  void _hitungPecahan() {
    final bayar =
        int.tryParse(_bayarController.text.replaceAll(RegExp(r'[^0-9]'), '')) ??
            0;
    final kembalian = bayar - widget.totalBelanja;
    setState(() {
      _kembalianTotal = kembalian;
      _pecahanKembalian = kembalian > 0 ? hitungKembalianGreedy(kembalian) : {};
    });
  }

  void _prosesPembayaran() {
    if (_sedangMemproses) return;

    if (_metodeBayar == 'Tunai') {
      final bayar = int.tryParse(
              _bayarController.text.replaceAll(RegExp(r'[^0-9]'), '')) ??
          0;
      if (bayar < widget.totalBelanja) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Uang diterima belum mencukupi')),
        );
        return;
      }
    } else if (!_pembayaranDiverifikasi) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Centang setelah pembayaran dipastikan diterima')),
      );
      return;
    }

    setState(() => _sedangMemproses = true);
    widget.onSelesaiTransaksi(
      _metodeBayar == 'Tunai' ? 'Tunai' : 'Non-Tunai ($_jenisNonTunai)',
      int.tryParse(_bayarController.text.replaceAll(RegExp(r'[^0-9]'), '')) ??
          0,
      _kembalianTotal,
    );
  }

  @override
  Widget build(BuildContext context) {
    final canFinish =
        (_metodeBayar == 'Non-Tunai' && _pembayaranDiverifikasi) ||
            (_metodeBayar == 'Tunai' &&
                (int.tryParse(_bayarController.text
                            .replaceAll(RegExp(r'[^0-9]'), '')) ??
                        0) >=
                    widget.totalBelanja);

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 12,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(99)),
              ),
            ),
            const SizedBox(height: 12),
            const Text('Metode Pembayaran',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('Tunai (Cash)'),
                  selected: _metodeBayar == 'Tunai',
                  onSelected: (_) => setState(() => _metodeBayar = 'Tunai'),
                ),
                ChoiceChip(
                  label: const Text('Non-Tunai'),
                  selected: _metodeBayar == 'Non-Tunai',
                  onSelected: (_) => setState(() {
                    _metodeBayar = 'Non-Tunai';
                    _pembayaranDiverifikasi = false;
                  }),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                  color: AppTheme.lightBgGreen,
                  borderRadius: BorderRadius.circular(12)),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Total Tagihan',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  Text(widget.formatRupiah(widget.totalBelanja),
                      style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryGreen)),
                ],
              ),
            ),
            const SizedBox(height: 12),
            if (_metodeBayar == 'Tunai') ...[
              TextField(
                controller: _bayarController,
                keyboardType: TextInputType.number,
                onChanged: (_) => _hitungPecahan(),
                decoration: const InputDecoration(
                    labelText: 'Uang Diterima (Rp)', prefixText: 'Rp '),
              ),
              const SizedBox(height: 12),
              if (_kembalianTotal >= 0 && _bayarController.text.isNotEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      borderRadius: BorderRadius.circular(12)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Kembalian: ${widget.formatRupiah(_kembalianTotal)}',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primaryGreen)),
                      if (_pecahanKembalian.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        const Text('Rincian pecahan:',
                            style: TextStyle(
                                fontSize: 12, fontWeight: FontWeight.bold)),
                        ..._pecahanKembalian.entries.map((e) => Text(
                            '• ${widget.formatRupiah(e.key)} : ${e.value} lembar/koin',
                            style: const TextStyle(fontSize: 12))),
                      ],
                    ],
                  ),
                ),
            ] else ...[
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ChoiceChip(
                    avatar: const Icon(Icons.qr_code_2, size: 18),
                    label: const Text('QRIS'),
                    selected: _jenisNonTunai == 'QRIS',
                    onSelected: (_) => setState(() {
                      _jenisNonTunai = 'QRIS';
                      _pembayaranDiverifikasi = false;
                    }),
                  ),
                  ChoiceChip(
                    avatar: const Icon(Icons.account_balance, size: 18),
                    label: const Text('Transfer Bank'),
                    selected: _jenisNonTunai == 'Transfer Bank',
                    onSelected: (_) => setState(() {
                      _jenisNonTunai = 'Transfer Bank';
                      _pembayaranDiverifikasi = false;
                    }),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      _jenisNonTunai == 'QRIS'
                          ? Icons.qr_code_2
                          : Icons.account_balance,
                      size: 48,
                      color: AppTheme.primaryGreen,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _jenisNonTunai == 'QRIS'
                            ? 'Tunjukkan QRIS Toko Barokah kepada pembeli, lalu cek pembayaran masuk secara mandiri.'
                            : 'Berikan rekening Toko Barokah kepada pembeli, lalu cek mutasi atau bukti transfer secara mandiri.',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                activeColor: AppTheme.primaryGreen,
                title: Text(
                  _jenisNonTunai == 'QRIS'
                      ? 'Pembayaran QRIS sudah diterima'
                      : 'Transfer bank sudah diterima',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: const Text(
                    'Centang setelah kasir memastikan pembayaran masuk'),
                value: _pembayaranDiverifikasi,
                onChanged: (value) => setState(() {
                  _pembayaranDiverifikasi = value ?? false;
                }),
              ),
            ],
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back_rounded),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 50),
                      foregroundColor: AppTheme.primaryGreen,
                      side: const BorderSide(color: AppTheme.primaryGreen),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    label: const Text('KEMBALI'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: canFinish && !_sedangMemproses
                        ? _prosesPembayaran
                        : null,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(0, 50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('PROSES TRANSAKSI'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
