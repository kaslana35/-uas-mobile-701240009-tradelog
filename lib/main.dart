import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'providers/trade_provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const TradeLogApp());
}

class TradeLogApp extends StatelessWidget {
  const TradeLogApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => TradeProvider()..loadTrades()),
      ],
      child: MaterialApp(
        title: 'TradeLog',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0F766E)),
        ),
        home: const _BootstrapHome(),
      ),
    );
  }
}

class _BootstrapHome extends StatelessWidget {
  const _BootstrapHome();

  @override
  Widget build(BuildContext context) {
    final status = context.select<TradeProvider, TradeStatus>((p) => p.status);
    final provider = context.read<TradeProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('TradeLog')),
      body: switch (status) {
        TradeStatus.loading => const Center(child: CircularProgressIndicator()),
        TradeStatus.error => Center(
            child: Text(provider.errorMessage ?? 'Gagal memuat data.'),
          ),
        _ => const Center(child: Text('TradeLog — jurnal trading')),
      },
    );
  }
}
