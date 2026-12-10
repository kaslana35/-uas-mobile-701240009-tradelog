import 'package:flutter/foundation.dart';

/// Status pengambilan/pengolahan data pada [TradeProvider].
enum TradeStatus { initial, loading, loaded, empty, error }

/// Mengelola state jurnal trade yang dipakai bersama oleh beberapa layar.
class TradeProvider extends ChangeNotifier {
  TradeStatus _status = TradeStatus.initial;
  String? _errorMessage;

  TradeStatus get status => _status;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _status == TradeStatus.loading;

  Future<void> loadTrades() async {
    _status = TradeStatus.empty;
    _errorMessage = null;
    notifyListeners();
  }
}
