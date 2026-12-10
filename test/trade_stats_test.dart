import 'package:flutter_test/flutter_test.dart';
import 'package:tradelog/models/trade_entry.dart';
import 'package:tradelog/utils/trade_stats.dart';

TradeEntry _trade(double pnl) => TradeEntry(
      pair: 'XAUUSD',
      position: 'Buy',
      entryPrice: 1800,
      stopLoss: 1790,
      takeProfit: 1820,
      lotSize: 0.1,
      pnl: pnl,
      tradeDate: '2026-12-10T09:00:00.000',
    );

void main() {
  group('TradeStats', () {
    test('menghitung total trade, win rate, dan total PnL', () {
      final stats = TradeStats.from([
        _trade(100),
        _trade(-40),
        _trade(25),
        _trade(0),
      ]);

      expect(stats.totalTrades, 4);
      expect(stats.wins, 2);
      expect(stats.losses, 1);
      expect(stats.breakEven, 1);
      expect(stats.winRate, closeTo(50.0, 0.001));
      expect(stats.totalPnl, closeTo(85.0, 0.001));
    });

    test('saldo akhir = modal awal + total PnL', () {
      final stats = TradeStats.from([_trade(100), _trade(-40)]);

      expect(stats.balanceWith(1000), closeTo(1060.0, 0.001));
    });

    test('win rate nol dan total PnL nol untuk daftar kosong', () {
      final stats = TradeStats.from(const []);

      expect(stats.totalTrades, 0);
      expect(stats.winRate, 0);
      expect(stats.totalPnl, 0);
    });
  });
}
