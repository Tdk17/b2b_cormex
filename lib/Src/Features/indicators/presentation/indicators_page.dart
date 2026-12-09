import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import '../../../Core/api/endpoints.dart';
import '../../../Core/http/http_manager.dart';
import '../../../Core/theme/app_theme.dart';

class IndicatorsPage extends StatefulWidget {
  const IndicatorsPage({super.key});
  @override
  State<IndicatorsPage> createState() => _IndicatorsPageState();
}

class _IndicatorsPageState extends State<IndicatorsPage> {
  Map<String, dynamic>? _data;
  String? _error;
  bool _loading = true;
  @override
  void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final result = await GetIt.I<HttpManager>().call(Endpoints.dashboardMetrics);
      if (mounted) setState(() { _data = result['data'] as Map<String, dynamic>; _loading = false; });
    } on ApiFailure catch (e) {
      if (mounted) setState(() { _error = e.message; _loading = false; });
    } catch (_) {
      if (mounted) setState(() { _error = 'Não foi possível carregar os indicadores.'; _loading = false; });
    }
  }
  String _money(dynamic cents) => 'R\$ ${((int.tryParse(cents?.toString() ?? '') ?? 0) / 100).toStringAsFixed(2).replaceAll('.', ',')}';

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(24), children: [
    const Text('Indicadores comerciais', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppTheme.ink)),
    const SizedBox(height: 4),
    const Text('Considera apenas pedidos confirmados. Pedidos cancelados ficam fora das vendas ativas.',
      style: TextStyle(color: AppTheme.muted)),
    const SizedBox(height: 20),
    if (_loading) const Center(child: Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator()))
    else if (_error != null) Card(child: ListTile(title: Text(_error!), trailing: TextButton(onPressed: _load, child: const Text('Recarregar'))))
    else if (_data == null) const SizedBox.shrink()
    else Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Wrap(spacing: 16, runSpacing: 16, children: [
        _Kpi(title: 'Vendas confirmadas', value: _money(_data!['salesCents'])),
        _Kpi(title: 'Pedidos confirmados', value: '${_data!['confirmedOrders'] ?? 0}'),
      ]),
      const SizedBox(height: 20),
      const Text('Desempenho por vendedor', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
      const SizedBox(height: 10),
      Card(child: Column(children: [
        for (final seller in (_data!['bySeller'] as List? ?? []).whereType<Map<String, dynamic>>())
          ListTile(title: Text(seller['sellerName']?.toString() ?? 'Vendedor'),
            subtitle: Text('${seller['confirmedOrders']} pedidos'),
            trailing: Text(_money(seller['salesCents']), style: const TextStyle(fontWeight: FontWeight.w700))),
      ])),
    ]),
  ]);
}

class _Kpi extends StatelessWidget {
  const _Kpi({required this.title, required this.value});
  final String title, value;
  @override
  Widget build(BuildContext context) => SizedBox(width: 250, child: Card(
    child: Padding(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(color: AppTheme.muted, fontSize: 12)),
      const SizedBox(height: 12),
      Text(value, style: const TextStyle(color: AppTheme.ink, fontSize: 24, fontWeight: FontWeight.w800)),
    ])),
  ));
}
