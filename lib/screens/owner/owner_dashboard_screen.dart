import 'package:flutter/material.dart';

import '../../services/app_store.dart';
import '../../theme/app_theme.dart';
import 'laporan_screen.dart';
import 'pengaturan_toko_screen.dart';
import 'stok_barang_screen.dart';
import '../kasir/kasir_pos_screen.dart';

class OwnerDashboardScreen extends StatefulWidget {
  const OwnerDashboardScreen({super.key});

  @override
  State<OwnerDashboardScreen> createState() => _OwnerDashboardScreenState();
}

class _OwnerDashboardScreenState extends State<OwnerDashboardScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.of(context).size.width >= 800;
    final pages = <Widget>[
      _DashboardOverview(
          onNavigate: (index) => setState(() => _selectedIndex = index)),
      const StokBarangScreen(),
      const LaporanScreen(),
      const PengaturanTokoScreen(),
      KasirPosScreen(
        ownerMode: true,
        onOwnerExit: () => setState(() => _selectedIndex = 0),
      ),
    ];

    if (wide) {
      return Scaffold(
        backgroundColor: const Color(0xFFF4F7F5),
        body: Row(
          children: [
            Container(
              width: MediaQuery.of(context).size.width >= 1100 ? 248 : 92,
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(right: BorderSide(color: Color(0xFFE8EEEA))),
              ),
              child: Column(
                children: [
                  const SizedBox(height: 24),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: Row(
                      mainAxisAlignment:
                          MediaQuery.of(context).size.width >= 1100
                              ? MainAxisAlignment.start
                              : MainAxisAlignment.center,
                      children: [
                        Image.asset('assets/images/logo.png',
                            width: 44,
                            height: 44,
                            errorBuilder: (_, __, ___) => const Icon(
                                Icons.storefront,
                                color: AppTheme.primaryGreen,
                                size: 44)),
                        if (MediaQuery.of(context).size.width >= 1100) ...[
                          const SizedBox(width: 10),
                          const Expanded(
                              child: Text('Toko Barokah',
                                  style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 16),
                                  overflow: TextOverflow.ellipsis)),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  _ModernNavItem(
                      index: 0,
                      selectedIndex: _selectedIndex,
                      icon: Icons.dashboard_rounded,
                      label: 'Dashboard',
                      expanded: MediaQuery.of(context).size.width >= 1100,
                      onTap: (index) => setState(() => _selectedIndex = index)),
                  _ModernNavItem(
                      index: 1,
                      selectedIndex: _selectedIndex,
                      icon: Icons.inventory_2_rounded,
                      label: 'Stok Barang',
                      expanded: MediaQuery.of(context).size.width >= 1100,
                      onTap: (index) => setState(() => _selectedIndex = index)),
                  _ModernNavItem(
                      index: 2,
                      selectedIndex: _selectedIndex,
                      icon: Icons.bar_chart_rounded,
                      label: 'Laporan',
                      expanded: MediaQuery.of(context).size.width >= 1100,
                      onTap: (index) => setState(() => _selectedIndex = index)),
                  _ModernNavItem(
                      index: 3,
                      selectedIndex: _selectedIndex,
                      icon: Icons.settings_rounded,
                      label: 'Pengaturan',
                      expanded: MediaQuery.of(context).size.width >= 1100,
                      onTap: (index) => setState(() => _selectedIndex = index)),
                  _ModernNavItem(
                      index: 4,
                      selectedIndex: _selectedIndex,
                      icon: Icons.point_of_sale_rounded,
                      label: 'Kasir',
                      expanded: MediaQuery.of(context).size.width >= 1100,
                      onTap: (index) => setState(() => _selectedIndex = index)),
                ],
              ),
            ),
            Expanded(
                child: IndexedStack(index: _selectedIndex, children: pages)),
          ],
        ),
      );
    }

    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) =>
            setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard),
              label: 'Dashboard'),
          NavigationDestination(
              icon: Icon(Icons.inventory_2_outlined),
              selectedIcon: Icon(Icons.inventory_2),
              label: 'Stok'),
          NavigationDestination(
              icon: Icon(Icons.bar_chart_outlined),
              selectedIcon: Icon(Icons.bar_chart),
              label: 'Laporan'),
          NavigationDestination(
              icon: Icon(Icons.settings_outlined),
              selectedIcon: Icon(Icons.settings),
              label: 'Pengaturan'),
          NavigationDestination(
              icon: Icon(Icons.point_of_sale_outlined),
              selectedIcon: Icon(Icons.point_of_sale),
              label: 'Kasir'),
        ],
      ),
    );
  }
}

class _DashboardOverview extends StatelessWidget {
  final ValueChanged<int> onNavigate;
  const _DashboardOverview({required this.onNavigate});

  String _rupiah(int value) {
    final text = value.toString().replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.');
    return 'Rp $text';
  }

  @override
  Widget build(BuildContext context) {
    final transactions = AppStore.riwayatTransaksi;
    final sales = transactions.fold<int>(0, (sum, item) => sum + item.total);
    final lowStock =
        AppStore.daftarBarang.where((item) => item.stok <= 10).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F5),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            floating: true,
            pinned: true,
            backgroundColor: const Color(0xFFF4F7F5),
            foregroundColor: AppTheme.textDark,
            elevation: 0,
            scrolledUnderElevation: 0,
            titleSpacing: 24,
            title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Dashboard Owner',
                      style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 20,
                          color: AppTheme.textDark)),
                  Text('Ringkasan ${AppStore.profilToko.namaToko}',
                      style: const TextStyle(
                          fontSize: 12, color: AppTheme.textMuted)),
                ]),
            actions: [
              Padding(
                  padding: const EdgeInsets.only(right: 18),
                  child: IconButton(
                      onPressed: () => onNavigate(3),
                      tooltip: 'Pengaturan',
                      style: IconButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppTheme.primaryGreen),
                      icon: const Icon(Icons.person_outline_rounded))),
            ],
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
            sliver: SliverList(
                delegate: SliverChildListDelegate([
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                      colors: [Color(0xFF1B5E20), Color(0xFF2E7D32)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight),
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(
                        color: const Color(0xFF1B5E20).withValues(alpha: 0.16),
                        blurRadius: 18,
                        offset: const Offset(0, 8))
                  ],
                ),
                child: Row(children: [
                  Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        const Text('Total Penjualan',
                            style: TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                                fontWeight: FontWeight.w600)),
                        const SizedBox(height: 8),
                        Text(_rupiah(sales),
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 28,
                                fontWeight: FontWeight.w800)),
                        const SizedBox(height: 6),
                        Text('${transactions.length} transaksi tercatat',
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 12)),
                      ])),
                  Container(
                      width: 58,
                      height: 58,
                      decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(16)),
                      child: const Icon(Icons.trending_up_rounded,
                          color: Colors.white, size: 30)),
                ]),
              ),
              const SizedBox(height: 18),
              LayoutBuilder(builder: (context, constraints) {
                final count = constraints.maxWidth >= 900
                    ? 3
                    : (constraints.maxWidth >= 560 ? 2 : 1);
                final cards = [
                  (
                    'Transaksi',
                    '${transactions.length}',
                    Icons.receipt_long_rounded,
                    const Color(0xFF1565C0),
                    const Color(0xFFEAF3FF)
                  ),
                  (
                    'Total Produk',
                    '${AppStore.daftarBarang.length}',
                    Icons.inventory_2_rounded,
                    const Color(0xFFEF6C00),
                    const Color(0xFFFFF1E7)
                  ),
                  (
                    'Stok Menipis',
                    '${lowStock.length}',
                    Icons.warning_amber_rounded,
                    const Color(0xFFC62828),
                    const Color(0xFFFFECEC)
                  ),
                ];
                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: count,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: count == 1 ? 2.8 : 1.65),
                  itemCount: cards.length,
                  itemBuilder: (_, i) => _MetricCard(
                      title: cards[i].$1,
                      value: cards[i].$2,
                      icon: cards[i].$3,
                      color: cards[i].$4,
                      background: cards[i].$5),
                );
              }),
              const SizedBox(height: 24),
              const Text('Akses Cepat',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textDark)),
              const SizedBox(height: 12),
              LayoutBuilder(builder: (context, constraints) {
                final width = constraints.maxWidth;
                final itemWidth = width >= 760
                    ? (width - 24) / 3
                    : (width >= 480 ? (width - 12) / 2 : width);
                return Wrap(spacing: 12, runSpacing: 12, children: [
                  SizedBox(
                      width: itemWidth,
                      child: _QuickAction(
                          icon: Icons.inventory_2_rounded,
                          label: 'Kelola Stok',
                          subtitle: 'Tambah & edit produk',
                          color: AppTheme.primaryGreen,
                          onTap: () => onNavigate(1))),
                  SizedBox(
                      width: itemWidth,
                      child: _QuickAction(
                          icon: Icons.bar_chart_rounded,
                          label: 'Lihat Laporan',
                          subtitle: 'Riwayat penjualan',
                          color: const Color(0xFF1565C0),
                          onTap: () => onNavigate(2))),
                  SizedBox(
                      width: itemWidth,
                      child: _QuickAction(
                          icon: Icons.store_rounded,
                          label: 'Pengaturan Toko',
                          subtitle: 'Profil & informasi',
                          color: const Color(0xFFEF6C00),
                          onTap: () => onNavigate(3))),
                ]);
              }),
              const SizedBox(height: 24),
              LayoutBuilder(builder: (context, constraints) {
                if (constraints.maxWidth < 800) {
                  return _LowStockPanel(items: lowStock, onTap: () => onNavigate(1));
                }
                return Align(
                  alignment: Alignment.centerLeft,
                  child: SizedBox(
                    width: constraints.maxWidth * 0.67,
                    child: _LowStockPanel(items: lowStock, onTap: () => onNavigate(1)),
                  ),
                );
              }),
            ])),
          ),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String title, value;
  final IconData icon;
  final Color color, background;
  const _MetricCard(
      {required this.title,
      required this.value,
      required this.icon,
      required this.color,
      required this.background});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE9EEEB)),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withValues(alpha: 0.025),
                  blurRadius: 12,
                  offset: const Offset(0, 4))
            ]),
        child: Row(children: [
          Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                  color: background, borderRadius: BorderRadius.circular(14)),
              child: Icon(icon, color: color, size: 24)),
          const SizedBox(width: 12),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                Text(title,
                    style: const TextStyle(
                        color: AppTheme.textMuted, fontSize: 12)),
                const SizedBox(height: 5),
                Text(value,
                    style: const TextStyle(
                        fontWeight: FontWeight.w800, fontSize: 21))
              ])),
        ]),
      );
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;
  const _QuickAction(
      {required this.icon,
      required this.label,
      required this.subtitle,
      required this.color,
      required this.onTap});

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, color: color),
                const SizedBox(height: 10),
                Text(label,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(subtitle,
                    style: const TextStyle(
                        fontSize: 12, color: AppTheme.textMuted)),
              ],
            ),
          ),
        ),
      );
}

class _ModernNavItem extends StatelessWidget {
  final int index;
  final int selectedIndex;
  final IconData icon;
  final String label;
  final bool expanded;
  final ValueChanged<int> onTap;

  const _ModernNavItem(
      {required this.index,
      required this.selectedIndex,
      required this.icon,
      required this.label,
      required this.expanded,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    final selected = index == selectedIndex;
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 3, 14, 3),
      child: InkWell(
        onTap: () => onTap(index),
        borderRadius: BorderRadius.circular(14),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: 52,
          decoration: BoxDecoration(
            color: selected ? const Color(0xFFEAF4ED) : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
          ),
          padding: EdgeInsets.symmetric(horizontal: expanded ? 14 : 0),
          child: Row(
              mainAxisAlignment:
                  expanded ? MainAxisAlignment.start : MainAxisAlignment.center,
              children: [
                Icon(icon,
                    color: selected
                        ? AppTheme.primaryGreen
                        : const Color(0xFF718079),
                    size: 22),
                if (expanded) ...[
                  const SizedBox(width: 12),
                  Text(label,
                      style: TextStyle(
                          fontWeight:
                              selected ? FontWeight.w800 : FontWeight.w600,
                          color: selected
                              ? AppTheme.primaryGreen
                              : const Color(0xFF4F5B54))),
                ],
              ]),
        ),
      ),
    );
  }
}

class _LowStockPanel extends StatelessWidget {
  final List<dynamic> items;
  final VoidCallback onTap;
  const _LowStockPanel({required this.items, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFE9EEEB)),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: 0.025),
                blurRadius: 12,
                offset: const Offset(0, 4))
          ]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Stok Menipis',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
        const SizedBox(height: 12),
        if (items.isEmpty) ...[
          const Text('Semua barang memiliki stok yang cukup.',
              style: TextStyle(color: AppTheme.textMuted)),
        ] else ...[
          Column(
            children: items
                .map((item) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                    color: Colors.redAccent,
                                    borderRadius: BorderRadius.circular(12)),
                                child: const Icon(Icons.warning_amber_rounded,
                                    color: Colors.white, size: 20)),
                            const SizedBox(width: 12),
                            Expanded(
                                child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                  Text(item.nama,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w600)),
                                  const SizedBox(height: 4),
                                  Text('Sisa stok: ${item.stok} pcs',
                                      style: const TextStyle(
                                          fontSize: 12,
                                          color: AppTheme.textMuted)),
                                ])),
                          ]),
                    ))
                .toList(),
          ),
        ],
        TextButton(
          onPressed: onTap,
          style: TextButton.styleFrom(foregroundColor: AppTheme.primaryGreen),
          child: const Text('Kelola Stok Barang'),
        ),
      ]),
    );
  }
}
