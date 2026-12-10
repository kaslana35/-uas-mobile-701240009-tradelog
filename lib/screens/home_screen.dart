import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/trade_provider.dart';
import '../screens/trade_detail_screen.dart';
import '../widgets/trade_card.dart';

/// Beranda: daftar riwayat transaksi, pencarian, filter, dan state handling.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearAllFilters() {
    _searchController.clear();
    context.read<TradeProvider>().clearFilters();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _SearchField(controller: _searchController),
        _FilterBar(onClearAll: _clearAllFilters),
        Expanded(
          child: Consumer<TradeProvider>(
            builder: (context, provider, _) {
              return switch (provider.status) {
                TradeStatus.loading => const Center(
                    child: CircularProgressIndicator(),
                  ),
                TradeStatus.error => _ErrorView(
                    message: provider.errorMessage ?? 'Terjadi kesalahan.',
                    onRetry: provider.loadTrades,
                  ),
                TradeStatus.empty => const _EmptyView(),
                _ => _TradeList(
                    provider: provider,
                    onReset: _clearAllFilters,
                  ),
              };
            },
          ),
        ),
      ],
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          hintText: 'Cari pair, misal XAUUSD',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (context, value, _) {
              if (value.text.isEmpty) return const SizedBox.shrink();
              return IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () {
                  controller.clear();
                  context.read<TradeProvider>().setSearch('');
                },
              );
            },
          ),
          border: const OutlineInputBorder(),
        ),
        onChanged: (value) => context.read<TradeProvider>().setSearch(value),
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({required this.onClearAll});

  final VoidCallback onClearAll;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TradeProvider>();

    final isAll = !provider.hasActiveFilters;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: const Text('Semua'),
                selected: isAll,
                onSelected: (_) => onClearAll(),
              ),
            ),
            const SizedBox(width: 4),
            _FilterChip(
              label: 'Profit',
              selected: provider.statusFilter == TradeStatusFilter.profit,
              onSelected: () =>
                  provider.setStatusFilter(TradeStatusFilter.profit),
            ),
            _FilterChip(
              label: 'Loss',
              selected: provider.statusFilter == TradeStatusFilter.loss,
              onSelected: () =>
                  provider.setStatusFilter(TradeStatusFilter.loss),
            ),
            const SizedBox(width: 4),
            _FilterChip(
              label: 'Buy',
              selected: provider.positionFilter == TradePositionFilter.buy,
              onSelected: () =>
                  provider.setPositionFilter(TradePositionFilter.buy),
            ),
            _FilterChip(
              label: 'Sell',
              selected: provider.positionFilter == TradePositionFilter.sell,
              onSelected: () =>
                  provider.setPositionFilter(TradePositionFilter.sell),
            ),
            const SizedBox(width: 4),
            _FilterChip(
              label: 'TP',
              selected: provider.resultFilter == TradeResultFilter.tp,
              onSelected: () =>
                  provider.setResultFilter(TradeResultFilter.tp),
            ),
            _FilterChip(
              label: 'SL',
              selected: provider.resultFilter == TradeResultFilter.sl,
              onSelected: () =>
                  provider.setResultFilter(TradeResultFilter.sl),
            ),
            _FilterChip(
              label: 'BE',
              selected: provider.resultFilter == TradeResultFilter.be,
              onSelected: () =>
                  provider.setResultFilter(TradeResultFilter.be),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onSelected(),
      ),
    );
  }
}

class _TradeList extends StatelessWidget {
  const _TradeList({required this.provider, required this.onReset});

  final TradeProvider provider;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final trades = provider.filteredTrades;
    if (trades.isEmpty) {
      return _EmptyView(
        message: 'Tidak ada trade yang cocok dengan filter.',
        actionLabel: provider.hasActiveFilters ? 'Reset filter' : null,
        onAction: provider.hasActiveFilters ? onReset : null,
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 16),
      itemCount: trades.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Text(
              '${trades.length} trade ditampilkan',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          );
        }
        final trade = trades[index - 1];
        return TradeCard(
          trade: trade,
          balance: provider.balanceByTradeId[trade.id],
          onTap: () async {
            await Navigator.of(context).pushNamed(
              TradeDetailScreen.routeName,
              arguments: trade,
            );
          },
        );
      },
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView({
    this.message = 'Belum ada transaksi tercatat.',
    this.actionLabel,
    this.onAction,
  });

  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.receipt_long_outlined,
              size: 64,
              color: Theme.of(context).colorScheme.outline,
            ),
            const SizedBox(height: 16),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            if (actionLabel != null && onAction != null)
              TextButton.icon(
                onPressed: onAction,
                icon: const Icon(Icons.filter_alt_off),
                label: Text(actionLabel!),
              )
            else
              const Text(
                'Tekan tombol + untuk mencatat trade pertama.',
                textAlign: TextAlign.center,
              ),
          ],
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba lagi'),
            ),
          ],
        ),
      ),
    );
  }
}
