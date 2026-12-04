class Barang {
  final String id;
  final String kode;
  String nama;
  int harga;
  int stok;
  String? fotoUrl; // Tambahkan foto produk

  Barang({
    required this.id,
    required this.kode,
    required this.nama,
    required this.harga,
    required this.stok,
    this.fotoUrl,
  });

  Barang copyWith({
    String? id,
    String? kode,
    String? nama,
    int? harga,
    int? stok,
    String? fotoUrl,
  }) {
    return Barang(
      id: id ?? this.id,
      kode: kode ?? this.kode,
      nama: nama ?? this.nama,
      harga: harga ?? this.harga,
      stok: stok ?? this.stok,
      fotoUrl: fotoUrl ?? this.fotoUrl,
    );
  }
}