import 'package:flutter_test/flutter_test.dart';
import 'package:tradelog/models/trade_entry.dart';
import 'package:tradelog/utils/trade_filter.dart';

TradeEntry _trade({
  int id = 1,
  String pair = 'XAUUSD',
  String position = 'Buy',
  double pnl = 0,
  String result = '',
}) {
  return TradeEntry(
    id: id,
    pair: pair,
    position: position,
    entryPrice: 100,
    stopLoss: 90,
    takeProfit: 110,
    lotSize: 1,
    pnl: pnl,
    tradeDate: '2026-12-11T09:00:00.000',
    result: result,
  );
}

void main() {
  group('TradeFilter', () {
    final trades = [
      _trade(id: 1, pair: 'XAUUSD', position: 'Buy', pnl: 200, result: 'TP'),
      _trade(id: 2, pair: 'BTCUSDT', position: 'Sell', pnl: -120, result: 'SL'),
      _trade(id: 3, pair: 'EURUSD', position: 'Buy', pnl: 0, result: 'BE'),
      _trade(id: 4, pair: 'XAUUSD', position: 'Sell', pnl: 50, result: ''),
    ];

    test('Semua mengembalikan seluruh trade', () {
      final result = TradeFilter.apply(trades, query: '');
      expect(result.map((t) => t.id), [1, 2, 3, 4]);
    });

    test('filter Profit hanya menampilkan pnl positif', () {
      final result = TradeFilter.apply(
        trades,
        query: '',
        status: TradeStatusFilter.profit,
      );
      expect(result.map((t) => t.id), [1, 4]);
    });

    test('filter Loss hanya menampilkan pnl negatif', () {
      final result = TradeFilter.apply(
        trades,
        query: '',
        status: TradeStatusFilter.loss,
      );
      expect(result.map((t) => t.id), [2]);
    });

    test('filter Buy dan Sell bekerja', () {
      final buy = TradeFilter.apply(
        trades,
        query: '',
        position: TradePositionFilter.buy,
      );
      final sell = TradeFilter.apply(
        trades,
        query: '',
        position: TradePositionFilter.sell,
      );
      expect(buy.map((t) => t.id), [1, 3]);
      expect(sell.map((t) => t.id), [2, 4]);
    });

    test('filter TP/SL/BE berdasarkan hasil trade', () {
      expect(
        TradeFilter.apply(trades, query: '', result: TradeResultFilter.tp)
            .map((t) => t.id),
        [1],
      );
      expect(
        TradeFilter.apply(trades, query: '', result: TradeResultFilter.sl)
            .map((t) => t.id),
        [2],
      );
      expect(
        TradeFilter.apply(trades, query: '', result: TradeResultFilter.be)
            .map((t) => t.id),
        [3],
      );
    });

    test('kombinasi filter memakai AND', () {
      final result = TradeFilter.apply(
        trades,
        query: '',
        status: TradeStatusFilter.profit,
        position: TradePositionFilter.buy,
      );
      expect(result.map((t) => t.id), [1]);
    });

    test('search dipadukan dengan filter', () {
      final result = TradeFilter.apply(
        trades,
        query: 'xau',
        position: TradePositionFilter.sell,
      );
      expect(result.map((t) => t.id), [4]);
    });

    test('query kosong setelah trim tidak memfilter', () {
      final result = TradeFilter.apply(trades, query: '   ');
      expect(result.length, 4);
    });

    test('break-even pnl 0 tanpa result tetap terdeteksi BE', () {
      final result = TradeFilter.apply(
        [_trade(id: 9, pnl: 0, result: '')],
        query: '',
        result: TradeResultFilter.be,
      );
      expect(result.map((t) => t.id), [9]);
    });
  });

  group('TradeEntry result', () {
    test('fromMap lama tanpa kolom result tetap aman', () {
      final entry = TradeEntry.fromMap({
        'id': 1,
        'pair': 'XAUUSD',
        'position': 'Buy',
        'entry_price': 100.0,
        'stop_loss': 90.0,
        'take_profit': 110.0,
        'lot_size': 1.0,
        'pnl': 10.0,
        'trade_date': '2026-12-11T09:00:00.000',
        'notes': '',
      });

      expect(entry.result, '');
      expect(entry.isTp, isFalse);
      expect(entry.isSl, isFalse);
      expect(entry.isBe, isFalse);
      expect(entry.resultLabel, 'Manual');
    });

    test('toMap menyertakan result', () {
      final map = _trade(result: 'TP').toMap();
      expect(map['result'], 'TP');
    });
  });
}
