import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/product_model.dart';
import '../../providers/product_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/chipi_components.dart';
import '../../widgets/confirm_dialogs.dart';
import 'product_detail_screen.dart';
import 'product_form_screen.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductProvider>().loadProducts();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openForm({ProductModel? product}) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => ProductFormScreen(initialProduct: product),
      ),
    );
  }

  Future<void> _confirmDelete(ProductModel product) async {
    if (product.id == null) return;
    final confirmed = await showDeleteConfirmDialog(
      context,
      itemName: product.name,
    );
    if (!confirmed || !mounted) return;

    final ok = await context.read<ProductProvider>().deleteProduct(product.id!);
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Produk "${product.name}" dihapus.'
              : (context.read<ProductProvider>().errorMessage ??
                    'Gagal menghapus produk.'),
        ),
        backgroundColor: ok ? null : ChipiColors.coralDanger,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProductProvider>();
    final items = provider.filteredProducts;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Katalog Produk Kue'),
        actions: [
          PopupMenuButton<ProductSortOption>(
            tooltip: 'Urutkan',
            icon: const Icon(Icons.sort_rounded),
            onSelected: provider.setSortOption,
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: ProductSortOption.newest,
                child: Text('Terbaru'),
              ),
              PopupMenuItem(
                value: ProductSortOption.nameAsc,
                child: Text('Nama (A–Z)'),
              ),
              PopupMenuItem(
                value: ProductSortOption.priceAsc,
                child: Text('Harga Terendah'),
              ),
              PopupMenuItem(
                value: ProductSortOption.priceDesc,
                child: Text('Harga Tertinggi'),
              ),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: ChipiColors.pinkPrimary,
        foregroundColor: Colors.white,
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tambah Kue'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: provider.setSearchQuery,
              decoration: InputDecoration(
                hintText: 'Cari nama kue atau kategori...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: provider.searchQuery.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: () {
                          _searchController.clear();
                          provider.setSearchQuery('');
                        },
                      ),
              ),
            ),
          ),
          SizedBox(
            height: 42,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                ...provider.categories.map((cat) {
                  final selected = provider.selectedCategory == cat;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(cat),
                      selected: selected,
                      selectedColor: ChipiColors.pinkSoft,
                      onSelected: (_) => provider.setCategory(cat),
                    ),
                  );
                }),
                FilterChip(
                  label: const Text('Stok Ready'),
                  selected: provider.onlyInStock,
                  selectedColor: ChipiColors.butterYellow,
                  onSelected: provider.setOnlyInStock,
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(child: _buildListBody(provider, items)),
        ],
      ),
    );
  }

  Widget _buildListBody(ProductProvider provider, List<ProductModel> items) {
    if (provider.isLoading && provider.products.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: ChipiColors.pinkPrimary),
      );
    }

    if (provider.errorMessage != null && provider.products.isEmpty) {
      return ChipiStateBox(
        icon: Icons.error_outline_rounded,
        title: 'Gagal Memuat Produk',
        message: provider.errorMessage!,
        accentColor: ChipiColors.coralDanger,
        actionLabel: 'Muat Ulang',
        onAction: provider.loadProducts,
      );
    }

    if (items.isEmpty) {
      return ChipiStateBox(
        icon: Icons.bakery_dining_outlined,
        title: 'Produk Tidak Ditemukan',
        message: 'Coba ubah kata kunci pencarian, filter kategori, atau tambah kue baru.',
        actionLabel: 'Reset Filter',
        onAction: () {
          _searchController.clear();
          provider.resetFilters();
        },
      );
    }

    return RefreshIndicator(
      onRefresh: provider.loadProducts,
      color: ChipiColors.pinkPrimary,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
        itemCount: items.length,
        itemBuilder: (context, index) {
          final item = items[index];
          final hasImage =
              item.imagePath != null && File(item.imagePath!).existsSync();

          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              contentPadding: const EdgeInsets.all(12),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ProductDetailScreen(product: item),
                  ),
                );
              },
              leading: Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: ChipiColors.peachSoft,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: hasImage
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Image.file(
                          File(item.imagePath!),
                          fit: BoxFit.cover,
                        ),
                      )
                    : const Icon(
                        Icons.cake_rounded,
                        color: ChipiColors.pinkPrimary,
                      ),
              ),
              title: Text(
                item.name,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      formatRupiah(item.price),
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: ChipiColors.pinkPrimary,
                      ),
                    ),
                    ChipiPillTag(
                      label: item.category,
                      bgColor: ChipiColors.lavenderSoft,
                    ),
                    ChipiPillTag(
                      label: 'Stok ${item.stock}',
                      bgColor: item.stock > 0
                          ? ChipiColors.butterYellow
                          : ChipiColors.coralDanger.withValues(alpha: 0.16),
                    ),
                  ],
                ),
              ),
              trailing: PopupMenuButton<String>(
                onSelected: (action) {
                  if (action == 'edit') _openForm(product: item);
                  if (action == 'delete') _confirmDelete(item);
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'edit', child: Text('Edit')),
                  PopupMenuItem(value: 'delete', child: Text('Hapus')),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
