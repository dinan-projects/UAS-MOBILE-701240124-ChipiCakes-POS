import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/pos_provider.dart';
import '../../providers/product_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/chipi_components.dart';
import 'cart_screen.dart';

class PosScreen extends StatefulWidget {
  const PosScreen({super.key});

  @override
  State<PosScreen> createState() => _PosScreenState();
}

class _PosScreenState extends State<PosScreen> {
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

  @override
  Widget build(BuildContext context) {
    final products = context.watch<ProductProvider>();
    final pos = context.watch<PosProvider>();
    final items = products.filteredProducts;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kasir ChipiCakes-POS'),
        actions: [
          IconButton(
            tooltip: 'Keranjang',
            icon: Badge(
              isLabelVisible: pos.totalCartItems > 0,
              label: Text('${pos.totalCartItems}'),
              child: const Icon(Icons.shopping_cart_outlined),
            ),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const CartScreen()),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: products.setSearchQuery,
              decoration: const InputDecoration(
                hintText: 'Cari kue untuk transaksi...',
                prefixIcon: Icon(Icons.search_rounded),
              ),
            ),
          ),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: products.categories
                  .map(
                    (cat) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(cat),
                        selected: products.selectedCategory == cat,
                        selectedColor: ChipiColors.pinkSoft,
                        onSelected: (_) => products.setCategory(cat),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: products.isLoading && products.products.isEmpty
                ? const Center(
                    child: CircularProgressIndicator(
                      color: ChipiColors.pinkPrimary,
                    ),
                  )
                : items.isEmpty
                ? ChipiStateBox(
                    icon: Icons.cake_outlined,
                    title: 'Kue Tidak Ditemukan',
                    message: 'Coba ubah filter atau tambah produk baru.',
                    actionLabel: 'Reset Filter',
                    onAction: () {
                      _searchController.clear();
                      products.resetFilters();
                    },
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final p = items[index];
                      final canAdd = p.stock > 0;
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(12),
                          leading: CircleAvatar(
                            backgroundColor: ChipiColors.peachSoft,
                            child: const Icon(
                              Icons.cake_rounded,
                              color: ChipiColors.pinkPrimary,
                            ),
                          ),
                          title: Text(
                            p.name,
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                          subtitle: Text(
                            '${formatRupiah(p.price)} • Stok ${p.stock}',
                            style: TextStyle(
                              color: canAdd
                                  ? ChipiColors.mutedText
                                  : ChipiColors.coralDanger,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          trailing: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size(86, 38),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                            ),
                            onPressed: canAdd
                                ? () {
                                    final err = pos.addToCart(p);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          err ?? '${p.name} masuk keranjang.',
                                        ),
                                        duration: const Duration(
                                          milliseconds: 900,
                                        ),
                                        behavior: SnackBarBehavior.floating,
                                      ),
                                    );
                                  }
                                : null,
                            child: const Text('+ Keranjang'),
                          ),
                        ),
                      );
                    },
                  ),
          ),
          if (pos.totalCartItems > 0)
            Container(
              padding: const EdgeInsets.all(14),
              color: Colors.white,
              child: SafeArea(
                top: false,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const CartScreen(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.shopping_cart_checkout_rounded),
                  label: Text(
                    'Lihat Keranjang (${pos.totalCartItems}) • ${formatRupiah(pos.cartSubtotal)}',
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
