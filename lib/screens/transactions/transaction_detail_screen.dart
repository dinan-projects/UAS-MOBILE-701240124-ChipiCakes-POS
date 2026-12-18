import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/transaction_model.dart';
import '../../theme/app_theme.dart';
import '../../widgets/chipi_components.dart';

class TransactionDetailScreen extends StatelessWidget {
  final TransactionRecord transaction;

  const TransactionDetailScreen({super.key, required this.transaction});

  String _formatDate(String iso) {
    final dt = DateTime.tryParse(iso);
    if (dt == null) return iso;
    return DateFormat('dd MMM yyyy, HH:mm', 'id_ID').format(dt);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Transaksi')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      ChipiPillTag(
                        label: transaction.paymentLabel,
                        bgColor: ChipiColors.lavenderSoft,
                      ),
                      const ChipiPillTag(
                        label: 'LUNAS',
                        bgColor: ChipiColors.butterYellow,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    transaction.transactionCode,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: ChipiColors.chocoText,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${_formatDate(transaction.createdAt)} • ${transaction.cashierName}',
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: ChipiColors.mutedText,
                    ),
                  ),
                  if (transaction.referenceNote != null &&
                      transaction.referenceNote!.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Catatan/Ref: ${transaction.referenceNote}',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: ChipiColors.chocoText,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  const Divider(height: 24),
                  const Text(
                    'Daftar Item',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: ChipiColors.chocoText,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...transaction.items.map(
                    (item) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.productName,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: ChipiColors.chocoText,
                                  ),
                                ),
                                Text(
                                  '${item.quantity} x ${formatRupiah(item.unitPrice)}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: ChipiColors.mutedText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            formatRupiah(item.subtotal),
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: ChipiColors.chocoText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Divider(height: 24),
                  _SummaryRow(
                    label: 'Total Bayar',
                    value: formatRupiah(transaction.totalAmount),
                    isBold: true,
                  ),
                  _SummaryRow(
                    label: 'Uang Diterima',
                    value: formatRupiah(transaction.paidAmount),
                  ),
                  _SummaryRow(
                    label: 'Kembalian',
                    value: formatRupiah(transaction.changeAmount),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
            child: const Text('Kembali ke Dashboard'),
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isBold;

  const _SummaryRow({
    required this.label,
    required this.value,
    this.isBold = false,
  });

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontSize: isBold ? 16 : 14,
      fontWeight: isBold ? FontWeight.w800 : FontWeight.w600,
      color: isBold ? ChipiColors.pinkPrimary : ChipiColors.chocoText,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          Text(value, style: style),
        ],
      ),
    );
  }
}
