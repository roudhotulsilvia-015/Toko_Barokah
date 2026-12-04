/// Greedy Algorithm: menghitung pecahan kembalian tunai dengan lembar/koin terkecil
Map<int, int> hitungKembalianGreedy(int kembalian) {
  const daftarPecahan = [100000, 50000, 20000, 10000, 5000, 2000, 1000];
  final rincianPecahan = <int, int>{};
  int sisaKembalian = kembalian;

  if (sisaKembalian <= 0) return rincianPecahan;

  for (final pecahan in daftarPecahan) {
    if (sisaKembalian >= pecahan) {
      rincianPecahan[pecahan] = sisaKembalian ~/ pecahan;
      sisaKembalian = sisaKembalian % pecahan;
    }
  }

  return rincianPecahan;
}