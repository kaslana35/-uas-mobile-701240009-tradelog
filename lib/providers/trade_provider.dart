import 'package:flutter/foundation.dart';

import '../models/trade_entry.dart';
import '../services/database_helper.dart';
import '../utils/trade_filter.dart';
import '../utils/trade_stats.dart';

export '../utils/trade_filter.dart';

/// Status pengambilan/pengolahan data pada [TradeProvider].
enum TradeStatus { initial, loading, loaded, empty, error }

/// Mengelola state jurnal trade yang dipakai bersama oleh beberapa layar.
class TradeProvider extends ChangeNotifier {
  TradeProvider({DatabaseHelper? db}) : _db = db ?? DatabaseHelper.instance;

  final DatabaseHelper _db;

  List<TradeEntry> _trades = [];
  TradeStatus _status = TradeStatus.loading;
  String? _errorMessage;
  double _initialCapital = 0;
  String _searchQuery = '';
  TradeStatusFilter _statusFilter = TradeStatusFilter.all;
  TradePositionFilter _positionFilter = TradePositionFilter.all;
  TradeResultFilter _resultFilter = TradeResultFilter.all;

  TradeStatus get status => _status;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _status == TradeStatus.loading;
  double get initialCapital => _initialCapital;
  double get balance => stats.balanceWith(_initialCapital);
  List<TradeEntry> get trades => List.unmodifiable(_trades);
  String get searchQuery => _searchQuery;
  TradeStatusFilter get statusFilter => _statusFilter;
  TradePositionFilter get positionFilter => _positionFilter;
  TradeResultFilter get resultFilter => _resultFilter;

  bool get hasActiveFilters =>
      _searchQuery.trim().isNotEmpty ||
      _statusFilter != TradeStatusFilter.all ||
      _positionFilter != TradePositionFilter.all ||
      _resultFilter != TradeResultFilter.all;

  List<TradeEntry> get filteredTrades => TradeFilter.apply(
        _trades,
        query: _searchQuery,
        status: _statusFilter,
        position: _positionFilter,
        result: _resultFilter,
      );

  TradeStats get stats => TradeStats.from(_trades);

  /// Saldo setelah setiap transaksi, dihitung dari modal awal secara kronologis.
  Map<int, double> get balanceByTradeId {
    final ordered = List<TradeEntry>.from(_trades)
      ..sort((a, b) {
        final dateOrder = a.tradeDate.compareTo(b.tradeDate);
        return dateOrder != 0
            ? dateOrder
            : (a.id ?? 0).compareTo(b.id ?? 0);
      });

    final result = <int, double>{};
    var running = _initialCapital;
    for (final trade in ordered) {
      running += trade.pnl;
      if (trade.id != null) result[trade.id!] = running;
    }
    return result;
  }

  Future<void> loadTrades() async {
    _status = TradeStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _trades = await _db.getAllTrades();
      _initialCapital = await _db.getInitialCapital();
      _status = _trades.isEmpty ? TradeStatus.empty : TradeStatus.loaded;
    } catch (e) {
      _errorMessage = 'Gagal memuat data trade: $e';
      _status = TradeStatus.error;
    }
    notifyListeners();
  }

  Future<bool> addTrade(TradeEntry trade) async {
    try {
      await _db.insertTrade(trade);
      await loadTrades();
      return true;
    } catch (e) {
      _fail('Gagal menyimpan trade: $e');
      return false;
    }
  }

  Future<bool> updateTrade(TradeEntry trade) async {
    try {
      await _db.updateTrade(trade);
      await loadTrades();
      return true;
    } catch (e) {
      _fail('Gagal memperbarui trade: $e');
      return false;
    }
  }

  Future<bool> deleteTrade(int id) async {
    try {
      await _db.deleteTrade(id);
      await loadTrades();
      return true;
    } catch (e) {
      _fail('Gagal menghapus trade: $e');
      return false;
    }
  }

  Future<bool> setInitialCapital(double value) async {
    if (value < 0) return false;
    try {
      await _db.setInitialCapital(value);
      _initialCapital = value;
      notifyListeners();
      return true;
    } catch (e) {
      _fail('Gagal menyimpan modal awal: $e');
      return false;
    }
  }

  void setSearch(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setStatusFilter(TradeStatusFilter filter) {
    _statusFilter = (_statusFilter == filter && filter != TradeStatusFilter.all)
        ? TradeStatusFilter.all
        : filter;
    notifyListeners();
  }

  void setPositionFilter(TradePositionFilter filter) {
    _positionFilter =
        (_positionFilter == filter && filter != TradePositionFilter.all)
            ? TradePositionFilter.all
            : filter;
    notifyListeners();
  }

  void setResultFilter(TradeResultFilter filter) {
    _resultFilter =
        (_resultFilter == filter && filter != TradeResultFilter.all)
            ? TradeResultFilter.all
            : filter;
    notifyListeners();
  }

  void clearFilters() {
    _searchQuery = '';
    _statusFilter = TradeStatusFilter.all;
    _positionFilter = TradePositionFilter.all;
    _resultFilter = TradeResultFilter.all;
    notifyListeners();
  }

  void _fail(String message) {
    _errorMessage = message;
    _status = TradeStatus.error;
    notifyListeners();
  }
}
