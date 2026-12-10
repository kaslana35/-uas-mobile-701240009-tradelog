import 'package:flutter_test/flutter_test.dart';

import 'package:tradelog/main.dart';

void main() {
  testWidgets('TradeLog menampilkan judul aplikasi', (WidgetTester tester) async {
    await tester.pumpWidget(const TradeLogApp());

    expect(find.text('TradeLog'), findsWidgets);
  });
}
