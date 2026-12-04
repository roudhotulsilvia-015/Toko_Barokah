import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/barang.dart';
import '../models/profil_toko.dart';
import '../models/transaksi.dart';
import 'supabase_store.dart';

class AppStore {
  AppStore._();

  static final ProfilToko profilToko = ProfilToko();

  static final List<Barang> daftarBarang = [
    Barang(
        id: '1',
        kode: 'BRG001',
        nama: 'Beras Pandan Wangi 5kg',
        harga: 75000,
        stok: 20),
    Barang(
        id: '2',
        kode: 'BRG002',
        nama: 'Minyak Goreng 2L',
        harga: 34000,
        stok: 15),
    Barang(
        id: '3',
        kode: 'BRG003',
        nama: 'Gula Pasir 1kg',
        harga: 16000,
        stok: 30),
    Barang(
        id: '4',
        kode: 'BRG004',
        nama: 'Telur Ayam 1kg',
        harga: 28000,
        stok: 10),
    Barang(
        id: '5',
        kode: 'BRG005',
        nama: 'Kecap Manis 520ml',
        harga: 21000,
        stok: 25),
  ];

  static final List<Transaksi> riwayatTransaksi = [];

  static final ValueNotifier<int> perubahanBarang = ValueNotifier<int>(0);
  static final ValueNotifier<int> perubahanTransaksi = ValueNotifier<int>(0);

  static void notifyBarangChanged() {
    perubahanBarang.value++;
  }

  static void notifyTransaksiChanged() {
    perubahanTransaksi.value++;
  }

  static Future<void> muatDataSupabase() async {
    try {
      await SupabaseStore.muatSemua();
    } catch (_) {
      return;
    }

    daftarBarang
      ..clear()
      ..addAll(AppStoreCache.barang);
    riwayatTransaksi
      ..clear()
      ..addAll(AppStoreCache.transaksi);

    profilToko.namaToko = AppStoreCache.profil.namaToko;
    profilToko.namaPemilik = AppStoreCache.profil.namaPemilik;
    profilToko.alamat = AppStoreCache.profil.alamat;
    profilToko.noTelp = AppStoreCache.profil.noTelp;

    notifyBarangChanged();
    notifyTransaksiChanged();
  }

  static Future<void> mulaiRealtime() async {
    await muatDataSupabase();

    SupabaseStore.client
        .channel('toko-barokah-realtime')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'barang',
          callback: (_) async => muatDataSupabase(),
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'transaksi',
          callback: (_) async => muatDataSupabase(),
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'item_transaksi',
          callback: (_) async => muatDataSupabase(),
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'profil_toko',
          callback: (_) async => muatDataSupabase(),
        )
        .subscribe();
  }
}
