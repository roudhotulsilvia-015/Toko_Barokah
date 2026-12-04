import 'package:flutter/material.dart';
import '../../models/transaksi.dart';
import '../../theme/app_theme.dart';

class StrukScreen extends StatelessWidget {
  final Transaksi transaksi;

  const StrukScreen({super.key, required this.transaksi});

  String _formatRupiah(int value) {
    final digits = value.toString().replaceAllMapped(
          RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
          (match) => '${match[1]}.',
        );
    return 'Rp $digits';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Struk Transaksi'), actions: [
        IconButton(
          tooltip: 'Cetak',
          icon: const Icon(Icons.print),
          onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Struk siap dicetak')),
          ),
        ),
      ]),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('TOKO BAROKAH',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold)),
                    const Text('Malang, Jawa Timur',
                        textAlign: TextAlign.center),
                    const Divider(height: 24),
                    Text('No. ${transaksi.id}'),
                    Text(
                        '${transaksi.tanggal.day.toString().padLeft(2, '0')}/${transaksi.tanggal.month.toString().padLeft(2, '0')}/${transaksi.tanggal.year}  ${transaksi.tanggal.hour.toString().padLeft(2, '0')}:${transaksi.tanggal.minute.toString().padLeft(2, '0')}'),
                    const Divider(height: 24),
                    ...transaksi.items.map((item) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                  child: Text(
                                      '${item.nama}\n${item.jumlah} x ${_formatRupiah(item.harga)}')),
                              Text(_formatRupiah(item.subtotal)),
                            ],
                          ),
                        )),
                    const Divider(height: 24),
                    Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('TOTAL',
                              style: TextStyle(fontWeight: FontWeight.bold)),
                          Text(_formatRupiah(transaksi.total),
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.primaryGreen)),
                        ]),
                    const SizedBox(height: 6),
                    Text('Metode: ${transaksi.metodeBayar}'),
                    Text('Kasir: ${transaksi.kasir.isNotEmpty ? transaksi.kasir : 'Kasir'}'),
                    if (transaksi.metodeBayar == 'Tunai') ...[
                      Text(
                          'Diterima: ${_formatRupiah(transaksi.uangDiterima)}'),
                      Text('Kembalian: ${_formatRupiah(transaksi.kembalian)}'),
                    ],
                    const SizedBox(height: 20),
                    const Text('Terima kasih sudah berbelanja',
                        textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('SELESAI')),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
