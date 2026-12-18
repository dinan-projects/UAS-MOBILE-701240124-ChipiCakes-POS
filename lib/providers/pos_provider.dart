import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/cart_item_model.dart';
import '../models/product_model.dart';
import '../models/transaction_model.dart';

class PosProvider extends ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  final List<CartItemModel> _cart = [];
  List<TransactionRecord> _transactions = [];

  bool _isLoadingTransactions = false;
  bool _isSubmitting = false;
  String? _errorMessage;

  List<CartItemModel> get cart => List.unmodifiable(_cart);
  List<TransactionRecord> get transactions => List.unmodifiable(_transactions);
  bool get isLoadingTransactions => _isLoadingTransactions;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;

  int get totalCartItems =>
      _cart.fold<int>(0, (sum, item) => sum + item.quantity);

  int get cartSubtotal =>
      _cart.fold<int>(0, (sum, item) => sum + item.subtotal);

  int get totalRevenue =>
      _transactions.fold<int>(0, (sum, tx) => sum + tx.totalAmount);

  int get totalTransactions => _transactions.length;

  List<TransactionRecord> get todayTransactions {
    final now = DateTime.now();
    return _transactions.where((tx) {
      final dt = DateTime.tryParse(tx.createdAt);
      if (dt == null) return false;
      return dt.year == now.year && dt.month == now.month && dt.day == now.day;
    }).toList();
  }

  int get todayRevenue =>
      todayTransactions.fold<int>(0, (sum, tx) => sum + tx.totalAmount);

  Map<String, int> get revenueByPaymentMethod {
    final map = <String, int>{'tunai': 0, 'transfer_bank': 0, 'qris': 0};
    for (final tx in _transactions) {
      map[tx.paymentMethod] = (map[tx.paymentMethod] ?? 0) + tx.totalAmount;
    }
    return map;
  }

  Map<String, int> get dailyRevenueSummary {
    final map = <String, int>{};
    for (final tx in _transactions) {
      final dt = DateTime.tryParse(tx.createdAt);
      if (dt == null) continue;
      final key =
          '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
      map[key] = (map[key] ?? 0) + tx.totalAmount;
    }
    return map;
  }

  Map<String, int> get monthlyRevenueSummary {
    final map = <String, int>{};
    for (final tx in _transactions) {
      final dt = DateTime.tryParse(tx.createdAt);
      if (dt == null) continue;
      final key = '${dt.year}-${dt.month.toString().padLeft(2, '0')}';
      map[key] = (map[key] ?? 0) + tx.totalAmount;
    }
    return map;
  }

  List<MapEntry<String, int>> get topSellingProducts {
    final qtyMap = <String, int>{};
    for (final tx in _transactions) {
      for (final item in tx.items) {
        qtyMap[item.productName] =
            (qtyMap[item.productName] ?? 0) + item.quantity;
      }
    }
    final entries = qtyMap.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return entries.take(5).toList();
  }

  Future<void> loadTransactions() async {
    _isLoadingTransactions = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _transactions = await _dbHelper.getAllTransactions();
    } catch (e) {
      _errorMessage = 'Gagal memuat riwayat transaksi: $e';
    } finally {
      _isLoadingTransactions = false;
      notifyListeners();
    }
  }

  String? addToCart(ProductModel product) {
    if (product.id == null) return 'Produk tidak memiliki ID valid.';
    if (product.stock <= 0) return 'Stok "${product.name}" sedang habis.';

    final index = _cart.indexWhere((c) => c.product.id == product.id);
    if (index >= 0) {
      final currentQty = _cart[index].quantity;
      if (currentQty >= product.stock) {
        return 'Jumlah di keranjang sudah mencapai batas stok (${product.stock}).';
      }
      _cart[index] = _cart[index].copyWith(quantity: currentQty + 1);
    } else {
      _cart.add(CartItemModel(product: product, quantity: 1));
    }

    notifyListeners();
    return null;
  }

  String? updateQuantity(int productId, int newQty) {
    final index = _cart.indexWhere((c) => c.product.id == productId);
    if (index < 0) return null;

    if (newQty <= 0) {
      _cart.removeAt(index);
      notifyListeners();
      return null;
    }

    final maxStock = _cart[index].product.stock;
    if (newQty > maxStock) {
      return 'Maksimal stok tersedia $maxStock item.';
    }

    _cart[index] = _cart[index].copyWith(quantity: newQty);
    notifyListeners();
    return null;
  }

  void removeFromCart(int productId) {
    _cart.removeWhere((c) => c.product.id == productId);
    notifyListeners();
  }

  void clearCart() {
    _cart.clear();
    notifyListeners();
  }

  Future<TransactionRecord?> checkout({
    required String cashierName,
    required String paymentMethod,
    String? bankName,
    String? referenceNote,
    required int paidAmount,
  }) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final created = await _dbHelper.createTransaction(
        cashierName: cashierName,
        paymentMethod: paymentMethod,
        bankName: bankName,
        referenceNote: referenceNote,
        cartItems: List<CartItemModel>.from(_cart),
        paidAmount: paidAmount,
      );

      _cart.clear();
      await loadTransactions();
      return created;
    } catch (e) {
      _errorMessage = e
          .toString()
          .replaceFirst('Bad state: ', '')
          .replaceFirst('Invalid argument(s): ', '');
      return null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }
}
