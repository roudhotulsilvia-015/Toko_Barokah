import '../models/barang.dart';

/// Sequential / Filter Search untuk pencarian barang cepat di POS Kasir
List<Barang> cariBarangByKeyword(List<Barang> daftarBarang, String keyword) {
  final query = keyword.trim().toLowerCase();
  if (query.isEmpty) return List<Barang>.from(daftarBarang);

  return daftarBarang
      .where(
        (item) =>
            item.nama.toLowerCase().contains(query) ||
            item.kode.toLowerCase().contains(query),
      )
      .toList();
}

/// Binary Search berdasarkan kode barang (daftarBarang harus terurut ascending by kode)
int? binarySearchByKode(List<Barang> sortedByKode, String targetKode) {
  int kiri = 0;
  int kanan = sortedByKode.length - 1;
  final key = targetKode.trim().toLowerCase();

  while (kiri <= kanan) {
    final tengah = kiri + ((kanan - kiri) ~/ 2);
    final kodeTengah = sortedByKode[tengah].kode.trim().toLowerCase();

    if (kodeTengah == key) {
      return tengah;
    } else if (kodeTengah.compareTo(key) < 0) {
      kiri = tengah + 1;
    } else {
      kanan = tengah - 1;
    }
  }
  return null;
}