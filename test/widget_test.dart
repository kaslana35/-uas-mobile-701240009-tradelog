import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:tradelog/main.dart';
import 'package:tradelog/providers/trade_provider.dart';
import 'package:tradelog/screens/trade_form_screen.dart';
import 'package:tradelog/widgets/performance_chart.dart';

void main() {
  testWidgets('TradeLog menampilkan judul aplikasi', (WidgetTester tester) async {
    await tester.pumpWidget(const TradeLogApp());

    expect(find.text('TradeLog'), findsWidgets);
  });

  testWidgets('grafik Win vs Loss tidak overflow saat batang tinggi',
      (WidgetTester tester) async {
    final binding = tester.binding;
    await binding.setSurfaceSize(const Size(320, 480));
    addTearDown(() => binding.setSurfaceSize(null));

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: PerformanceChart(wins: 100, losses: 90),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('form menampilkan error saat field wajib kosong',
      (WidgetTester tester) async {
    final binding = tester.binding;
    await binding.setSurfaceSize(const Size(1200, 1600));
    addTearDown(() => binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        home: ChangeNotifierProvider(
          create: (_) => TradeProvider(),
          child: const TradeFormScreen(),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('save-trade-button')));
    await tester.pump();

    expect(find.text('Pair / aset wajib diisi'), findsOneWidget);
    expect(find.text('Harga entry wajib diisi'), findsOneWidget);
    expect(find.text('Stop loss wajib diisi'), findsOneWidget);
    expect(find.text('Take profit wajib diisi'), findsOneWidget);
    expect(find.text('Lot size wajib diisi'), findsOneWidget);
    expect(find.text('Profit / loss wajib diisi'), findsOneWidget);
  });
}
