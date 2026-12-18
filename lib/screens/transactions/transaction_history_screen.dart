import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../models/transaction_model.dart';
import '../../providers/pos_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/chipi_components.dart';
import 'transaction_detail_screen.dart';

class TransactionHistoryScreen extends StatefulWidget {
  const TransactionHistoryScreen({super.key});

  @override
  State<TransactionHistoryScreen> createState() =>
      _TransactionHistoryScreenState();
}

class _TransactionHistoryScreenState extends State<TransactionHistoryScreen> {
  final _searchController = TextEditingController();
  String _selectedMethod = 'semua';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<PosProvider>().loadTransactions();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _formatDate(String iso) {
    final dt = DateTime.tryParse(iso);
    if (dt == null) return iso;
    return DateFormat('dd MMM yyyy, HH:mm', 'id_ID').format(dt);
  }

  List<TransactionRecord> _filter(List<TransactionRecord> source) {
    final q = _searchController.text.trim().toLowerCase();
    return source.where((tx) {
      final matchesMethod =
          _selectedMethod == 'semua' || tx.paymentMethod == _selectedMethod;
      final matchesQuery =
          q.isEmpty ||
          tx.transactionCode.toLowerCase().contains(q) ||
          tx.cashierName.toLowerCase().contains(q);
      return matchesMethod && matchesQuery;
    }).toList();
  }

  Color _badgeColor(String method) {
    switch (method) {
      case 'tunai':
        return ChipiColors.butterYellow;
      case 'transfer_bank':
        return ChipiColors.lavenderSoft;
      case 'qris':
        return ChipiColors.pinkSoft;
      default:
        return ChipiColors.peachSoft;
    }
  }

  @override
  Widget build(BuildContext context) {
    final pos = context.watch<PosProvider>();
    final items = _filter(pos.transactions);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Transaksi'),
        actions: [
          IconButton(
            tooltip: 'Muat Ulang',
            onPressed: () => context.read<PosProvider>().loadTransactions(),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Cari kode transaksi atau kasir...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                        },
                      ),
              ),
            ),
          ),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _buildFilterChip('semua', 'Semua'),
                const SizedBox(width: 8),
                _buildFilterChip('tunai', 'Tunai'),
                const SizedBox(width: 8),
                _buildFilterChip('transfer_bank', 'Transfer Bank'),
                const SizedBox(width: 8),
                _buildFilterChip('qris', 'QRIS'),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(child: _buildBody(pos, items)),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String value, String label) {
    return FilterChip(
      label: Text(label),
      selected: _selectedMethod == value,
      selectedColor: ChipiColors.pinkSoft,
      onSelected: (_) => setState(() => _selectedMethod = value),
    );
  }

  Widget _buildBody(PosProvider pos, List<TransactionRecord> items) {
    if (pos.isLoadingTransactions && pos.transactions.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: ChipiColors.pinkPrimary),
      );
    }

    if (pos.errorMessage != null && pos.transactions.isEmpty) {
      return ChipiStateBox(
        icon: Icons.error_outline_rounded,
        title: 'Gagal Memuat Riwayat',
        message: pos.errorMessage!,
        accentColor: ChipiColors.coralDanger,
        actionLabel: 'Coba Lagi',
        onAction: () => context.read<PosProvider>().loadTransactions(),
      );
    }

    if (items.isEmpty) {
      return ChipiStateBox(
        icon: Icons.receipt_long_outlined,
        title: 'Belum Ada Transaksi',
        message: 'Transaksi yang sudah selesai akan muncul di sini. Coba ubah filter pencarian jika perlu.',
        actionLabel:
            _selectedMethod != 'semua' || _searchController.text.isNotEmpty
            ? 'Reset Filter'
            : null,
        onAction: () {
          _searchController.clear();
          setState(() => _selectedMethod = 'semua');
        },
      );
    }

    return RefreshIndicator(
      color: ChipiColors.pinkPrimary,
      onRefresh: () => context.read<PosProvider>().loadTransactions(),
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
        itemCount: items.length,
        itemBuilder: (context, index) {
          final tx = items[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              contentPadding: const EdgeInsets.all(14),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => TransactionDetailScreen(transaction: tx),
                  ),
                );
              },
              leading: CircleAvatar(
                backgroundColor: _badgeColor(tx.paymentMethod),
                child: const Icon(
                  Icons.receipt_rounded,
                  color: ChipiColors.chocoText,
                  size: 20,
                ),
              ),
              title: Text(
                tx.transactionCode,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${_formatDate(tx.createdAt)} • ${tx.cashierName}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: ChipiColors.mutedText,
                      ),
                    ),
                    const SizedBox(height: 6),
                    ChipiPillTag(
                      label: tx.paymentLabel,
                      bgColor: _badgeColor(tx.paymentMethod),
                    ),
                  ],
                ),
              ),
              trailing: Text(
                formatRupiah(tx.totalAmount),
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                  color: ChipiColors.pinkPrimary,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
