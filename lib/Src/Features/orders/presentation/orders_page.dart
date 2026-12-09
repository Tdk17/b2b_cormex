import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import '../../../Core/api/endpoints.dart';
import '../../../Core/http/http_manager.dart';
import '../../../Core/theme/app_theme.dart';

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
      final items = (data['items'] as List? ?? []).whereType<Map<String, dynamic>>().toList();
      if (mounted) setState(() { _items = items; _loading = false; });
    } on ApiFailure catch (e) {
      if (mounted) setState(() { _error = e.message; _loading = false; });
    } catch (_) {
      if (mounted) setState(() { _error = 'Não foi possível carregar os pedidos.'; _loading = false; });
    }
  }

  Future<void> _createQuote() async {
    try {
      final responses = await Future.wait([
        GetIt.I<HttpManager>().call(Endpoints.customersList),
        GetIt.I<HttpManager>().call(Endpoints.productsList),
        GetIt.I<HttpManager>().call(Endpoints.commercialPolicyGet),
      ]);
      final customers = (((responses[0]['data'] as Map)['items']) as List? ?? []).whereType<Map<String, dynamic>>().toList();
      final products = (((responses[1]['data'] as Map)['items']) as List? ?? []).whereType<Map<String, dynamic>>().toList();
      final policy = responses[2]['data'] as Map<String, dynamic>;
      final terms = (policy['paymentTerms'] as List? ?? []).whereType<Map<String, dynamic>>().toList();
      if (customers.isEmpty || products.isEmpty) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Cadastre clientes e produtos antes de montar um pedido.')),
        );
        return;
      }

      final form = GlobalKey<FormState>();
      final lines = <_OrderLineDraft>[_OrderLineDraft(products.first['id'].toString())];
      String customerId = customers.first['id'].toString();
      String? paymentTermId = terms.isNotEmpty ? terms.first['id']?.toString() : null;
      Map<String, dynamic>? quote;
      String? dialogError;
      bool busy = false;

      final created = await showDialog<bool>(
        context: context,
        builder: (ctx) => StatefulBuilder(
          builder: (ctx, setDialog) {
            Widget lineEditor(int index) {
              final line = lines[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(children: [
                    Row(children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: line.productId,
                          decoration: InputDecoration(labelText: 'Produto ${index + 1}'),
                          items: products.map((p) => DropdownMenuItem(
                            value: p['id'].toString(),
                            child: Text('${p['sku']} — ${p['description']}', overflow: TextOverflow.ellipsis),
                          )).toList(),
                          onChanged: (v) {
                            if (v != null) setDialog(() { line.productId = v; quote = null; });
                          },
                        ),
                      ),
                      if (lines.length > 1)
                        IconButton(
                          tooltip: 'Remover item',
                          onPressed: busy ? null : () => setDialog(() { lines.removeAt(index); quote = null; }),
                          icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                        ),
                    ]),
                    const SizedBox(height: 8),
                    Row(children: [
                      Expanded(
                        child: TextFormField(
                          controller: line.quantity,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Quantidade'),
                          validator: (v) => int.tryParse(v ?? '') == null || int.parse(v!) < 1
                              ? 'Use inteiro positivo.' : null,
                          onChanged: (_) => setDialog(() => quote = null),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: line.discount,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: const InputDecoration(labelText: 'Desconto (%)'),
                          validator: (v) {
                            final n = double.tryParse((v ?? '0').replaceAll(',', '.'));
                            return n == null || n < 0 || n > 100 ? 'Use 0 a 100%.' : null;
                          },
                          onChanged: (_) => setDialog(() => quote = null),
                        ),
                      ),
                    ]),
                  ]),
                ),
              );
            }

            final content = Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  value: customerId,
                  decoration: const InputDecoration(labelText: 'Cliente'),
                  items: customers.map((c) => DropdownMenuItem(
                    value: c['id'].toString(), child: Text(c['name'].toString()),
                  )).toList(),
                  onChanged: (v) { if (v != null) setDialog(() { customerId = v; quote = null; }); },
                ),
                if (terms.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: paymentTermId,
                    decoration: const InputDecoration(labelText: 'Condição de pagamento'),
                    items: terms.map((t) => DropdownMenuItem(
                      value: t['id'].toString(), child: Text('${t['label']} • ${t['days']} dias'),
                    )).toList(),
                    onChanged: (v) { if (v != null) setDialog(() { paymentTermId = v; quote = null; }); },
                  ),
                ],
                const SizedBox(height: 16),
                ...List.generate(lines.length, lineEditor),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: busy ? null : () => setDialog(() {
                      lines.add(_OrderLineDraft(products.first['id'].toString()));
                      quote = null;
                    }),
                    icon: const Icon(Icons.add),
                    label: const Text('Adicionar produto'),
                  ),
                ),
                if (dialogError != null) ...[
                  const SizedBox(height: 10),
                  Text(dialogError!, style: const TextStyle(color: Colors.red)),
                ],
                if (quote != null) ...[
                  const SizedBox(height: 14),
                  Text('Total calculado: ${_money(quote!['totalCents'])}',
                    style: const TextStyle(fontWeight: FontWeight.w700, color: AppTheme.ink)),
                ],
              ],
            );

            return AlertDialog(
              title: const Text('Novo orçamento'),
              content: SizedBox(
                width: 560,
                child: Form(
                  key: form,
                  child: SingleChildScrollView(child: content),
                ),
              ),
              actions: [
                TextButton(onPressed: busy ? null : () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
                OutlinedButton(
                  onPressed: busy ? null : () async {
                    if (!form.currentState!.validate()) return;
                    setDialog(() { busy = true; dialogError = null; });
                    try {
                      final items = lines.map((line) => {
                        'productId': line.productId,
                        'quantity': int.parse(line.quantity.text),
                        'discountBps': (double.parse(line.discount.text.replaceAll(',', '.')) * 100).round(),
                      }).toList();
                      final result = await GetIt.I<HttpManager>().call(Endpoints.quotePreview, {
                        'customerId': customerId,
                        if (paymentTermId != null) 'paymentTermId': paymentTermId,
                        'items': items,
                      });
                      setDialog(() { quote = result['data'] as Map<String, dynamic>; busy = false; });
                    } on ApiFailure catch (e) {
                      setDialog(() { dialogError = e.message; busy = false; });
                    }
                  },
                  child: const Text('Simular preço'),
                ),
                FilledButton(
                  onPressed: busy || quote == null ? null : () async {
                    setDialog(() { busy = true; dialogError = null; });
                    try {
                      final items = lines.map((line) => {
                        'productId': line.productId,
                        'quantity': int.parse(line.quantity.text),
                        'discountBps': (double.parse(line.discount.text.replaceAll(',', '.')) * 100).round(),
                      }).toList();
                      await GetIt.I<HttpManager>().call(Endpoints.orderCreate, {
                        'customerId': customerId,
                        if (paymentTermId != null) 'paymentTermId': paymentTermId,
                        'items': items,
                        'status': 'quote',
                        'idempotencyKey': 'web-${DateTime.now().microsecondsSinceEpoch}',
                      });
                      if (ctx.mounted) Navigator.pop(ctx, true);
                    } on ApiFailure catch (e) {
                      setDialog(() { dialogError = e.message; busy = false; });
                    }
                  },
                  child: busy
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Text('Salvar orçamento'),
                ),
              ],
            );
          },
        ),
      );

      for (final line in lines) { line.quantity.dispose(); line.discount.dispose(); }
      if (created == true) await _load();
    } on ApiFailure catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _confirm(Map<String, dynamic> item) async {
    try {
      await GetIt.I<HttpManager>().call(Endpoints.orderConfirm, {
        'orderId': item['id'], 'revision': item['revision'],
        'idempotencyKey': 'confirm-${item['id']}-${DateTime.now().microsecondsSinceEpoch}',
      });
      await _load();
    } on ApiFailure catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _cancel(Map<String, dynamic> item) async {
    final reason = TextEditingController();
    final ok = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Cancelar pedido'),
      content: TextField(controller: reason, maxLines: 3, decoration: const InputDecoration(labelText: 'Motivo obrigatório')),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Voltar')),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Cancelar pedido')),
      ],
    ));
    if (ok != true || reason.text.trim().isEmpty) return;
    try {
      await GetIt.I<HttpManager>().call(Endpoints.orderCancel, {'orderId': item['id'], 'reason': reason.text.trim()});
      await _load();
    } on ApiFailure catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } finally { reason.dispose(); }
  }

  String _money(dynamic cents) {
    final value = (int.tryParse(cents?.toString() ?? '') ?? 0) / 100;
    return 'R\$ ${value.toStringAsFixed(2).replaceAll('.', ',')}';
  }

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(24), children: [
    Row(children: [
      const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Pedidos', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppTheme.ink)),
        SizedBox(height: 4), Text('Pré-visualize o valor no servidor antes de salvar ou confirmar.',
          style: TextStyle(color: AppTheme.muted)),
      ])),
      FilledButton.icon(onPressed: _createQuote, icon: const Icon(Icons.add), label: const Text('Novo orçamento')),
    ]),
    const SizedBox(height: 20),
    if (_loading) const Center(child: Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator()))
    else if (_error != null) Card(child: ListTile(title: Text(_error!), trailing: TextButton(onPressed: _load, child: const Text('Tentar novamente'))))
    else if (_items.isEmpty) const Card(child: Padding(padding: EdgeInsets.all(28), child: Center(child: Text('Nenhum pedido nesta empresa.'))))
    else Card(child: Column(children: [
      for (final item in _items) ListTile(
        leading: CircleAvatar(
          backgroundColor: item['status'] == 'confirmed' ? const Color(0xFFE7F6EE) : const Color(0xFFFFF4DD),
          child: Icon(item['status'] == 'confirmed' ? Icons.check_rounded : Icons.receipt_long_outlined,
            color: item['status'] == 'confirmed' ? const Color(0xFF238253) : AppTheme.gold),
        ),
        title: Text('Pedido ${item['id'] ?? ''}'),
        subtitle: Text('${item['status'] ?? '—'} • integração: ${item['integrationStatus'] ?? '—'}'),
        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
          Text(_money(item['totalCents']), style: const TextStyle(fontWeight: FontWeight.w700, color: AppTheme.ink)),
          if (item['status'] == 'quote' || item['status'] == 'draft')
            IconButton(tooltip: 'Confirmar pedido', onPressed: () => _confirm(item), icon: const Icon(Icons.check_circle_outline, color: Colors.green)),
          if (item['status'] != 'canceled')
            IconButton(tooltip: 'Cancelar', onPressed: () => _cancel(item), icon: const Icon(Icons.cancel_outlined, color: Colors.redAccent)),
        ]),
      ),
    ])),
  ]);
}

class _OrderLineDraft {
  _OrderLineDraft(this.productId);
  String productId;
  final TextEditingController quantity = TextEditingController(text: '1');
  final TextEditingController discount = TextEditingController(text: '0');
}
