import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import '../../Core/api/endpoints.dart';
import '../../Core/http/http_manager.dart';
import '../../Core/theme/app_theme.dart';

class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});
  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  List<Map<String, dynamic>> _items = [];
  bool _loading = true;
  String? _error;
  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final result = await GetIt.I<HttpManager>().call(Endpoints.ordersList);
      final data = result['data'] as Map<String, dynamic>;
      final items = (data['items'] as List? ?? [])
          .whereType<Map<String, dynamic>>().toList();
      if (mounted) setState(() { _items = items; _loading = false; });
    } on ApiFailure catch (e) {
      if (mounted) setState(() { _error = e.message; _loading = false; });
    } catch (_) {
      if (mounted) setState(() { _error = 'Não foi possível carregar os pedidos.'; _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(24), children: [
    const Text('Pedidos', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppTheme.ink)),
    const SizedBox(height: 4),
    const Text('Orçamentos e vendas confirmadas. O servidor mantém valores e itens congelados no pedido.',
      style: TextStyle(color: AppTheme.muted)),
    const SizedBox(height: 20),
    if (_loading) const Center(child: Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator()))
    else if (_error != null) Card(child: ListTile(
      title: Text(_error!), trailing: TextButton(onPressed: _load, child: const Text('Tentar novamente'))))
    else if (_items.isEmpty) const Card(child: Padding(
      padding: EdgeInsets.all(28), child: Center(child: Text('Nenhum pedido nesta empresa.'))))
    else Card(child: Column(children: [
      for (final item in _items) ListTile(
        leading: CircleAvatar(
          backgroundColor: item['status'] == 'confirmed'
              ? const Color(0xFFE7F6EE) : const Color(0xFFFFF4DD),
          child: Icon(item['status'] == 'confirmed'
              ? Icons.check_rounded : Icons.receipt_long_outlined,
            color: item['status'] == 'confirmed' ? const Color(0xFF238253) : AppTheme.gold),
        ),
        title: Text('Pedido ${item['id'] ?? ''}'),
        subtitle: Text('${item['status'] ?? '—'} • ${item['integrationStatus'] ?? 'integração pendente'}'),
        trailing: Text(_money(item['totalCents']),
          style: const TextStyle(fontWeight: FontWeight.w700, color: AppTheme.ink)),
      ),
    ])),
  ]);

  String _money(dynamic cents) {
    final value = (int.tryParse(cents?.toString() ?? '') ?? 0) / 100;
    return 'R\$ ${value.toStringAsFixed(2).replaceAll('.', ',')}';
  }
}
