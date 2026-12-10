import '../models/trade_entry.dart';

/// Ringkasan performa yang dihitung murni dari daftar transaksi.
class TradeStats {
  final int totalTrades;
  final int wins;
  final int losses;
  final double totalPnl;

  const TradeStats({
    required this.totalTrades,
    required this.wins,
    required this.losses,
    required this.totalPnl,
  });

  factory TradeStats.from(List<TradeEntry> trades) {
    var wins = 0;
    var losses = 0;
    var totalPnl = 0.0;

    for (final trade in trades) {
      if (trade.isWin) wins++;
      if (trade.isLoss) losses++;
      totalPnl += trade.pnl;
    }

    return TradeStats(
      totalTrades: trades.length,
      wins: wins,
      losses: losses,
      totalPnl: totalPnl,
    );
  }

  /// Persentase transaksi profit dari seluruh transaksi (0 saat kosong).
  double get winRate =>
      totalTrades == 0 ? 0 : (wins / totalTrades) * 100;

  int get breakEven => totalTrades - wins - losses;

  /// Saldo akhir = modal awal + akumulasi profit/loss.
  double balanceWith(double initialCapital) => initialCapital + totalPnl;
}
