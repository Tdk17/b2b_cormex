import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import '../../../Core/api/endpoints.dart';
import '../../../Core/http/http_manager.dart';
import '../../../Core/theme/app_theme.dart';

class ProductsPage extends StatefulWidget {
  const ProductsPage({super.key});
  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  List<Map<String, dynamic>> _items = [];
  bool _loading = true;
  String? _error;
  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final result = await GetIt.I<HttpManager>().call(Endpoints.productsList);
      final data = result['data'] as Map<String, dynamic>;
      final items = (data['items'] as List? ?? []).whereType<Map<String, dynamic>>().toList();
      if (mounted) setState(() { _items = items; _loading = false; });
    } on ApiFailure catch (e) {
      if (mounted) setState(() { _error = e.message; _loading = false; });
    } catch (_) {
      if (mounted) setState(() { _error = 'Não foi possível carregar o catálogo.'; _loading = false; });
    }
  }

  Future<void> _create() async {
    final form = GlobalKey<FormState>();
    final sku = TextEditingController();
    final description = TextEditingController();
    final unit = TextEditingController(text: 'UN');
    final price = TextEditingController();
    final accepted = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Novo produto'),
      content: Form(key: form, child: SizedBox(width: 420, child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextFormField(controller: sku, decoration: const InputDecoration(labelText: 'SKU'),
          validator: (v) => v == null || v.trim().isEmpty ? 'Informe o SKU.' : null),
        const SizedBox(height: 12),
        TextFormField(controller: description, decoration: const InputDecoration(labelText: 'Descrição'),
          validator: (v) => v == null || v.trim().isEmpty ? 'Informe a descrição.' : null),
        const SizedBox(height: 12),
        TextFormField(controller: unit, decoration: const InputDecoration(labelText: 'Unidade')),
        const SizedBox(height: 12),
        TextFormField(controller: price, keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Preço base (R\$)', helperText: 'Opcional; tabelas podem substituir este preço.')),
      ]))),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
        FilledButton(onPressed: () { if (form.currentState!.validate()) Navigator.pop(ctx, true); },
          child: const Text('Salvar')),
      ],
    ));
    if (accepted != true) return;
    final priceValue = double.tryParse(price.text.replaceAll(',', '.'));
    final payload = <String, dynamic>{
      'sku': sku.text.trim(), 'description': description.text.trim(),
      'unit': unit.text.trim().isEmpty ? 'UN' : unit.text.trim(),
      if (priceValue != null) 'listPriceCents': (priceValue * 100).round(),
    };
    try {
      await GetIt.I<HttpManager>().call(Endpoints.productsCreate, payload);
      await _load();
    } on ApiFailure catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(24), children: [
    Row(children: [
      const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Produtos', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppTheme.ink)),
        SizedBox(height: 4),
        Text('SKU único por empresa. O servidor resolve o preço aplicável ao orçamento.',
          style: TextStyle(color: AppTheme.muted)),
      ])),
      FilledButton.icon(onPressed: _create, icon: const Icon(Icons.add), label: const Text('Novo produto')),
    ]),
    const SizedBox(height: 20),
    if (_loading) const Center(child: Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator()))
    else if (_error != null) Card(child: ListTile(
      title: Text(_error!), trailing: TextButton(onPressed: _load, child: const Text('Tentar novamente'))))
    else if (_items.isEmpty) const Card(child: Padding(
      padding: EdgeInsets.all(28), child: Center(child: Text('Nenhum produto ativo no catálogo.'))))
    else Card(child: Column(children: [
      for (final item in _items) ListTile(
        leading: const CircleAvatar(backgroundColor: Color(0xFFEAF0FC),
          child: Icon(Icons.inventory_2_outlined, color: AppTheme.blue)),
        title: Text(item['description']?.toString() ?? 'Produto'),
        subtitle: Text('SKU: ${item['sku'] ?? '—'} • Unidade: ${item['unit'] ?? '—'}'),
      ),
    ])),
  ]);
}
