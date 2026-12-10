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
          TradeStatus.empty => const _EmptySummary(),
          _ => _SummaryContent(stats: provider.stats),
        };
      },
    );
  }
}

class _EmptySummary extends StatelessWidget {
  const _EmptySummary();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.insights_outlined,
              size: 64,
              color: Theme.of(context).colorScheme.outline,
            ),
            const SizedBox(height: 16),
            const Text(
              'Belum ada transaksi',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'Catat trade di tab Beranda untuk melihat ringkasan performa.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryContent extends StatelessWidget {
  const _SummaryContent({required this.stats});

  final TradeStats stats;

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
