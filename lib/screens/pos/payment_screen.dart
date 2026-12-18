import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../providers/pos_provider.dart';
import '../../providers/product_provider.dart';
import '../../theme/app_theme.dart';
import '../transactions/transaction_detail_screen.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  String _paymentMethod = 'tunai'; // 'tunai', 'transfer_bank', 'qris'
  String _selectedBank = 'BCA';
  bool _qrisConfirmed = false;

  final _cashController = TextEditingController();
  final _refController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  static const _banks = {
    'BCA': '1234-5678-90 a.n. ChipiCakes POS',
    'Mandiri': '9001-2345-6789 a.n. ChipiCakes POS',
    'BRI': '0021-01-098765-53-1 a.n. ChipiCakes POS',
  };

  @override
  void dispose() {
    _cashController.dispose();
    _refController.dispose();
    super.dispose();
  }

  int _parseCash() {
    final cleaned = _cashController.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (cleaned.isEmpty) return 0;
    return int.tryParse(cleaned) ?? 0;
  }

  void _setQuickCash(int amount) {
    _cashController.text = amount.toString();
    setState(() {});
  }

  Future<void> _submitPayment(int totalAmount) async {
    if (_paymentMethod == 'tunai') {
      if (!_formKey.currentState!.validate()) return;
      final paid = _parseCash();
      if (paid < totalAmount) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Nominal uang pelanggan kurang dari total bayar.'),
            backgroundColor: ChipiColors.coralDanger,
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }
    } else if (_paymentMethod == 'qris' && !_qrisConfirmed) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Centang konfirmasi pembayaran QRIS terlebih dahulu.'),
          backgroundColor: ChipiColors.coralDanger,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final cashierName = context.read<AuthProvider>().cashierName;
    final pos = context.read<PosProvider>();
    final paidAmount = _paymentMethod == 'tunai' ? _parseCash() : totalAmount;

    final tx = await pos.checkout(
      cashierName: cashierName,
      paymentMethod: _paymentMethod,
      bankName: _paymentMethod == 'transfer_bank' ? _selectedBank : null,
      referenceNote: _refController.text,
      paidAmount: paidAmount,
    );

    if (!mounted) return;

    if (tx != null) {
      await context.read<ProductProvider>().loadProducts();
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Transaksi ${tx.transactionCode} berhasil dicatat!'),
          behavior: SnackBarBehavior.floating,
        ),
      );

      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => TransactionDetailScreen(transaction: tx),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(pos.errorMessage ?? 'Gagal memproses transaksi.'),
          backgroundColor: ChipiColors.coralDanger,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final pos = context.watch<PosProvider>();
    final totalAmount = pos.cartSubtotal;
    final paidCash = _parseCash();
    final changeAmount = paidCash > totalAmount ? paidCash - totalAmount : 0;

    return Scaffold(
      appBar: AppBar(title: const Text('Pembayaran')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              color: ChipiColors.pinkSoft,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Total Tagihan',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      formatRupiah(totalAmount),
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: ChipiColors.chocoText,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Pilih Metode Pembayaran',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(
                  value: 'tunai',
                  label: Text('Tunai'),
                  icon: Icon(Icons.payments_outlined),
                ),
                ButtonSegment(
                  value: 'transfer_bank',
                  label: Text('Bank'),
                  icon: Icon(Icons.account_balance_outlined),
                ),
                ButtonSegment(
                  value: 'qris',
                  label: Text('QRIS'),
                  icon: Icon(Icons.qr_code_2_rounded),
                ),
              ],
              selected: {_paymentMethod},
              onSelectionChanged: (set) {
                setState(() => _paymentMethod = set.first);
              },
            ),
            const SizedBox(height: 16),
            if (_paymentMethod == 'tunai')
              _buildCashSection(totalAmount, changeAmount),
            if (_paymentMethod == 'transfer_bank') _buildBankSection(),
            if (_paymentMethod == 'qris') _buildQrisSection(totalAmount),
            const SizedBox(height: 22),
            ElevatedButton(
              onPressed: pos.isSubmitting || totalAmount == 0
                  ? null
                  : () => _submitPayment(totalAmount),
              child: pos.isSubmitting
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Selesaikan Transaksi'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCashSection(int totalAmount, int changeAmount) {
    final quickValues = <int>{
      totalAmount,
      if (totalAmount > 0) ((totalAmount / 50000).ceil() * 50000),
      if (totalAmount > 0) ((totalAmount / 100000).ceil() * 100000),
    }.toList()..sort();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFormField(
              controller: _cashController,
              keyboardType: TextInputType.number,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'Nominal Uang Pelanggan (Rp)',
                hintText: 'Contoh: 100000',
                prefixIcon: Icon(Icons.attach_money_rounded),
              ),
              validator: (val) {
                final parsed = int.tryParse(
                  (val ?? '').replaceAll(RegExp(r'[^0-9]'), ''),
                );
                if (parsed == null || parsed <= 0) {
                  return 'Masukkan nominal uang pelanggan';
                }
                if (parsed < totalAmount) {
                  return 'Uang pelanggan kurang dari total bayar';
                }
                return null;
              },
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: quickValues
                  .map(
                    (amt) => ActionChip(
                      label: Text(formatRupiah(amt)),
                      backgroundColor: ChipiColors.butterYellow,
                      onPressed: () => _setQuickCash(amt),
                    ),
                  )
                  .toList(),
            ),
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Kembalian',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
                Text(
                  formatRupiah(changeAmount),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: ChipiColors.mintSuccess,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBankSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DropdownButtonFormField<String>(
              initialValue: _selectedBank,
              decoration: const InputDecoration(
                labelText: 'Pilih Bank Tujuan',
                prefixIcon: Icon(Icons.account_balance_rounded),
              ),
              items: _banks.keys
                  .map((b) => DropdownMenuItem(value: b, child: Text(b)))
                  .toList(),
              onChanged: (val) {
                if (val != null) setState(() => _selectedBank = val);
              },
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: ChipiColors.lavenderSoft,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                'Rekening: ${_banks[_selectedBank]}',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: ChipiColors.chocoText,
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _refController,
              decoration: const InputDecoration(
                labelText: 'Catatan / No. Referensi (Opsional)',
                hintText: 'Contoh: TF-8821',
                prefixIcon: Icon(Icons.receipt_long_outlined),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQrisSection(int totalAmount) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            Container(
              width: 170,
              height: 170,
              decoration: BoxDecoration(
                color: ChipiColors.cream,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: ChipiColors.pinkPrimary, width: 2),
              ),
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.qr_code_2_rounded,
                    size: 112,
                    color: ChipiColors.chocoText,
                  ),
                  Text(
                    'CHIPICAKES QRIS',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Scan nominal ${formatRupiah(totalAmount)}',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            CheckboxListTile(
              value: _qrisConfirmed,
              contentPadding: EdgeInsets.zero,
              activeColor: ChipiColors.pinkPrimary,
              title: const Text(
                'Pembayaran QRIS telah diterima kasir',
                style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
              ),
              onChanged: (val) => setState(() => _qrisConfirmed = val ?? false),
            ),
            TextFormField(
              controller: _refController,
              decoration: const InputDecoration(
                labelText: 'Catatan / ID Ref QRIS (Opsional)',
                prefixIcon: Icon(Icons.tag_rounded),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
