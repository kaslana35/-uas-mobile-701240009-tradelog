/// Satu catatan transaksi trading pada jurnal TradeLog.
class TradeEntry {
  final int? id;
  final String pair;
  final String position;
  final double entryPrice;
  final double stopLoss;
  final double takeProfit;
  final double lotSize;
  final double pnl;
  final String tradeDate;
  final String notes;

  /// Hasil trade: 'TP', 'SL', 'BE', atau '' (manual/tidak ditandai).
  final String result;

  const TradeEntry({
    this.id,
    required this.pair,
    required this.position,
    required this.entryPrice,
    required this.stopLoss,
    required this.takeProfit,
    required this.lotSize,
    required this.pnl,
    required this.tradeDate,
    this.notes = '',
    this.result = '',
  });

  bool get isWin => pnl > 0;
  bool get isLoss => pnl < 0;
  bool get isBuy => position == 'Buy';
  bool get isTp => result == 'TP';
  bool get isSl => result == 'SL';
  bool get isBe => result == 'BE' || (result.isEmpty && pnl == 0);

  /// Label hasil yang ramah untuk ditampilkan.
  String get resultLabel => switch (result) {
        'TP' => 'Take Profit',
        'SL' => 'Stop Loss',
        'BE' => 'Break Even',
        _ => 'Manual',
      };

  /// Label singkat untuk chip/badge.
  String get resultShortLabel => switch (result) {
        'TP' => 'TP',
        'SL' => 'SL',
        'BE' => 'BE',
        _ => 'Manual',
      };

  DateTime get dateTime => DateTime.parse(tradeDate);

  String get formattedDate {
    final d = dateTime.toLocal();
    final day = d.day.toString().padLeft(2, '0');
    final month = d.month.toString().padLeft(2, '0');
    return '$day/$month/${d.year}';
  }

  factory TradeEntry.fromMap(Map<String, dynamic> map) {
    return TradeEntry(
      id: map['id'] as int?,
      pair: map['pair'] as String,
      position: map['position'] as String,
      entryPrice: (map['entry_price'] as num).toDouble(),
      stopLoss: (map['stop_loss'] as num).toDouble(),
      takeProfit: (map['take_profit'] as num).toDouble(),
      lotSize: (map['lot_size'] as num).toDouble(),
      pnl: (map['pnl'] as num).toDouble(),
      tradeDate: map['trade_date'] as String,
      notes: (map['notes'] as String?) ?? '',
      result: (map['result'] as String?) ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'pair': pair,
      'position': position,
      'entry_price': entryPrice,
      'stop_loss': stopLoss,
      'take_profit': takeProfit,
      'lot_size': lotSize,
      'pnl': pnl,
      'trade_date': tradeDate,
      'notes': notes,
      'result': result,
    };
  }

  TradeEntry copyWith({
    int? id,
    String? pair,
    String? position,
    double? entryPrice,
    double? stopLoss,
    double? takeProfit,
    double? lotSize,
    double? pnl,
    String? tradeDate,
    String? notes,
    String? result,
  }) {
    return TradeEntry(
      id: id ?? this.id,
      pair: pair ?? this.pair,
      position: position ?? this.position,
      entryPrice: entryPrice ?? this.entryPrice,
      stopLoss: stopLoss ?? this.stopLoss,
      takeProfit: takeProfit ?? this.takeProfit,
      lotSize: lotSize ?? this.lotSize,
      pnl: pnl ?? this.pnl,
      tradeDate: tradeDate ?? this.tradeDate,
      notes: notes ?? this.notes,
      result: result ?? this.result,
    );
  }
}
