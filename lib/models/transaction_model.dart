class TransactionItemRecord {
  final int? id;
  final int? transactionId;
  final int productId;
  final String productName;
  final int unitPrice;
  final int quantity;
  final int subtotal;

  const TransactionItemRecord({
    this.id,
    this.transactionId,
    required this.productId,
    required this.productName,
    required this.unitPrice,
    required this.quantity,
    required this.subtotal,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      if (transactionId != null) 'transaction_id': transactionId,
      'product_id': productId,
      'product_name': productName,
      'unit_price': unitPrice,
      'quantity': quantity,
      'subtotal': subtotal,
    };
  }

  factory TransactionItemRecord.fromMap(Map<String, dynamic> map) {
    return TransactionItemRecord(
      id: map['id'] as int?,
      transactionId: map['transaction_id'] as int?,
      productId: (map['product_id'] as num?)?.toInt() ?? 0,
      productName: (map['product_name'] ?? '') as String,
      unitPrice: (map['unit_price'] as num?)?.toInt() ?? 0,
      quantity: (map['quantity'] as num?)?.toInt() ?? 0,
      subtotal: (map['subtotal'] as num?)?.toInt() ?? 0,
    );
  }
}

class TransactionRecord {
  final int? id;
  final String transactionCode;
  final String cashierName;
  final String paymentMethod; // 'tunai', 'transfer_bank', 'qris'
  final String? bankName;
  final String? referenceNote;
  final int totalAmount;
  final int paidAmount;
  final int changeAmount;
  final String createdAt;
  final List<TransactionItemRecord> items;

  const TransactionRecord({
    this.id,
    required this.transactionCode,
    required this.cashierName,
    required this.paymentMethod,
    this.bankName,
    this.referenceNote,
    required this.totalAmount,
    required this.paidAmount,
    required this.changeAmount,
    required this.createdAt,
    this.items = const [],
  });

  String get paymentLabel {
    switch (paymentMethod) {
      case 'transfer_bank':
        if (bankName != null && bankName!.isNotEmpty) {
          return 'Transfer Bank ($bankName)';
        }
        return 'Transfer Bank';
      case 'qris':
        return 'QRIS';
      case 'tunai':
      default:
        return 'Tunai';
    }
  }

  TransactionRecord copyWith({
    int? id,
    String? transactionCode,
    String? cashierName,
    String? paymentMethod,
    String? bankName,
    String? referenceNote,
    int? totalAmount,
    int? paidAmount,
    int? changeAmount,
    String? createdAt,
    List<TransactionItemRecord>? items,
  }) {
    return TransactionRecord(
      id: id ?? this.id,
      transactionCode: transactionCode ?? this.transactionCode,
      cashierName: cashierName ?? this.cashierName,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      bankName: bankName ?? this.bankName,
      referenceNote: referenceNote ?? this.referenceNote,
      totalAmount: totalAmount ?? this.totalAmount,
      paidAmount: paidAmount ?? this.paidAmount,
      changeAmount: changeAmount ?? this.changeAmount,
      createdAt: createdAt ?? this.createdAt,
      items: items ?? this.items,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'transaction_code': transactionCode,
      'cashier_name': cashierName,
      'payment_method': paymentMethod,
      'bank_name': bankName,
      'reference_note': referenceNote,
      'total_amount': totalAmount,
      'paid_amount': paidAmount,
      'change_amount': changeAmount,
      'created_at': createdAt,
    };
  }

  factory TransactionRecord.fromMap(
    Map<String, dynamic> map, {
    List<TransactionItemRecord> items = const [],
  }) {
    return TransactionRecord(
      id: map['id'] as int?,
      transactionCode: (map['transaction_code'] ?? '') as String,
      cashierName: (map['cashier_name'] ?? 'Kasir') as String,
      paymentMethod: (map['payment_method'] ?? 'tunai') as String,
      bankName: map['bank_name'] as String?,
      referenceNote: map['reference_note'] as String?,
      totalAmount: (map['total_amount'] as num?)?.toInt() ?? 0,
      paidAmount: (map['paid_amount'] as num?)?.toInt() ?? 0,
      changeAmount: (map['change_amount'] as num?)?.toInt() ?? 0,
      createdAt: (map['created_at'] ?? '') as String,
      items: items,
    );
  }
}
