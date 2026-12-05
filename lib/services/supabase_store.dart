import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/barang.dart';
import '../models/profil_toko.dart';
import '../models/transaksi.dart';

class SupabaseStore {
  SupabaseStore._();

  static SupabaseClient get client => Supabase.instance.client;

  static Future<void> muatSemua() async {
    await muatBarang();
    await muatProfil();
    await muatTransaksi();
  }

  static Future<void> muatBarang() async {
    final rows = await client
        .from('barang')
        .select()
        .order('kode', ascending: true);

    AppStoreCache.barang.clear();
    for (final row in rows) {
      AppStoreCache.barang.add(Barang(
        id: row['id'].toString(),
        kode: row['kode'].toString(),
        nama: row['nama'].toString(),
        harga: (row['harga'] as num).toInt(),
        stok: (row['stok'] as num).toInt(),
        fotoUrl: row['foto_url']?.toString(),
      ));
    }
  }

  static Future<void> muatProfil() async {
    final rows = await client
        .from('profil_toko')
        .select()
        .eq('id', 'utama')
        .limit(1);

    if (rows.isEmpty) return;
    final row = rows.first;
    AppStoreCache.profil.namaToko = row['nama_toko']?.toString() ?? 'Toko Barokah';
    AppStoreCache.profil.namaPemilik = row['nama_pemilik']?.toString() ?? '';
    AppStoreCache.profil.alamat = row['alamat']?.toString() ?? '';
    AppStoreCache.profil.noTelp = row['no_telp']?.toString() ?? '';
  }

  static Future<void> muatTransaksi() async {
    final rows = await client
        .from('transaksi')
        .select()
        .order('tanggal', ascending: false);

    AppStoreCache.transaksi.clear();
    final seenIds = <String>{};
    for (final row in rows) {
      final id = row['id'].toString();
      if (!seenIds.add(id)) continue;

      final itemRows = await client
          .from('item_transaksi')
          .select()
          .eq('transaksi_id', id);

      AppStoreCache.transaksi.add(Transaksi(
        id: id,
        tanggal: DateTime.parse(row['tanggal'].toString()).toLocal(),
        metodeBayar: row['metode_bayar'].toString(),
        total: (row['total'] as num).toInt(),
        uangDiterima: (row['uang_diterima'] as num?)?.toInt() ?? 0,
        kembalian: (row['kembalian'] as num?)?.toInt() ?? 0,
        kasir: row['kasir']?.toString() ?? 'Kasir',
        items: itemRows.map<ItemTransaksi>((item) => ItemTransaksi(
          kode: item['kode']?.toString() ?? '',
          nama: item['nama'].toString(),
          harga: (item['harga'] as num).toInt(),
          jumlah: (item['jumlah'] as num).toInt(),
        )).toList(),
      ));
    }
  }

  static Future<void> tambahAtauEditBarang(Barang barang) async {
    await client.from('barang').upsert({
      'id': barang.id,
      'kode': barang.kode,
      'nama': barang.nama,
      'harga': barang.harga,
      'stok': barang.stok,
      'foto_url': barang.fotoUrl,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    });
  }

  static Future<void> hapusBarang(String id) async {
    await client.from('barang').delete().eq('id', id);
  }

  static Future<void> simpanProfil(ProfilToko profil) async {
    await client.from('profil_toko').upsert({
      'id': 'utama',
      'nama_toko': profil.namaToko,
      'nama_pemilik': profil.namaPemilik,
      'alamat': profil.alamat,
      'no_telp': profil.noTelp,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    });
  }

  static Future<void> simpanTransaksi(Transaksi transaksi) async {
    await client.from('transaksi').upsert({
      'id': transaksi.id,
      'tanggal': transaksi.tanggal.toUtc().toIso8601String(),
      'metode_bayar': transaksi.metodeBayar,
      'total': transaksi.total,
      'uang_diterima': transaksi.uangDiterima,
      'kembalian': transaksi.kembalian,
      'kasir': transaksi.kasir,
    });

    await client
        .from('item_transaksi')
        .delete()
        .eq('transaksi_id', transaksi.id);

    await client.from('item_transaksi').insert(
      transaksi.items.map((item) => {
        'transaksi_id': transaksi.id,
        'kode': item.kode,
        'nama': item.nama,
        'harga': item.harga,
        'jumlah': item.jumlah,
      }).toList(),
    );
  }
}

class AppStoreCache {
  static final List<Barang> barang = [];
  static final List<Transaksi> transaksi = [];
  static final ProfilToko profil = ProfilToko();
}
