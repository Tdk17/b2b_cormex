import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import '../../../Core/api/endpoints.dart';
import '../../../Core/http/http_manager.dart';
import '../../../Core/theme/app_theme.dart';

class PricesPage extends StatefulWidget {
  const PricesPage({super.key});
  @override
  State<PricesPage> createState() => _PricesPageState();
}

class _PricesPageState extends State<PricesPage> {
  List<Map<String, dynamic>> _tables = [];
  List<Map<String, dynamic>> _products = [];
  List<Map<String, dynamic>> _terms = [];
  int _sellerLimitBps = 0;
  int _managerLimitBps = 0;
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
        GetIt.I<HttpManager>().call(Endpoints.commercialPolicyGet),
      ]);
      if (mounted) setState(() {
        _tables = ((responses[0]['data'] as Map)['items'] as List? ?? []).whereType<Map<String, dynamic>>().toList();
        _products = ((responses[1]['data'] as Map)['items'] as List? ?? []).whereType<Map<String, dynamic>>().toList();
        final policy = responses[2]['data'] as Map<String, dynamic>;
        _terms = ((policy['paymentTerms']) as List? ?? []).whereType<Map<String, dynamic>>().toList();
        _sellerLimitBps = int.tryParse(policy['sellerMaxDiscountBps']?.toString() ?? '') ?? 0;
        _managerLimitBps = int.tryParse(policy['managerMaxDiscountBps']?.toString() ?? '') ?? 0;
        _loading = false;
      });
    } on ApiFailure catch (e) {
      if (mounted) setState(() { _error = e.message; _loading = false; });
    } catch (_) {
      if (mounted) setState(() { _error = 'Não foi possível carregar preços e catálogo.'; _loading = false; });
    }
  }
  Future<void> _editPolicy() async {
    final seller = TextEditingController(text: (_policyBps('sellerMaxDiscountBps') / 100).toString());
    final manager = TextEditingController(text: (_policyBps('managerMaxDiscountBps') / 100).toString());
    final termName = TextEditingController();
    final termDays = TextEditingController(text: '0');
    final form = GlobalKey<FormState>();
    final saved = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Política comercial'),
      content: Form(key: form, child: SizedBox(width: 460, child: SingleChildScrollView(child: Column(
        mainAxisSize: MainAxisSize.min, children: [
          TextFormField(controller: seller, keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Limite de desconto do vendedor (%)'),
            validator: _percentValidator),
          const SizedBox(height: 12),
          TextFormField(controller: manager, keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Limite de desconto do gerente (%)'),
            validator: _percentValidator),
          const SizedBox(height: 16),
          const Align(alignment: Alignment.centerLeft, child: Text('Adicionar condição de pagamento')),
          const SizedBox(height: 8),
          TextField(controller: termName, decoration: const InputDecoration(labelText: 'Nome (ex.: à vista, 28 dias)')),
          const SizedBox(height: 10),
          TextField(controller: termDays, keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Prazo em dias')),
          if (_terms.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Align(alignment: Alignment.centerLeft, child: Text('Condições ativas')),
            for (final term in _terms) ListTile(dense: true, title: Text(term['label'].toString()),
              trailing: Text('${term['days']} dias')),
          ],
        ],
      )))),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
        FilledButton(onPressed: () { if (form.currentState!.validate()) Navigator.pop(ctx, true); },
          child: const Text('Salvar política')),
      ],
    ));
    if (saved != true) return;
    final terms = [..._terms];
    if (termName.text.trim().isNotEmpty) {
      final days = int.tryParse(termDays.text) ?? 0;
      terms.add({'id': 'term-${DateTime.now().microsecondsSinceEpoch}',
        'label': termName.text.trim(), 'days': days, 'active': true});
    }
    try {
      await GetIt.I<HttpManager>().call(Endpoints.commercialPolicySet, {
        'sellerMaxDiscountBps': (double.parse(seller.text.replaceAll(',', '.')) * 100).round(),
        'managerMaxDiscountBps': (double.parse(manager.text.replaceAll(',', '.')) * 100).round(),
        'paymentTerms': terms,
      });
      await _load();
    } on ApiFailure catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  int _policyBps(String key) => key == 'sellerMaxDiscountBps' ? _sellerLimitBps : _managerLimitBps;

  String? _percentValidator(String? raw) {
    final value = double.tryParse((raw ?? '').replaceAll(',', '.'));
    return value == null || value < 0 || value > 100 ? 'Informe um valor entre 0 e 100%.' : null;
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
            decoration: const InputDecoration(labelText: 'Preço (R\$)')),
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
      OutlinedButton.icon(onPressed: _editPolicy, icon: const Icon(Icons.rule_outlined), label: const Text('Política')),
      const SizedBox(width: 8),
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
