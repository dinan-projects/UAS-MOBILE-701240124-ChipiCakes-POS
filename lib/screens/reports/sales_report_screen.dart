import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/pos_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/chipi_components.dart';

class SalesReportScreen extends StatefulWidget {
  const SalesReportScreen({super.key});

  @override
  State<SalesReportScreen> createState() => _SalesReportScreenState();
}

class _SalesReportScreenState extends State<SalesReportScreen> {
  String _period = 'harian'; // 'harian' atau 'bulanan'

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<PosProvider>().loadTransactions();
    });
  }

  @override
  Widget build(BuildContext context) {
    final pos = context.watch<PosProvider>();
    final paymentMap = pos.revenueByPaymentMethod;
    final topProducts = pos.topSellingProducts;

    final avgOrder = pos.totalTransactions == 0
        ? 0
        : (pos.totalRevenue / pos.totalTransactions).round();

    final summaryEntries =
        (_period == 'harian'
                ? pos.dailyRevenueSummary
                : pos.monthlyRevenueSummary)
            .entries
            .toList()
          ..sort((a, b) => b.key.compareTo(a.key));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Laporan Penjualan'),
        actions: [
          IconButton(
            tooltip: 'Muat Ulang',
            onPressed: () => context.read<PosProvider>().loadTransactions(),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: RefreshIndicator(
        color: ChipiColors.pinkPrimary,
        onRefresh: () => context.read<PosProvider>().loadTransactions(),
        child: ListView(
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
                    label: 'Total Pendapatan',
                    bgColor: Colors.white,
                    textColor: ChipiColors.chocoText,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    formatRupiah(pos.totalRevenue),
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${pos.totalTransactions} transaksi • Rata-rata ${formatRupiah(avgOrder)}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Metode Pembayaran',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  _PaymentRow(
                    label: 'Tunai',
                    amount: paymentMap['tunai'] ?? 0,
                    color: ChipiColors.butterYellow,
                    icon: Icons.payments_outlined,
                  ),
                  const Divider(height: 1),
                  _PaymentRow(
                    label: 'Transfer Bank',
                    amount: paymentMap['transfer_bank'] ?? 0,
                    color: ChipiColors.lavenderSoft,
                    icon: Icons.account_balance_outlined,
                  ),
                  const Divider(height: 1),
                  _PaymentRow(
                    label: 'QRIS',
                    amount: paymentMap['qris'] ?? 0,
                    color: ChipiColors.pinkSoft,
                    icon: Icons.qr_code_2_rounded,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Rekap Periode',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                ),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'harian', label: Text('Harian')),
                    ButtonSegment(value: 'bulanan', label: Text('Bulanan')),
                  ],
                  selected: {_period},
                  onSelectionChanged: (set) {
                    setState(() => _period = set.first);
                  },
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (summaryEntries.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'Belum ada data penjualan pada periode ini.',
                    style: TextStyle(color: ChipiColors.mutedText),
                  ),
                ),
              )
            else
              Card(
                child: Column(
                  children: summaryEntries
                      .map(
                        (e) => ListTile(
                          leading: const Icon(
                            Icons.calendar_today_rounded,
                            size: 18,
                            color: ChipiColors.pinkPrimary,
                          ),
                          title: Text(
                            e.key,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          trailing: Text(
                            formatRupiah(e.value),
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              color: ChipiColors.chocoText,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
            const SizedBox(height: 18),
            const Text(
              'Produk Terlaris',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            if (topProducts.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'Belum ada produk terjual.',
                    style: TextStyle(color: ChipiColors.mutedText),
                  ),
                ),
              )
            else
              ...topProducts.asMap().entries.map((entry) {
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: ChipiColors.peachSoft,
                      child: Text(
                        '#${entry.key + 1}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: ChipiColors.chocoText,
                        ),
                      ),
                    ),
                    title: Text(
                      entry.value.key,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    trailing: ChipiPillTag(
                      label: '${entry.value.value} terjual',
                      bgColor: ChipiColors.butterYellow,
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}

class _PaymentRow extends StatelessWidget {
  final String label;
  final int amount;
  final Color color;
  final IconData icon;

  const _PaymentRow({
    required this.label,
    required this.amount,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: color,
        child: Icon(icon, color: ChipiColors.chocoText, size: 20),
      ),
      title: Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
      trailing: Text(
        formatRupiah(amount),
        style: const TextStyle(
          fontWeight: FontWeight.w800,
          color: ChipiColors.chocoText,
        ),
      ),
    );
  }
}
