import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import '../../Core/api/endpoints.dart';
import '../../Core/http/http_manager.dart';
import '../../Core/theme/app_theme.dart';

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
      final items = (data['items'] as List? ?? [])
          .whereType<Map<String, dynamic>>().toList();
      if (mounted) setState(() { _items = items; _loading = false; });
    } on ApiFailure catch (e) {
      if (mounted) setState(() { _error = e.message; _loading = false; });
    } catch (_) {
      if (mounted) setState(() { _error = 'Não foi possível carregar o catálogo.'; _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(24), children: [
    const Text('Produtos', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppTheme.ink)),
    const SizedBox(height: 4),
    const Text('Catálogo ativo da empresa. Preços são resolvidos pelo servidor no orçamento.',
      style: TextStyle(color: AppTheme.muted)),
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
