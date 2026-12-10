import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'models/trade_entry.dart';
import 'providers/trade_provider.dart';
import 'screens/home_screen.dart';
import 'screens/summary_screen.dart';
import 'screens/trade_detail_screen.dart';
import 'screens/trade_form_screen.dart';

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
        ChangeNotifierProvider(create: (_) => TradeProvider()),
      ],
      child: MaterialApp(
        title: 'TradeLog',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0F766E)),
        ),
        home: const HomeScreen(),
        onGenerateRoute: (settings) {
          if (settings.name == TradeFormScreen.routeName) {
            return MaterialPageRoute(
              settings: settings,
              builder: (_) => TradeFormScreen(
                trade: settings.arguments as TradeEntry?,
              ),
            );
          }
          if (settings.name == TradeDetailScreen.routeName) {
            return MaterialPageRoute(
              settings: settings,
              builder: (_) => TradeDetailScreen(
                trade: settings.arguments as TradeEntry,
              ),
            );
          }
          if (settings.name == SummaryScreen.routeName) {
            return MaterialPageRoute(
              settings: settings,
              builder: (_) => const SummaryScreen(),
            );
          }
          return MaterialPageRoute(
            settings: settings,
            builder: (_) => const HomeScreen(),
          );
        },
      ),
    );
  }
}
