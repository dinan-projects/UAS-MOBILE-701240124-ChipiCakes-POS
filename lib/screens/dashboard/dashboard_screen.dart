import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../providers/pos_provider.dart';
import '../../providers/product_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/chipi_components.dart';
import '../../widgets/confirm_dialogs.dart';
import '../auth/login_screen.dart';
import '../pos/pos_screen.dart';
import '../products/product_list_screen.dart';
import '../reports/sales_report_screen.dart';
import '../transactions/transaction_history_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _navIndex = 0;
  bool _isRefreshing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _refreshAllData();
    });
  }

  Future<void> _refreshAllData() async {
    if (_isRefreshing) return;
    setState(() => _isRefreshing = true);

    final productProvider = context.read<ProductProvider>();
    final posProvider = context.read<PosProvider>();
    try {
      await Future.wait([
        productProvider.loadProducts(),
        posProvider.loadTransactions(),
      ]);
    } finally {
      if (mounted) {
        setState(() => _isRefreshing = false);
      }
    }
  }

  Future<void> _handleLogout() async {
    final confirmed = await showLogoutConfirmDialog(context);
    if (!confirmed || !mounted) return;

    await context.read<AuthProvider>().logout();
    if (!mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) => const LoginScreen(homeScreen: DashboardScreen()),
      ),
      (_) => false,
    );
  }

  Future<void> _openRoute(Widget screen) async {
    await Navigator.of(context)
        .push<void>(MaterialPageRoute<void>(builder: (_) => screen));
    if (!mounted) return;
    setState(() => _navIndex = 0);
    await _refreshAllData();
  }

  void _showTopProductSheet(String productName, int soldCount) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: ChipiColors.pinkSoft,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.cake_rounded,
                    color: ChipiColors.chocoText,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        productName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: ChipiColors.chocoText,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$soldCount unit terjual',
                        style: const TextStyle(
                          fontSize: 13,
                          color: ChipiColors.mutedText,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(ctx);
                      _openRoute(const ProductListScreen());
                    },
                    icon: const Icon(Icons.bakery_dining_rounded),
                    label: const Text('Kelola Produk'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(ctx);
                      _openRoute(const PosScreen());
                    },
                    icon: const Icon(Icons.point_of_sale_rounded),
                    label: const Text('Buka Kasir'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final products = context.watch<ProductProvider>();
    final pos = context.watch<PosProvider>();

    final isLoading = products.isLoading || pos.isLoadingTransactions;
    final errorMsg = products.errorMessage ?? pos.errorMessage;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                'assets/images/app_icon.png',
                width: 36,
                height: 36,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'ChipiCakes-POS',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                ),
                Text(
                  'Halo, ${auth.cashierName}',
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: ChipiColors.mutedText,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Segarkan Data',
            onPressed: _isRefreshing ? null : _refreshAllData,
            icon: AnimatedRotation(
              turns: _isRefreshing ? 1 : 0,
              duration: const Duration(milliseconds: 550),
              curve: Curves.easeInOut,
              child: const Icon(Icons.refresh_rounded),
            ),
          ),
          IconButton(
            tooltip: 'Keluar',
            onPressed: _handleLogout,
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshAllData,
        color: ChipiColors.pinkPrimary,
        child: _buildBody(
          isLoading: isLoading,
          errorMsg: errorMsg,
          products: products,
          pos: pos,
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _navIndex,
        backgroundColor: Colors.white,
        indicatorColor: ChipiColors.pinkSoft,
        onDestinationSelected: (index) async {
          switch (index) {
            case 0:
              setState(() => _navIndex = 0);
              await _refreshAllData();
            case 1:
              await _openRoute(const ProductListScreen());
            case 2:
              await _openRoute(const PosScreen());
            case 3:
              await _openRoute(const TransactionHistoryScreen());
            case 4:
              await _openRoute(const SalesReportScreen());
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.bakery_dining_outlined),
            selectedIcon: Icon(Icons.bakery_dining_rounded),
            label: 'Produk',
          ),
          NavigationDestination(
            icon: Icon(Icons.point_of_sale_outlined),
            selectedIcon: Icon(Icons.point_of_sale_rounded),
            label: 'Kasir',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long_rounded),
            label: 'Riwayat',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart_rounded),
            label: 'Laporan',
          ),
        ],
      ),
    );
  }

  Widget _buildBody({
    required bool isLoading,
    required String? errorMsg,
    required ProductProvider products,
    required PosProvider pos,
  }) {
    if (isLoading && products.products.isEmpty && pos.transactions.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: ChipiColors.pinkPrimary),
      );
    }

    if (errorMsg != null && products.products.isEmpty) {
      return ChipiStateBox(
        icon: Icons.cloud_off_rounded,
        title: 'Gagal Memuat Dasbor',
        message: errorMsg,
        accentColor: ChipiColors.coralDanger,
        actionLabel: 'Coba Lagi',
        onAction: _refreshAllData,
      );
    }

    final topProducts = pos.topSellingProducts;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [ChipiColors.pinkPrimary, ChipiColors.peach],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const ChipiPillTag(
                label: 'Ringkasan Hari Ini',
                bgColor: Colors.white,
                textColor: ChipiColors.chocoText,
              ),
              const SizedBox(height: 12),
              Text(
                formatRupiah(pos.todayRevenue),
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${pos.todayTransactions.length} transaksi selesai hari ini',
                style: const TextStyle(
                  fontSize: 13,
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: ChipiColors.chocoText,
                  ),
                  onPressed: () => _openRoute(const PosScreen()),
                  icon: const Icon(Icons.add_shopping_cart_rounded),
                  label: const Text('Mulai Transaksi Baru'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.35,
          children: [
            _MetricCard(
              title: 'Total Produk',
              value: '${products.totalProducts}',
              color: ChipiColors.pinkSoft,
              icon: Icons.cake_rounded,
              onTap: () => _openRoute(const ProductListScreen()),
            ),
            _MetricCard(
              title: 'Total Stok',
              value: '${products.totalStock}',
              color: ChipiColors.butterYellow,
              icon: Icons.inventory_2_rounded,
              onTap: () => _openRoute(const ProductListScreen()),
            ),
            _MetricCard(
              title: 'Total Transaksi',
              value: '${pos.totalTransactions}',
              color: ChipiColors.lavenderSoft,
              icon: Icons.receipt_rounded,
              onTap: () => _openRoute(const TransactionHistoryScreen()),
            ),
            _MetricCard(
              title: 'Total Pendapatan',
              value: formatRupiah(pos.totalRevenue),
              color: ChipiColors.peachSoft,
              icon: Icons.payments_rounded,
              onTap: () => _openRoute(const SalesReportScreen()),
            ),
          ],
        ),
        const SizedBox(height: 18),
        const Text(
          'Produk Terlaris',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: ChipiColors.chocoText,
          ),
        ),
        const SizedBox(height: 8),
        if (topProducts.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(18),
              child: Text(
                'Belum ada penjualan tercatat. Selesaikan transaksi pertama untuk melihat produk terlaris.',
                style: TextStyle(color: ChipiColors.mutedText, fontSize: 13),
              ),
            ),
          )
        else
          ...topProducts.asMap().entries.map((entry) {
            final rank = entry.key + 1;
            final item = entry.value;
            return _InteractiveCard(
              margin: const EdgeInsets.only(bottom: 8),
              onTap: () => _showTopProductSheet(item.key, item.value),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: ChipiColors.pinkSoft,
                  child: Text(
                    '#$rank',
                    style: const TextStyle(
                      color: ChipiColors.chocoText,
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    ),
                  ),
                ),
                title: Text(
                  item.key,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ChipiPillTag(
                      label: '${item.value} terjual',
                      bgColor: ChipiColors.butterYellow,
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: ChipiColors.mutedText,
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }
}

class _MetricCard extends StatefulWidget {
  final String title;
  final String value;
  final Color color;
  final IconData icon;
  final VoidCallback onTap;

  const _MetricCard({
    required this.title,
    required this.value,
    required this.color,
    required this.icon,
    required this.onTap,
  });

  @override
  State<_MetricCard> createState() => _MetricCardState();
}

class _MetricCardState extends State<_MetricCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    const radius = BorderRadius.all(Radius.circular(16));
    return AnimatedScale(
      scale: _pressed ? 0.96 : 1.0,
      duration: const Duration(milliseconds: 110),
      curve: Curves.easeOut,
      child: Card(
        color: widget.color,
        shape: const RoundedRectangleBorder(borderRadius: radius),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: widget.onTap,
          onHighlightChanged: (active) {
            if (_pressed != active) setState(() => _pressed = active);
          },
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Icon(widget.icon, color: ChipiColors.chocoText, size: 22),
                    const Icon(
                      Icons.arrow_outward_rounded,
                      color: ChipiColors.mutedText,
                      size: 16,
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: ChipiColors.chocoText,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.title,
                      style: const TextStyle(
                        fontSize: 12,
                        color: ChipiColors.mutedText,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InteractiveCard extends StatefulWidget {
  final Widget child;
  final EdgeInsetsGeometry? margin;
  final VoidCallback onTap;

  const _InteractiveCard({
    required this.child,
    required this.onTap,
    this.margin,
  });

  @override
  State<_InteractiveCard> createState() => _InteractiveCardState();
}

class _InteractiveCardState extends State<_InteractiveCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _pressed ? 0.98 : 1.0,
      duration: const Duration(milliseconds: 110),
      curve: Curves.easeOut,
      child: Card(
        margin: widget.margin,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: widget.onTap,
          onHighlightChanged: (active) {
            if (_pressed != active) setState(() => _pressed = active);
          },
          child: widget.child,
        ),
      ),
    );
  }
}
