import 'dart:typed_data';

import 'package:csv/csv.dart';
import 'package:excel/excel.dart' as excel_pkg;
import 'package:file_saver/file_saver.dart';
import 'package:flutter/material.dart';

import '../../models/transaksi.dart';
import '../../services/app_store.dart';
import '../../theme/app_theme.dart';

class LaporanScreen extends StatefulWidget {
  const LaporanScreen({super.key});

  @override
  State<LaporanScreen> createState() => _LaporanScreenState();
}

class _LaporanScreenState extends State<LaporanScreen> {
  String _filter = 'Semua';
  bool _isExporting = false;

  String _rupiah(int value) {
    final text = value.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.');
    return 'Rp $text';
  }

  String _tanggal(DateTime date) => '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}  ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';

  String _tanggalSingkat(DateTime date) => '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  List<List<dynamic>> _rows(List<Transaksi> transaksi) {
    return [
      ['ID Transaksi', 'Tanggal', 'Metode Pembayaran', 'Kasir', 'Jumlah Item', 'Total'],
      ...transaksi.map((trx) => [
        trx.id,
        trx.tanggal.toIso8601String(),
        trx.metodeBayar,
        trx.kasir,
        trx.items.fold<int>(0, (sum, item) => sum + item.jumlah),
        trx.total,
      ]),
    ];
  }

  Future<void> _exportCsv(List<Transaksi> transaksi) async {
    if (_isExporting) return;
    _isExporting = true;
    try {
      if (transaksi.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Belum ada data laporan untuk diekspor')));
        return;
      }

      final csv = const ListToCsvConverter().convert(_rows(transaksi));
      await FileSaver.instance.saveFile(
        name: 'laporan_penjualan_${_tanggalSingkat(DateTime.now())}',
        bytes: Uint8List.fromList(csv.codeUnits),
        fileExtension: 'csv',
        mimeType: MimeType.csv,
      );
    } finally {
      _isExporting = false;
    }
  }

  Future<void> _exportExcel(List<Transaksi> transaksi) async {
    if (_isExporting) return;
    if (transaksi.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Belum ada data laporan untuk diekspor')));
      return;
    }

    setState(() => _isExporting = true);
    try {
      final workbook = excel_pkg.Excel.createExcel();
      workbook.rename('Sheet1', 'Laporan Penjualan');
      final sheet = workbook['Laporan Penjualan'];
      for (var rowIndex = 0; rowIndex < _rows(transaksi).length; rowIndex++) {
        final row = _rows(transaksi)[rowIndex];
        for (var columnIndex = 0; columnIndex < row.length; columnIndex++) {
          sheet.cell(excel_pkg.CellIndex.indexByColumnRow(columnIndex: columnIndex, rowIndex: rowIndex)).value =
              excel_pkg.TextCellValue(row[columnIndex].toString());
        }
      }
      final bytes = workbook.encode();
      if (bytes == null) return;

      await FileSaver.instance.saveFile(
        name: 'laporan_penjualan_${_tanggalSingkat(DateTime.now())}',
        bytes: Uint8List.fromList(bytes),
        fileExtension: 'xlsx',
        mimeType: MimeType.microsoftExcel,
      );
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  Map<DateTime, int> _omsetHarian(List<Transaksi> transaksi) {
    final today = DateTime.now();
    final result = <DateTime, int>{};
    for (var i = 6; i >= 0; i--) {
      final date = DateTime(today.year, today.month, today.day).subtract(Duration(days: i));
      result[date] = transaksi
          .where((trx) => trx.tanggal.year == date.year && trx.tanggal.month == date.month && trx.tanggal.day == date.day)
          .fold<int>(0, (sum, trx) => sum + trx.total);
    }
    return result;
  }

  Map<int, int> _omsetBulanan(List<Transaksi> transaksi) {
    final now = DateTime.now();
    final result = <int, int>{};
    for (var month = 1; month <= 12; month++) {
      result[month] = transaksi
          .where((trx) => trx.tanggal.year == now.year && trx.tanggal.month == month)
          .fold<int>(0, (sum, trx) => sum + trx.total);
    }
    return result;
  }

  @override
  void initState() {
    super.initState();
    AppStore.perubahanTransaksi.addListener(_syncTransaksi);
  }

  void _syncTransaksi() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    AppStore.perubahanTransaksi.removeListener(_syncTransaksi);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final transactions = AppStore.riwayatTransaksi;
    final total = transactions.fold<int>(0, (sum, trx) => sum + trx.total);
    final tunai = transactions.where((trx) => trx.metodeBayar == 'Tunai').fold<int>(0, (sum, trx) => sum + trx.total);
    final filtered = _filter == 'Semua'
        ? transactions
        : _filter == 'Tunai'
            ? transactions.where((trx) => trx.metodeBayar == 'Tunai').toList()
            : _filter == 'QRIS'
                ? transactions.where((trx) => trx.metodeBayar.contains('QRIS')).toList()
                : _filter == 'Transfer Bank'
                    ? transactions.where((trx) => trx.metodeBayar.contains('Transfer Bank')).toList()
                    : transactions;

    final now = DateTime.now();
    final daily = transactions.where((trx) => trx.tanggal.year == now.year && trx.tanggal.month == now.month && trx.tanggal.day == now.day).toList();
    final monthly = transactions.where((trx) => trx.tanggal.year == now.year && trx.tanggal.month == now.month).toList();
    final dailyTotal = daily.fold<int>(0, (sum, trx) => sum + trx.total);
    final monthlyTotal = monthly.fold<int>(0, (sum, trx) => sum + trx.total);

    final salesByProduct = <String, int>{};
    for (final trx in transactions) {
      for (final item in trx.items) {
        salesByProduct[item.nama] = (salesByProduct[item.nama] ?? 0) + item.jumlah;
      }
    }
    final topProducts = salesByProduct.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final omsetHarian = _omsetHarian(transactions);
    final omsetBulanan = _omsetBulanan(transactions);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Laporan Penjualan'),
        actions: [
          PopupMenuButton<String>(
            tooltip: 'Ekspor laporan',
            icon: const Icon(Icons.download_rounded),
            onSelected: (value) => value == 'csv' ? _exportCsv(filtered) : _exportExcel(filtered),
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'csv', child: ListTile(leading: Icon(Icons.table_rows_rounded), title: Text('Ekspor CSV'))),
              PopupMenuItem(value: 'excel', child: ListTile(leading: Icon(Icons.grid_on_rounded), title: Text('Ekspor Excel'))),
            ],
          ),
        ],
      ),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        LayoutBuilder(builder: (context, constraints) {
          final count = constraints.maxWidth > 700 ? 3 : 1;
          return GridView.count(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), crossAxisCount: count,
            crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: count == 1 ? 3.2 : 1.7,
            children: [
              _SummaryCard(title: 'Total Penjualan', value: _rupiah(total), icon: Icons.payments_outlined, color: AppTheme.primaryGreen),
              _SummaryCard(title: 'Transaksi Tunai', value: _rupiah(tunai), icon: Icons.money, color: const Color(0xFF1565C0)),
              _SummaryCard(title: 'Jumlah Transaksi', value: '${transactions.length}', icon: Icons.receipt_long_outlined, color: const Color(0xFFEF6C00)),
            ]);
        }),
        const SizedBox(height: 18),
        Wrap(spacing: 8, children: ['Semua', 'Tunai', 'QRIS', 'Transfer Bank'].map((filter) => ChoiceChip(
          label: Text(filter), selected: _filter == filter, onSelected: (_) => setState(() => _filter = filter),
        )).toList()),
        const SizedBox(height: 12),
        if (filtered.isEmpty)
          Container(padding: const EdgeInsets.all(32), alignment: Alignment.center, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
            child: const Column(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.receipt_long_outlined, size: 48, color: AppTheme.textMuted), SizedBox(height: 8), Text('Belum ada transaksi')]))
        else ...filtered.map((trx) => _TransactionCard(trx: trx, rupiah: _rupiah, tanggal: _tanggal)),
        const SizedBox(height: 18),
        LayoutBuilder(builder: (context, constraints) {
          final count = constraints.maxWidth > 700 ? 2 : 1;
          return GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: count,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: count == 1 ? 3.2 : 2.2,
            children: [
              _SummaryCard(title: 'Penjualan Harian', value: _rupiah(dailyTotal), icon: Icons.today_rounded, color: AppTheme.primaryGreen),
              _SummaryCard(title: 'Penjualan Bulanan', value: _rupiah(monthlyTotal), icon: Icons.calendar_month_rounded, color: const Color(0xFF6A1B9A)),
            ],
          );
        }),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade200)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Rekap Penjualan Bulanan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 12),
            Wrap(spacing: 8, runSpacing: 8, children: omsetBulanan.entries.map((entry) {
              final names = ['', 'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
              return Container(
                width: 150,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: const Color(0xFFF7F9F8), borderRadius: BorderRadius.circular(10)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(names[entry.key], style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
                  const SizedBox(height: 4),
                  Text(_rupiah(entry.value), style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryGreen)),
                ]),
              );
            }).toList()),
          ]),
        ),
        const SizedBox(height: 18),
        Container(
          height: 230,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade200)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Grafik Omset 7 Hari Terakhir', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 14),
            Expanded(child: LayoutBuilder(builder: (context, constraints) {
              final entries = omsetHarian.entries.toList();
              final maxValue = entries.fold<int>(0, (max, entry) => entry.value > max ? entry.value : max);
              if (maxValue == 0) {
                return const Center(child: Text('Belum ada omset pada 7 hari terakhir', style: TextStyle(color: AppTheme.textMuted)));
              }
              return Row(crossAxisAlignment: CrossAxisAlignment.end, children: entries.map((entry) {
                final height = (entry.value / maxValue) * 120;
                return Expanded(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                  Text(entry.value >= 1000 ? '${(entry.value / 1000).toStringAsFixed(entry.value >= 1000000 ? 1 : 0)}k' : '${entry.value}', style: const TextStyle(fontSize: 9, color: AppTheme.textMuted), overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 4),
                  Container(height: height.clamp(8, 120), decoration: BoxDecoration(color: AppTheme.primaryGreen, borderRadius: BorderRadius.circular(6))),
                  const SizedBox(height: 6),
                  Text('${entry.key.day}/${entry.key.month}', style: const TextStyle(fontSize: 10, color: AppTheme.textMuted)),
                ])));
              }).toList());
            })),
          ]),
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade200)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Produk Terlaris', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 12),
            if (topProducts.isEmpty)
              const Text('Belum ada produk terjual', style: TextStyle(color: AppTheme.textMuted))
            else
              ...topProducts.take(5).map((product) {
                final rank = topProducts.indexOf(product) + 1;
                return Padding(padding: const EdgeInsets.only(bottom: 10), child: Row(children: [
                  CircleAvatar(radius: 16, backgroundColor: AppTheme.lightBgGreen, child: Text('$rank', style: const TextStyle(color: AppTheme.primaryGreen, fontWeight: FontWeight.bold))),
                  const SizedBox(width: 10),
                  Expanded(child: Text(product.key, style: const TextStyle(fontWeight: FontWeight.w600))),
                  Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), decoration: BoxDecoration(color: const Color(0xFFEAF3FF), borderRadius: BorderRadius.circular(20)), child: Text('${product.value} terjual', style: const TextStyle(color: Color(0xFF1565C0), fontWeight: FontWeight.bold))),
                ]));
              }),
          ]),
        ),
      ]),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String title, value;
  final IconData icon;
  final Color color;
  const _SummaryCard({required this.title, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade200)),
    child: Row(children: [Container(width: 44, height: 44, decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: color)),
      const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [Text(title, style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)), const SizedBox(height: 4), Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17))]))]));
}

class _TransactionCard extends StatelessWidget {
  final Transaksi trx;
  final String Function(int) rupiah;
  final String Function(DateTime) tanggal;
  const _TransactionCard({required this.trx, required this.rupiah, required this.tanggal});

  @override
  Widget build(BuildContext context) => Card(margin: const EdgeInsets.only(bottom: 10), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)), child: ExpansionTile(
    tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6), childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
    leading: const CircleAvatar(backgroundColor: AppTheme.lightBgGreen, child: Icon(Icons.receipt, color: AppTheme.primaryGreen)),
    title: Text(trx.id, style: const TextStyle(fontWeight: FontWeight.bold)), subtitle: Text(tanggal(trx.tanggal), style: const TextStyle(fontSize: 12, color: AppTheme.textMuted)),
    trailing: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [Text(rupiah(trx.total), style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryGreen)), Text(trx.metodeBayar, style: const TextStyle(fontSize: 11, color: AppTheme.textMuted))]),
    children: trx.items.map((item) => Padding(padding: const EdgeInsets.symmetric(vertical: 3), child: Row(children: [Expanded(child: Text('${item.nama} × ${item.jumlah}')), Text(rupiah(item.subtotal))]))).toList()
      ..insert(0, Padding(padding: const EdgeInsets.symmetric(vertical: 3), child: Row(children: [const Expanded(child: Text('Kasir')), Text(trx.kasir)]))),
  ));
}