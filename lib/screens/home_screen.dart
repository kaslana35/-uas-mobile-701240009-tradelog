import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/trade_provider.dart';
import '../screens/summary_screen.dart';
import '../screens/trade_detail_screen.dart';
import '../screens/trade_form_screen.dart';
import '../widgets/trade_card.dart';

/// Beranda: daftar riwayat transaksi, pencarian, filter, dan state handling.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  static const String routeName = '/';

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<TradeProvider>().loadTrades();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('TradeLog'),
        actions: [
          IconButton(
            icon: const Icon(Icons.bar_chart),
            tooltip: 'Ringkasan performa',
            onPressed: () async {
              await Navigator.of(context).pushNamed(SummaryScreen.routeName);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          _SearchField(controller: _searchController),
          const _FilterBar(),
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
                  _ => _TradeList(provider: provider),
                };
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.of(context).pushNamed(TradeFormScreen.routeName);
        },
        tooltip: 'Tambah trade',
        child: const Icon(Icons.add),
      ),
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
  const _FilterBar();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TradeProvider>();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final filter in TradeStatusFilter.values)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(_statusFilterLabel(filter)),
                  selected: provider.statusFilter == filter,
                  onSelected: (_) => provider.setStatusFilter(filter),
                ),
              ),
            const VerticalDivider(width: 16),
            for (final filter in TradePositionFilter.values)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(_positionFilterLabel(filter)),
                  selected: provider.positionFilter == filter,
                  onSelected: (_) => provider.setPositionFilter(filter),
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _statusFilterLabel(TradeStatusFilter filter) => switch (filter) {
        TradeStatusFilter.all => 'Semua',
        TradeStatusFilter.profit => 'Profit',
        TradeStatusFilter.loss => 'Loss',
      };

  String _positionFilterLabel(TradePositionFilter filter) => switch (filter) {
        TradePositionFilter.all => 'Semua posisi',
        TradePositionFilter.buy => 'Buy',
        TradePositionFilter.sell => 'Sell',
      };
}

class _TradeList extends StatelessWidget {
  const _TradeList({required this.provider});

  final TradeProvider provider;

  @override
  Widget build(BuildContext context) {
    final trades = provider.filteredTrades;
    if (trades.isEmpty) {
      return const _EmptyView(message: 'Tidak ada trade yang cocok.');
    }

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 80),
      itemCount: trades.length,
      itemBuilder: (context, index) {
        final trade = trades[index];
        return TradeCard(
          trade: trade,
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
  const _EmptyView({this.message = 'Belum ada transaksi tercatat.'});

  final String message;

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
