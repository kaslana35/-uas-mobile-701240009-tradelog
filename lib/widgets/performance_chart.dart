import 'package:material_ui/material_ui.dart';

/// Grafik batang sederhana untuk membandingkan transaksi Win dan Loss.
class PerformanceChart extends StatelessWidget {
  const PerformanceChart({
    super.key,
    required this.wins,
    required this.losses,
  });

  final int wins;
  final int losses;

  @override
  Widget build(BuildContext context) {
    final max = wins > losses ? wins : losses;
    const maxBarHeight = 128.0;

    double barHeight(int value) =>
        max == 0 ? 2 : (value / max) * maxBarHeight;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Perbandingan Win vs Loss',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 24),
            const SizedBox(height: 4),
            SizedBox(
              height: 180,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Bar(
                    label: 'Win',
                    value: wins,
                    height: barHeight(wins),
                    color: Colors.green.shade600,
                  ),
                  _Bar(
                    label: 'Loss',
                    value: losses,
                    height: barHeight(losses),
                    color: Colors.red.shade600,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({
    required this.label,
    required this.value,
    required this.height,
    required this.color,
  });

  final String label;
  final int value;
  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.max,
      children: [
        Text('$value', style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Expanded(
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              width: 56,
              height: height,
              decoration: BoxDecoration(
                color: color,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(8)),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(label),
      ],
    );
  }
}
