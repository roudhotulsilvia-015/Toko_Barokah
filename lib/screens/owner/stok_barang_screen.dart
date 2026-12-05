import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../models/barang.dart';
import '../../services/app_store.dart';
import '../../services/supabase_store.dart';
import '../../theme/app_theme.dart';

class StokBarangScreen extends StatefulWidget {
  const StokBarangScreen({super.key});

  @override
  State<StokBarangScreen> createState() => _StokBarangScreenState();
}

class _StokBarangScreenState extends State<StokBarangScreen> {
  String _query = '';

  String _rupiah(int value) {
    final text = value.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.');
    return 'Rp $text';
  }

  String _generateKodeBarang() {
    var nomorTerbesar = 0;
    for (final barang in AppStore.daftarBarang) {
      final match = RegExp(r'(\d+$)').firstMatch(barang.kode.trim());
      if (match != null) {
        final nomor = int.tryParse(match.group(1) ?? '') ?? 0;
        if (nomor > nomorTerbesar) nomorTerbesar = nomor;
      }
    }
    return 'BRG${(nomorTerbesar + 1).toString().padLeft(3, '0')}';
  }

  Future<void> _showBarangDialog({Barang? barang}) async {
    final kode = TextEditingController(text: barang?.kode ?? _generateKodeBarang());
    final nama = TextEditingController(text: barang?.nama ?? '');
    final harga = TextEditingController(text: barang?.harga.toString() ?? '');
    final stok = TextEditingController(text: barang?.stok.toString() ?? '');
    String? imageUrl = barang?.fotoUrl;

    await showDialog<void>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          Future<void> pilihGambar() async {
            final picked = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 70, maxWidth: 1200);
            if (picked != null) {
              final bytes = await picked.readAsBytes();
              setDialogState(() {
                imageUrl = 'data:image/${picked.name.split('.').last};base64,${base64Encode(Uint8List.fromList(bytes))}';
              });
            }
          }

          Widget previewGambar() {
            if (imageUrl == null || imageUrl!.isEmpty) {
              return const Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(Icons.add_photo_alternate_outlined, size: 36, color: AppTheme.textMuted),
                SizedBox(height: 6),
                Text('Upload gambar barang', style: TextStyle(color: AppTheme.textMuted)),
              ]);
            }
            if (imageUrl!.startsWith('data:image')) {
              return ClipRRect(borderRadius: BorderRadius.circular(10), child: Image.memory(base64Decode(imageUrl!.split(',').last), fit: BoxFit.cover, width: double.infinity, height: double.infinity));
            }
            return ClipRRect(borderRadius: BorderRadius.circular(10), child: Image.asset(imageUrl!, fit: BoxFit.cover, width: double.infinity, height: double.infinity,
              errorBuilder: (_, __, ___) => const Icon(Icons.broken_image_outlined, size: 40)));
          }

          return AlertDialog(
            title: Text(barang == null ? 'Tambah Barang' : 'Edit Barang'),
            content: SizedBox(
              width: 420,
              child: SingleChildScrollView(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  InkWell(
                    onTap: pilihGambar,
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: double.infinity,
                      height: 150,
                      decoration: BoxDecoration(color: const Color(0xFFF8F9FA), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade300)),
                      child: previewGambar(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(controller: nama, decoration: const InputDecoration(labelText: 'Nama barang', prefixIcon: Icon(Icons.shopping_basket_outlined))),
                  const SizedBox(height: 12),
                  TextField(controller: harga, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Harga', prefixText: 'Rp ')),
                  const SizedBox(height: 12),
                  TextField(controller: stok, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Stok', prefixIcon: Icon(Icons.inventory_outlined))),
                ]),
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
              ElevatedButton(
                onPressed: () async {
                  final hargaValue = int.tryParse(harga.text.trim()) ?? 0;
                  final stokValue = int.tryParse(stok.text.trim()) ?? 0;
                  if (nama.text.trim().isEmpty || hargaValue <= 0) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Nama dan harga wajib diisi')));
                    return;
                  }

                  try {
                    if (barang == null) {
                      final baru = Barang(
                        id: DateTime.now().millisecondsSinceEpoch.toString(),
                        kode: kode.text.trim(),
                        nama: nama.text.trim(),
                        harga: hargaValue,
                        stok: stokValue,
                        fotoUrl: imageUrl,
                      );
                      await SupabaseStore.tambahAtauEditBarang(baru);
                      if (!context.mounted) return;
                      setState(() {
                        AppStore.daftarBarang.add(baru);
                        AppStore.notifyBarangChanged();
                      });
                    } else {
                      final index = AppStore.daftarBarang.indexOf(barang);
                      final diperbarui = barang.copyWith(
                        nama: nama.text.trim(),
                        harga: hargaValue,
                        stok: stokValue,
                        fotoUrl: imageUrl,
                      );
                      await SupabaseStore.tambahAtauEditBarang(diperbarui);
                      if (!context.mounted) return;
                      setState(() {
                        AppStore.daftarBarang[index] = diperbarui;
                        AppStore.notifyBarangChanged();
                      });
                    }
                    await AppStore.muatDataSupabase();
                    if (context.mounted) Navigator.pop(context);
                  } catch (e) {
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Gagal menyimpan barang: $e')),
                    );
                  }
                },
                child: const Text('Simpan'),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _deleteBarang(Barang barang) async {
    final confirm = await showDialog<bool>(context: context, builder: (context) => AlertDialog(
      title: const Text('Hapus barang?'),
      content: Text('${barang.nama} akan dihapus dari daftar stok.'),
      actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')), ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Hapus'))],
    )) ?? false;
    if (confirm) {
      try {
        await SupabaseStore.hapusBarang(barang.id);
        await AppStore.muatDataSupabase();
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menghapus barang: $e')),
        );
      }
    }
  }

  Widget _buildThumbnail(Barang item) {
    if (item.fotoUrl == null || item.fotoUrl!.isEmpty) {
      return CircleAvatar(
        backgroundColor: item.stok <= 10 ? const Color(0xFFFFEBEE) : const Color(0xFFE8F5E9),
        child: Icon(Icons.inventory_2_outlined, color: item.stok <= 10 ? Colors.red : AppTheme.primaryGreen),
      );
    }

    Widget image;
    if (item.fotoUrl!.startsWith('data:image')) {
      image = Image.memory(
        base64Decode(item.fotoUrl!.split(',').last),
        width: 48,
        height: 48,
        fit: BoxFit.cover,
      );
    } else {
      image = Image.asset(
        item.fotoUrl!,
        width: 48,
        height: 48,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => const Icon(Icons.broken_image_outlined),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(width: 48, height: 48, child: image),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = AppStore.daftarBarang.where((item) => item.nama.toLowerCase().contains(_query.toLowerCase())).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Stok Barang')),
      floatingActionButton: FloatingActionButton(onPressed: () => _showBarangDialog(), tooltip: 'Tambah barang', child: const Icon(Icons.add)),
      body: Column(children: [
        Padding(padding: const EdgeInsets.all(16), child: TextField(onChanged: (value) => setState(() => _query = value), decoration: const InputDecoration(hintText: 'Cari nama barang', prefixIcon: Icon(Icons.search)))),
        Expanded(child: filtered.isEmpty
          ? const Center(child: Text('Barang tidak ditemukan'))
          : ListView.separated(padding: const EdgeInsets.fromLTRB(16, 0, 16, 16), itemCount: filtered.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final item = filtered[i];
                final low = item.stok <= 10;
                return Container(decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: Colors.grey.shade200)),
                  child: ListTile(contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    leading: _buildThumbnail(item),
                    title: Text(item.nama, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(_rupiah(item.harga)),
                    trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                      Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: BoxDecoration(color: low ? const Color(0xFFFFEBEE) : const Color(0xFFF1F8E9), borderRadius: BorderRadius.circular(20)),
                        child: Text('${item.stok} pcs', style: TextStyle(color: low ? Colors.red : AppTheme.primaryGreen, fontWeight: FontWeight.bold))),
                      PopupMenuButton<String>(onSelected: (value) => value == 'edit' ? _showBarangDialog(barang: item) : _deleteBarang(item), itemBuilder: (_) => const [
                        PopupMenuItem(value: 'edit', child: ListTile(leading: Icon(Icons.edit), title: Text('Edit'))),
                        PopupMenuItem(value: 'delete', child: ListTile(leading: Icon(Icons.delete, color: Colors.red), title: Text('Hapus'))),
                      ]),
                    ]),
                  ),
                );
              })),
      ]),
    );
  }
}