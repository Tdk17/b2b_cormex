import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import '../../Core/api/endpoints.dart';
import '../../Core/http/http_manager.dart';
import '../../Core/theme/app_theme.dart';

class PricesPage extends StatefulWidget {
  const PricesPage({super.key});
  @override
  State<PricesPage> createState() => _PricesPageState();
}

class _PricesPageState extends State<PricesPage> {
  List<Map<String, dynamic>> _tables = [];
  List<Map<String, dynamic>> _products = [];
  bool _loading = true;
  String? _error;
  @override
  void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final responses = await Future.wait([
        GetIt.I<HttpManager>().call(Endpoints.priceTablesList),
        GetIt.I<HttpManager>().call(Endpoints.productsList),
      ]);
      if (mounted) setState(() {
        _tables = ((responses[0]['data'] as Map)['items'] as List? ?? []).whereType<Map<String, dynamic>>().toList();
        _products = ((responses[1]['data'] as Map)['items'] as List? ?? []).whereType<Map<String, dynamic>>().toList();
        _loading = false;
      });
    } on ApiFailure catch (e) {
      if (mounted) setState(() { _error = e.message; _loading = false; });
    } catch (_) {
      if (mounted) setState(() { _error = 'Não foi possível carregar preços e catálogo.'; _loading = false; });
    }
  }
  Future<void> _createTable() async {
    final name = TextEditingController();
    final save = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Nova tabela de preço'),
      content: TextField(controller: name, decoration: const InputDecoration(labelText: 'Nome da tabela')),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Salvar')),
      ],
    ));
    if (save != true || name.text.trim().isEmpty) return;
    try { await GetIt.I<HttpManager>().call(Endpoints.priceTablesCreate, {'name': name.text.trim()}); await _load(); }
    on ApiFailure catch (e) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message))); }
  }
  Future<void> _setPrice() async {
    if (_tables.isEmpty || _products.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cadastre primeiro uma tabela e um produto.')));
      return;
    }
    final price = TextEditingController();
    String tableId = _tables.first['id'].toString();
    String productId = _products.first['id'].toString();
    final save = await showDialog<bool>(context: context, builder: (ctx) => StatefulBuilder(
      builder: (ctx, setDialog) => AlertDialog(
        title: const Text('Definir preço'),
        content: SizedBox(width: 420, child: Column(mainAxisSize: MainAxisSize.min, children: [
          DropdownButtonFormField<String>(value: tableId, decoration: const InputDecoration(labelText: 'Tabela'),
            items: _tables.map((t) => DropdownMenuItem(value: t['id'].toString(), child: Text(t['name'].toString()))).toList(),
            onChanged: (v) { if (v != null) setDialog(() => tableId = v); }),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(value: productId, decoration: const InputDecoration(labelText: 'Produto'),
            items: _products.map((p) => DropdownMenuItem(value: p['id'].toString(), child: Text(p['description'].toString()))).toList(),
            onChanged: (v) { if (v != null) setDialog(() => productId = v); }),
          const SizedBox(height: 12),
          TextField(controller: price, keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Preço (R$)')),
        ])),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Salvar preço')),
        ],
      ),
    ));
    if (save != true) return;
    final value = double.tryParse(price.text.replaceAll(',', '.'));
    if (value == null || value < 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Informe um preço válido.')));
      return;
    }
    try {
      await GetIt.I<HttpManager>().call(Endpoints.priceItemsSet, {
        'priceTableId': tableId, 'productId': productId, 'unitPriceCents': (value * 100).round(),
      });
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Preço salvo.')));
    } on ApiFailure catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(24), children: [
    Row(children: [
      const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Preços e condições', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppTheme.ink)),
        SizedBox(height: 4), Text('O preço da tabela do cliente prevalece sobre o preço base.',
          style: TextStyle(color: AppTheme.muted)),
      ])),
      OutlinedButton.icon(onPressed: _createTable, icon: const Icon(Icons.table_chart_outlined), label: const Text('Nova tabela')),
      const SizedBox(width: 8),
      FilledButton.icon(onPressed: _setPrice, icon: const Icon(Icons.price_change_outlined), label: const Text('Definir preço')),
    ]),
    const SizedBox(height: 20),
    if (_loading) const Center(child: Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator()))
    else if (_error != null) Card(child: ListTile(title: Text(_error!), trailing: TextButton(onPressed: _load, child: const Text('Tentar novamente'))))
    else if (_tables.isEmpty) const Card(child: Padding(padding: EdgeInsets.all(24), child: Text('Crie uma tabela para configurar preços por cliente.')))
    else Card(child: Column(children: [
      for (final table in _tables) ListTile(
        leading: const Icon(Icons.table_chart_outlined, color: AppTheme.blue),
        title: Text(table['name']?.toString() ?? ''),
        subtitle: Text('${table['currency'] ?? 'BRL'} • ${_products.length} produtos disponíveis no catálogo'),
      ),
    ])),
  ]);
}
