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

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _navIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _refreshAllData();
    });
  }

  Future<void> _refreshAllData() async {
    final productProvider = context.read<ProductProvider>();
    final posProvider = context.read<PosProvider>();
    await Future.wait([
      productProvider.loadProducts(),
      posProvider.loadTransactions(),
    ]);
  }

  void _showComingSoon(String featureName) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Modul "$featureName" akan kita hubungkan di langkah berikutnya.',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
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
            const ChipiLogoBadge(size: 36),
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
            tooltip: 'Refresh Data',
            onPressed: _refreshAllData,
            icon: const Icon(Icons.refresh_rounded),
          ),
          IconButton(
            tooltip: 'Logout',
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
              setState(() => _navIndex = 0);
              _showComingSoon('Riwayat Transaksi');
            case 4:
              setState(() => _navIndex = 0);
              _showComingSoon('Laporan Penjualan');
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
        title: 'Gagal Memuat Dashboard',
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
            ),
            _MetricCard(
              title: 'Total Stok',
              value: '${products.totalStock}',
              color: ChipiColors.butterYellow,
              icon: Icons.inventory_2_rounded,
            ),
            _MetricCard(
              title: 'Total Transaksi',
              value: '${pos.totalTransactions}',
              color: ChipiColors.lavenderSoft,
              icon: Icons.receipt_rounded,
            ),
            _MetricCard(
              title: 'Total Pendapatan',
              value: formatRupiah(pos.totalRevenue),
              color: ChipiColors.peachSoft,
              icon: Icons.payments_rounded,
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
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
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
                trailing: ChipiPillTag(
                  label: '${item.value} terjual',
                  bgColor: ChipiColors.butterYellow,
                ),
              ),
            );
          }),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String title;
  final String value;
  final Color color;
  final IconData icon;

  const _MetricCard({
    required this.title,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: color,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, color: ChipiColors.chocoText, size: 22),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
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
                  title,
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
    );
  }
}
