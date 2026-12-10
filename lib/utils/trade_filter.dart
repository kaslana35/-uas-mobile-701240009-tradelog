import '../models/trade_entry.dart';

enum TradeStatusFilter { all, profit, loss }

enum TradePositionFilter { all, buy, sell }

enum TradeResultFilter { all, tp, sl, be }

/// Filter murni untuk daftar transaksi, mudah diuji tanpa database.
class TradeFilter {
  const TradeFilter._();

  static List<TradeEntry> apply(
    List<TradeEntry> trades, {
    required String query,
    TradeStatusFilter status = TradeStatusFilter.all,
    TradePositionFilter position = TradePositionFilter.all,
    TradeResultFilter result = TradeResultFilter.all,
  }) {
    final keyword = query.trim().toLowerCase();

    return trades.where((trade) {
      final matchQuery =
          keyword.isEmpty || trade.pair.toLowerCase().contains(keyword);

      final matchStatus = switch (status) {
        TradeStatusFilter.all => true,
        TradeStatusFilter.profit => trade.isWin,
        TradeStatusFilter.loss => trade.isLoss,
      };

      final matchPosition = switch (position) {
        TradePositionFilter.all => true,
        TradePositionFilter.buy => trade.isBuy,
        TradePositionFilter.sell => !trade.isBuy,
      };

      final matchResult = switch (result) {
        TradeResultFilter.all => true,
        TradeResultFilter.tp => trade.isTp,
        TradeResultFilter.sl => trade.isSl,
        TradeResultFilter.be => trade.isBe,
      };

      return matchQuery && matchStatus && matchPosition && matchResult;
    }).toList();
  }
}
