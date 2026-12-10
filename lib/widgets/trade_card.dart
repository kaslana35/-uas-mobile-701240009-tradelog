import 'package:material_ui/material_ui.dart';

import '../models/trade_entry.dart';

/// Kartu ringkas untuk satu item transaksi pada daftar riwayat.
class TradeCard extends StatelessWidget {
  const TradeCard({
    super.key,
    required this.trade,
    required this.onTap,
    this.balance,
  });

  final TradeEntry trade;
  final VoidCallback onTap;
  final double? balance;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final pnlColor = trade.isWin
        ? Colors.green.shade700
        : trade.isLoss
            ? Colors.red.shade700
            : Colors.grey.shade700;
    final statusLabel = trade.result.isEmpty
        ? (trade.isWin ? 'Profit' : trade.isLoss ? 'Loss' : 'Break even')
        : trade.resultShortLabel;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: trade.isBuy ? colors.primaryContainer : colors.tertiaryContainer,
          child: Icon(
            trade.isBuy ? Icons.trending_up : Icons.trending_down,
            color: trade.isBuy ? colors.onPrimaryContainer : colors.onTertiaryContainer,
          ),
        ),
        title: Text(
          trade.pair,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          '${trade.position} • ${trade.formattedDate} • ${trade.lotSize} lot',
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${trade.pnl >= 0 ? '+' : ''}${trade.pnl.toStringAsFixed(2)}',
              style: TextStyle(color: pnlColor, fontWeight: FontWeight.bold),
            ),
            Text(
              statusLabel,
              style: TextStyle(color: pnlColor, fontSize: 12),
            ),
            if (balance != null)
              Text(
                'Saldo ${balance!.toStringAsFixed(2)}',
                style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
              ),
          ],
        ),
      ),
    );
  }
}
