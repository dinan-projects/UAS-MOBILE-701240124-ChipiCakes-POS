import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/product_model.dart';
import '../../providers/product_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/chipi_components.dart';
import '../../widgets/confirm_dialogs.dart';
import 'product_form_screen.dart';

class ProductDetailScreen extends StatelessWidget {
  final ProductModel product;

  const ProductDetailScreen({super.key, required this.product});

  Future<void> _deleteProduct(BuildContext context) async {
    final id = product.id;
    if (id == null) return;

    final confirmed = await showDeleteConfirmDialog(
      context,
      itemName: product.name,
    );
    if (!confirmed || !context.mounted) return;

    final ok = await context.read<ProductProvider>().deleteProduct(id);
    if (!context.mounted) return;

    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Produk "${product.name}" berhasil dihapus.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.of(context).pop(true);
    } else {
      final err = context.read<ProductProvider>().errorMessage;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(err ?? 'Gagal menghapus produk.'),
          backgroundColor: ChipiColors.coralDanger,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProductProvider>();
    final current = provider.products.firstWhere(
      (p) => p.id == product.id,
      orElse: () => product,
    );

    final hasImage =
        current.imagePath != null && File(current.imagePath!).existsSync();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Produk'),
        actions: [
          IconButton(
            tooltip: 'Edit',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () async {
              await Navigator.of(context).push<bool>(
                MaterialPageRoute<bool>(
                  builder: (_) => ProductFormScreen(initialProduct: current),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Hapus',
            icon: const Icon(
              Icons.delete_outline_rounded,
              color: ChipiColors.coralDanger,
            ),
            onPressed: () => _deleteProduct(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            height: 200,
            decoration: BoxDecoration(
              color: ChipiColors.pinkSoft,
              borderRadius: BorderRadius.circular(24),
            ),
            child: hasImage
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: Image.file(
                      File(current.imagePath!),
                      fit: BoxFit.cover,
                    ),
                  )
                : const Center(
                    child: Icon(
                      Icons.cake_rounded,
                      size: 72,
                      color: ChipiColors.pinkPrimary,
                    ),
                  ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      ChipiPillTag(
                        label: current.category,
                        bgColor: ChipiColors.lavenderSoft,
                      ),
                      const SizedBox(width: 8),
                      ChipiPillTag(
                        label: current.stock > 0
                            ? 'Stok: ${current.stock}'
                            : 'Stok Habis',
                        bgColor: current.stock > 0
                            ? ChipiColors.butterYellow
                            : ChipiColors.coralDanger.withValues(alpha: 0.16),
                        textColor: current.stock > 0
                            ? ChipiColors.chocoText
                            : ChipiColors.coralDanger,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    current.name,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: ChipiColors.chocoText,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    formatRupiah(current.price),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: ChipiColors.pinkPrimary,
                    ),
                  ),
                  const Divider(height: 24),
                  const Text(
                    'Deskripsi',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: ChipiColors.mutedText,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    current.description.isEmpty
                        ? 'Tidak ada deskripsi tambahan.'
                        : current.description,
                    style: const TextStyle(
                      fontSize: 14,
                      color: ChipiColors.chocoText,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
