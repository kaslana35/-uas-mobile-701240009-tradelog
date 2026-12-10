import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/trade_entry.dart';
import '../providers/trade_provider.dart';

/// Form tambah/edit transaksi dengan validasi seluruh field wajib.
class TradeFormScreen extends StatefulWidget {
  const TradeFormScreen({super.key, this.trade});

  static const String routeName = '/trade-form';

  final TradeEntry? trade;

  bool get isEdit => trade != null;

  @override
  State<TradeFormScreen> createState() => _TradeFormScreenState();
}

class _TradeFormScreenState extends State<TradeFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _pairController = TextEditingController();
  final _entryController = TextEditingController();
  final _slController = TextEditingController();
  final _tpController = TextEditingController();
  final _lotController = TextEditingController();
  final _pnlController = TextEditingController();
  final _notesController = TextEditingController();
  final _dateController = TextEditingController();

  late String _position;
  late String _result;
  late DateTime _tradeDate;

  @override
  void initState() {
    super.initState();
    final trade = widget.trade;
    if (trade == null) {
      _position = 'Buy';
      _result = '';
      _tradeDate = DateTime.now();
    } else {
      _pairController.text = trade.pair;
      _entryController.text = _formatNumber(trade.entryPrice);
      _slController.text = _formatNumber(trade.stopLoss);
      _tpController.text = _formatNumber(trade.takeProfit);
      _lotController.text = _formatNumber(trade.lotSize);
      _pnlController.text = _formatNumber(trade.pnl);
      _notesController.text = trade.notes;
      _position = trade.position;
      _result = trade.result;
      _tradeDate = trade.dateTime;
    }
    _dateController.text = _formatDateLabel(_tradeDate);
  }

  @override
  void dispose() {
    _pairController.dispose();
    _entryController.dispose();
    _slController.dispose();
    _tpController.dispose();
    _lotController.dispose();
    _pnlController.dispose();
    _notesController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  String _formatNumber(double value) =>
      value.toStringAsFixed(2).replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');

  double _parse(String text) => double.parse(text.trim().replaceAll(',', '.'));

  String _formatDateLabel(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/'
      '${date.month.toString().padLeft(2, '0')}/${date.year}';

  String? _requiredText(String? value, String label) {
    if (value == null || value.trim().isEmpty) return '$label wajib diisi';
    return null;
  }

  String? _requiredNumber(String? value, String label, {bool allowNegative = false}) {
    if (value == null || value.trim().isEmpty) return '$label wajib diisi';
    final number = double.tryParse(value.trim().replaceAll(',', '.'));
    if (number == null) return '$label harus berupa angka';
    if (!allowNegative && number <= 0) return '$label harus lebih dari 0';
    return null;
  }

  String? _validateTakeProfit(String? value) {
    final basic = _requiredNumber(value, 'Take profit');
    if (basic != null) return basic;

    final entry = double.tryParse(_entryController.text.replaceAll(',', '.'));
    final sl = double.tryParse(_slController.text.replaceAll(',', '.'));
    final tp = double.tryParse(value!.replaceAll(',', '.'));
    if (entry == null || sl == null || tp == null) return null;

    if (_position == 'Buy' && !(sl < entry && tp > entry)) {
      return 'Untuk Buy: Stop loss < Entry < Take profit';
    }
    if (_position == 'Sell' && !(sl > entry && tp < entry)) {
      return 'Untuk Sell: Take profit < Entry < Stop loss';
    }
    return null;
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _tradeDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && mounted) {
      setState(() {
        _tradeDate = picked;
        _dateController.text = _formatDateLabel(picked);
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final trade = TradeEntry(
      id: widget.trade?.id,
      pair: _pairController.text.trim().toUpperCase(),
      position: _position,
      entryPrice: _parse(_entryController.text),
      stopLoss: _parse(_slController.text),
      takeProfit: _parse(_tpController.text),
      lotSize: _parse(_lotController.text),
      pnl: _parse(_pnlController.text),
      tradeDate: _tradeDate.toIso8601String(),
      notes: _notesController.text.trim(),
      result: _result,
    );

    final provider = context.read<TradeProvider>();
    final success = widget.isEdit
        ? await provider.updateTrade(trade)
        : await provider.addTrade(trade);
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(success
            ? 'Trade berhasil disimpan.'
            : (provider.errorMessage ?? 'Gagal menyimpan trade.')),
      ),
    );
    if (success) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEdit ? 'Edit Trade' : 'Tambah Trade'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _pairController,
                decoration: const InputDecoration(
                  labelText: 'Pair / Aset',
                  hintText: 'Contoh: XAUUSD',
                  border: OutlineInputBorder(),
                ),
                textCapitalization: TextCapitalization.characters,
                validator: (value) => _requiredText(value, 'Pair / aset'),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _position,
                decoration: const InputDecoration(
                  labelText: 'Posisi',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'Buy', child: Text('Buy')),
                  DropdownMenuItem(value: 'Sell', child: Text('Sell')),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _position = value);
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _entryController,
                decoration: const InputDecoration(
                  labelText: 'Harga Entry',
                  border: OutlineInputBorder(),
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: (value) => _requiredNumber(value, 'Harga entry'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _slController,
                decoration: const InputDecoration(
                  labelText: 'Stop Loss',
                  border: OutlineInputBorder(),
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: (value) => _requiredNumber(value, 'Stop loss'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _tpController,
                decoration: const InputDecoration(
                  labelText: 'Take Profit',
                  border: OutlineInputBorder(),
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: _validateTakeProfit,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _lotController,
                decoration: const InputDecoration(
                  labelText: 'Lot Size',
                  border: OutlineInputBorder(),
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: (value) => _requiredNumber(value, 'Lot size'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _pnlController,
                decoration: const InputDecoration(
                  labelText: 'Profit / Loss',
                  hintText: 'Negatif untuk loss',
                  border: OutlineInputBorder(),
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                  signed: true,
                ),
                validator: (value) => _requiredNumber(
                  value,
                  'Profit / loss',
                  allowNegative: true,
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _result,
                decoration: const InputDecoration(
                  labelText: 'Hasil Trade',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: '', child: Text('Manual / Belum ditandai')),
                  DropdownMenuItem(value: 'TP', child: Text('TP (Take Profit)')),
                  DropdownMenuItem(value: 'SL', child: Text('SL (Stop Loss)')),
                  DropdownMenuItem(value: 'BE', child: Text('BE (Break Even)')),
                ],
                onChanged: (value) {
                  if (value == null) return;
                  setState(() => _result = value);
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                readOnly: true,
                decoration: InputDecoration(
                  labelText: 'Tanggal Trade',
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.calendar_today),
                    onPressed: _selectDate,
                    tooltip: 'Pilih tanggal',
                  ),
                ),
                controller: _dateController,
                onTap: _selectDate,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(
                  labelText: 'Catatan Evaluasi',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
                maxLines: 4,
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                key: const Key('save-trade-button'),
                onPressed: _save,
                icon: const Icon(Icons.save),
                label: Text(widget.isEdit ? 'Perbarui Trade' : 'Simpan Trade'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
