import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/pos_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/chipi_components.dart';
import 'payment_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final pos = context.watch<PosProvider>();
    final cart = pos.cart;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Keranjang Belanja'),
        actions: [
          if (cart.isNotEmpty)
            TextButton(
              onPressed: pos.clearCart,
              child: const Text('Kosongkan'),
            ),
        ],
      ),
      body: cart.isEmpty
          ? ChipiStateBox(
              icon: Icons.shopping_cart_outlined,
              title: 'Keranjang Masih Kosong',
              message: 'Pilih kue dari halaman kasir untuk memulai transaksi.',
              actionLabel: 'Kembali Pilih Kue',
              onAction: () => Navigator.of(context).pop(),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: cart.length,
                    itemBuilder: (context, index) {
                      final item = cart[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.product.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 15,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${formatRupiah(item.product.price)} • Stok ${item.product.stock}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: ChipiColors.mutedText,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Subtotal: ${formatRupiah(item.subtotal)}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        color: ChipiColors.pinkPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Row(
                                children: [
                                  IconButton(
                                    icon: const Icon(
                                      Icons.remove_circle_outline,
                                    ),
                                    onPressed: () {
                                      if (item.product.id == null) return;
                                      pos.updateQuantity(
                                        item.product.id!,
                                        item.quantity - 1,
                                      );
                                    },
                                  ),
                                  Text(
                                    '${item.quantity}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 15,
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.add_circle_outline),
                                    onPressed: () {
                                      if (item.product.id == null) return;
                                      final err = pos.updateQuantity(
                                        item.product.id!,
                                        item.quantity + 1,
                                      );
                                      if (err != null) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(err),
                                            behavior: SnackBarBehavior.floating,
                                          ),
                                        );
                                      }
                                    },
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.delete_outline_rounded,
                                      color: ChipiColors.coralDanger,
                                    ),
                                    onPressed: () {
                                      if (item.product.id == null) return;
                                      pos.removeFromCart(item.product.id!);
                                    },
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    border: Border(
                      top: BorderSide(color: ChipiColors.pinkSoft),
                    ),
                  ),
                  child: SafeArea(
                    top: false,
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Total Pembayaran',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              formatRupiah(pos.cartSubtotal),
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: ChipiColors.pinkPrimary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const PaymentScreen(),
                              ),
                            );
                          },
                          child: const Text('Lanjut ke Pembayaran'),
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
