import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/trade_provider.dart';
import '../utils/trade_stats.dart';
import '../widgets/performance_chart.dart';

/// Ringkasan performa: total transaksi, win rate, total PnL, dan grafik.
class SummaryScreen extends StatelessWidget {
  const SummaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<TradeProvider>(
      builder: (context, provider, _) {
        return switch (provider.status) {
          TradeStatus.loading => const Center(
              child: CircularProgressIndicator(),
            ),
          TradeStatus.error => Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, size: 64, color: Colors.red),
                    const SizedBox(height: 16),
                    Text(
                      provider.errorMessage ?? 'Terjadi kesalahan.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: provider.loadTrades,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Coba lagi'),
                    ),
                  ],
                ),
              ),
            ),
          TradeStatus.empty => _EmptySummary(
              initialCapital: provider.initialCapital,
              balance: provider.balance,
              onEditCapital: () => _showCapitalDialog(context, provider),
            ),
          _ => _SummaryContent(
              stats: provider.stats,
              initialCapital: provider.initialCapital,
              balance: provider.balance,
              onEditCapital: () => _showCapitalDialog(context, provider),
            ),
        };
      },
    );
  }

  Future<void> _showCapitalDialog(
    BuildContext context,
    TradeProvider provider,
  ) async {
    final controller = TextEditingController(
      text: provider.initialCapital.toStringAsFixed(2),
    );
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Modal Awal'),
        content: TextField(
          controller: controller,
          autofocus: false,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            labelText: 'Nominal modal awal',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    if (saved != true || !context.mounted) return;
    final value = double.tryParse(controller.text.replaceAll(',', '.'));
    if (value == null || value < 0) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Modal awal harus angka non-negatif.')),
        );
      }
      return;
    }

    final success = await provider.setInitialCapital(value);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(success
            ? 'Modal awal disimpan.'
            : (provider.errorMessage ?? 'Gagal menyimpan modal awal.')),
      ),
    );
  }
}

class _EmptySummary extends StatelessWidget {
  const _EmptySummary({
    required this.initialCapital,
    required this.balance,
    required this.onEditCapital,
  });

  final double initialCapital;
  final double balance;
  final VoidCallback onEditCapital;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.bar_chart_rounded,
              size: 64,
              color: Theme.of(context).colorScheme.outline,
            ),
            const SizedBox(height: 16),
            const Text(
              'Belum ada transaksi',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Modal awal ${initialCapital.toStringAsFixed(2)} • Saldo ${balance.toStringAsFixed(2)}',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'Catat trade di tab Beranda untuk melihat ringkasan performa.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: onEditCapital,
              icon: const Icon(Icons.savings_outlined),
              label: const Text('Atur Modal Awal'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryContent extends StatelessWidget {
  const _SummaryContent({
    required this.stats,
    required this.initialCapital,
    required this.balance,
    required this.onEditCapital,
  });

  final TradeStats stats;
  final double initialCapital;
  final double balance;
  final VoidCallback onEditCapital;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final pnlColor =
        stats.totalPnl >= 0 ? Colors.green.shade700 : Colors.red.shade700;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  label: 'Total Trade',
                  value: '${stats.totalTrades}',
                  icon: Icons.receipt_long,
                  color: colors.primary,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _StatCard(
                  label: 'Win Rate',
                  value: '${stats.winRate.toStringAsFixed(1)}%',
                  icon: Icons.emoji_events,
                  color: colors.tertiary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _StatCard(
            label: 'Total Profit / Loss',
            value: '${stats.totalPnl >= 0 ? '+' : ''}${stats.totalPnl.toStringAsFixed(2)}',
            icon: Icons.account_balance_wallet,
            color: pnlColor,
          ),
          const SizedBox(height: 8),
          _StatCard(
            label: 'Saldo Akhir',
            value: '${balance >= 0 ? '+' : ''}${balance.toStringAsFixed(2)}',
            icon: Icons.account_balance,
            color: balance >= 0 ? Colors.green.shade700 : Colors.red.shade700,
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.savings_outlined),
              title: const Text('Modal Awal'),
              subtitle: Text(initialCapital.toStringAsFixed(2)),
              trailing: IconButton(
                icon: const Icon(Icons.edit),
                tooltip: 'Ubah modal awal',
                onPressed: onEditCapital,
              ),
            ),
          ),
          const SizedBox(height: 16),
          PerformanceChart(wins: stats.wins, losses: stats.losses),
          const SizedBox(height: 8),
          Text(
            '${stats.wins} profit • ${stats.losses} loss • ${stats.breakEven} break even',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 8),
            Text(label, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 4),
            Text(
              value,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
