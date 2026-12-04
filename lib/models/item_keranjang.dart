import 'barang.dart';

class ItemKeranjang {
  final Barang barang;
  int jumlah;

  ItemKeranjang({
    required this.barang,
    this.jumlah = 1,
  });

  int get subtotal => barang.harga * jumlah;
}