import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/trade_entry.dart';
import '../providers/trade_provider.dart';
import '../screens/trade_form_screen.dart';

/// Rincian satu transaksi, dengan aksi Edit dan Hapus (konfirmasi).
class TradeDetailScreen extends StatelessWidget {
  const TradeDetailScreen({super.key, required this.trade});

  static const String routeName = '/trade-detail';

  final TradeEntry trade;

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus trade?'),
        content: Text(
          'Transaksi ${trade.pair} akan dihapus permanen. Tindakan ini tidak dapat dibatalkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;
    final provider = context.read<TradeProvider>();
    final success = await provider.deleteTrade(trade.id!);
    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(success
            ? 'Trade berhasil dihapus.'
            : (provider.errorMessage ?? 'Gagal menghapus trade.')),
      ),
    );
    if (success) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TradeProvider>();
    final colors = Theme.of(context).colorScheme;
    final pnlColor = trade.isWin ? Colors.green.shade700 : Colors.red.shade700;
    final balance = provider.balanceByTradeId[trade.id];

    return Scaffold(
      appBar: AppBar(
        title: Text('Detail ${trade.pair}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: 'Edit trade',
            onPressed: () async {
              final saved = await Navigator.of(context).pushNamed(
                TradeFormScreen.routeName,
                arguments: trade,
              );
              if (saved == true && context.mounted) {
                Navigator.of(context).pop();
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              color: trade.isWin
                  ? colors.primaryContainer
                  : colors.errorContainer,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Text(
                      trade.position,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${trade.pnl >= 0 ? '+' : ''}${trade.pnl.toStringAsFixed(2)}',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            color: pnlColor,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    Text(
                      trade.isWin ? 'Profit' : trade.isLoss ? 'Loss' : 'Break even',
                      style: TextStyle(color: pnlColor),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Hasil: ${trade.resultLabel}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            _InfoRow(label: 'Pair / Aset', value: trade.pair),
            _InfoRow(label: 'Posisi', value: trade.position),
            _InfoRow(
              label: 'Harga Entry',
              value: trade.entryPrice.toStringAsFixed(2),
            ),
            _InfoRow(
              label: 'Stop Loss',
              value: trade.stopLoss.toStringAsFixed(2),
            ),
            _InfoRow(
              label: 'Take Profit',
              value: trade.takeProfit.toStringAsFixed(2),
            ),
            _InfoRow(label: 'Lot Size', value: trade.lotSize.toString()),
            _InfoRow(label: 'Tanggal', value: trade.formattedDate),
            _InfoRow(label: 'Hasil Trade', value: trade.resultLabel),
            if (balance != null)
              _InfoRow(
                label: 'Saldo Setelah Trade',
                value: balance.toStringAsFixed(2),
              ),
            const SizedBox(height: 16),
            Text(
              'Catatan Evaluasi',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colors.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                trade.notes.isEmpty ? 'Tidak ada catatan.' : trade.notes,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.tonalIcon(
              onPressed: () async {
                final saved = await Navigator.of(context).pushNamed(
                  TradeFormScreen.routeName,
                  arguments: trade,
                );
                if (saved == true && context.mounted) {
                  Navigator.of(context).pop();
                }
              },
              icon: const Icon(Icons.edit),
              label: const Text('Edit Trade'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => _confirmDelete(context),
              icon: const Icon(Icons.delete, color: Colors.red),
              label: const Text(
                'Hapus Trade',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
