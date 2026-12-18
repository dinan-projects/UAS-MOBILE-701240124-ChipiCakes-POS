import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/product_model.dart';

enum ProductSortOption { newest, nameAsc, priceAsc, priceDesc }

class ProductProvider extends ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  List<ProductModel> _products = [];
  bool _isLoading = false;
  String? _errorMessage;

  String _searchQuery = '';
  String _selectedCategory = 'Semua';
  bool _onlyInStock = false;
  ProductSortOption _sortOption = ProductSortOption.newest;

  List<ProductModel> get products => _products;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;
  bool get onlyInStock => _onlyInStock;
  ProductSortOption get sortOption => _sortOption;

  int get totalProducts => _products.length;
  int get totalStock => _products.fold<int>(0, (sum, item) => sum + item.stock);

  List<String> get categories {
    final set = <String>{'Semua', 'Cake', 'Pastry', 'Cookies', 'Tart'};
    for (final p in _products) {
      if (p.category.trim().isNotEmpty) {
        set.add(p.category.trim());
      }
    }
    return set.toList();
  }

  List<ProductModel> get filteredProducts {
    final query = _searchQuery.trim().toLowerCase();

    final list = _products.where((item) {
      final matchesQuery =
          query.isEmpty ||
          item.name.toLowerCase().contains(query) ||
          item.category.toLowerCase().contains(query);
      final matchesCategory =
          _selectedCategory == 'Semua' || item.category == _selectedCategory;
      final matchesStock = !_onlyInStock || item.stock > 0;
      return matchesQuery && matchesCategory && matchesStock;
    }).toList();

    switch (_sortOption) {
      case ProductSortOption.nameAsc:
        list.sort(
          (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        );
      case ProductSortOption.priceAsc:
        list.sort((a, b) => a.price.compareTo(b.price));
      case ProductSortOption.priceDesc:
        list.sort((a, b) => b.price.compareTo(a.price));
      case ProductSortOption.newest:
        list.sort((a, b) => (b.id ?? 0).compareTo(a.id ?? 0));
    }

    return list;
  }

  Future<void> loadProducts() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _products = await _dbHelper.getAllProducts();
    } catch (e) {
      _errorMessage = 'Gagal memuat data produk: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addProduct(ProductModel product) async {
    _errorMessage = null;
    try {
      await _dbHelper.insertProduct(product);
      await loadProducts();
      return true;
    } catch (e) {
      _errorMessage = 'Gagal menambah produk: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateProduct(ProductModel product) async {
    _errorMessage = null;
    try {
      await _dbHelper.updateProduct(product);
      await loadProducts();
      return true;
    } catch (e) {
      _errorMessage = 'Gagal memperbarui produk: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteProduct(int id) async {
    _errorMessage = null;
    try {
      await _dbHelper.deleteProduct(id);
      await loadProducts();
      return true;
    } catch (e) {
      _errorMessage = 'Gagal menghapus produk: $e';
      notifyListeners();
      return false;
    }
  }

  void setSearchQuery(String value) {
    _searchQuery = value;
    notifyListeners();
  }

  void setCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setOnlyInStock(bool value) {
    _onlyInStock = value;
    notifyListeners();
  }

  void setSortOption(ProductSortOption option) {
    _sortOption = option;
    notifyListeners();
  }

  void resetFilters() {
    _searchQuery = '';
    _selectedCategory = 'Semua';
    _onlyInStock = false;
    _sortOption = ProductSortOption.newest;
    notifyListeners();
  }
}
