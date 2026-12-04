class ItemTransaksi {
  final String kode;
  final String nama;
  final int harga;
  final int jumlah;

  const ItemTransaksi({
    required this.kode,
    required this.nama,
    required this.harga,
    required this.jumlah,
  });

  int get subtotal => harga * jumlah;
}

class Transaksi {
  final String id;
  final DateTime tanggal;
  final String metodeBayar;
  final int total;
  final int uangDiterima;
  final int kembalian;
  final String kasir;
  final String namaKasir;
  final List<ItemTransaksi> items;

  const Transaksi({
    required this.id,
    required this.tanggal,
    required this.metodeBayar,
    required this.total,
    this.uangDiterima = 0,
    this.kembalian = 0,
    this.kasir = 'Kasir',
    this.namaKasir = '',
    required this.items,
  });
}
