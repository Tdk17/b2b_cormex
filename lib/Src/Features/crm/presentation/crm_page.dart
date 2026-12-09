import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import '../../../Core/api/endpoints.dart';
import '../../../Core/http/http_manager.dart';
import '../../../Core/theme/app_theme.dart';

class CrmPage extends StatefulWidget {
  const CrmPage({super.key});
  @override
  State<CrmPage> createState() => _CrmPageState();
}

class _CrmPageState extends State<CrmPage> {
  List<Map<String, dynamic>> _stages = [];
  List<Map<String, dynamic>> _opportunities = [];
  List<Map<String, dynamic>> _customers = [];
  bool _loading = true;
  String? _error;
  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final results = await Future.wait([
        GetIt.I<HttpManager>().call(Endpoints.crmPipelineList),
        GetIt.I<HttpManager>().call(Endpoints.opportunitiesList),
        GetIt.I<HttpManager>().call(Endpoints.customersList),
      ]);
      final pipe = results[0]['data'] as Map<String, dynamic>;
      if (mounted) setState(() {
        _stages = (pipe['stages'] as List? ?? []).whereType<Map<String, dynamic>>().toList();
        _opportunities = (((results[1]['data'] as Map)['items']) as List? ?? []).whereType<Map<String, dynamic>>().toList();
        _customers = (((results[2]['data'] as Map)['items']) as List? ?? []).whereType<Map<String, dynamic>>().toList();
        _loading = false;
      });
    } on ApiFailure catch (e) {
      if (mounted) setState(() { _error = e.message; _loading = false; });
    } catch (_) {
      if (mounted) setState(() { _error = 'Não foi possível carregar o CRM.'; _loading = false; });
    }
  }

  Future<void> _initialize() async {
    try {
      await GetIt.I<HttpManager>().call(Endpoints.crmPipelineInitialize);
      await _load();
    } on ApiFailure catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _create() async {
    if (_stages.isEmpty || _customers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Configure o funil e cadastre clientes primeiro.')));
      return;
    }
    final form = GlobalKey<FormState>();
    final title = TextEditingController();
    final value = TextEditingController(text: '0');
    String customerId = _customers.first['id'].toString();
    String stageId = _stages.first['id'].toString();
    final accepted = await showDialog<bool>(context: context, builder: (ctx) => StatefulBuilder(
      builder: (ctx, setDialog) => AlertDialog(
        title: const Text('Nova oportunidade'),
        content: Form(key: form, child: SizedBox(width: 440, child: Column(mainAxisSize: MainAxisSize.min, children: [
          TextFormField(controller: title, decoration: const InputDecoration(labelText: 'Título'),
            validator: (v) => v == null || v.trim().isEmpty ? 'Informe o título.' : null),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(value: customerId, decoration: const InputDecoration(labelText: 'Cliente'),
            items: _customers.map((c) => DropdownMenuItem(value: c['id'].toString(), child: Text(c['name'].toString()))).toList(),
            onChanged: (v) { if (v != null) setDialog(() => customerId = v); }),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(value: stageId, decoration: const InputDecoration(labelText: 'Etapa'),
            items: _stages.map((s) => DropdownMenuItem(value: s['id'].toString(), child: Text(s['name'].toString()))).toList(),
            onChanged: (v) { if (v != null) setDialog(() => stageId = v); }),
          const SizedBox(height: 12),
          TextFormField(controller: value, keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Valor estimado (R\$)')),
        ]))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () { if (form.currentState!.validate()) Navigator.pop(ctx, true); }, child: const Text('Criar')),
        ],
      ),
    ));
    if (accepted != true) return;
    final amount = double.tryParse(value.text.replaceAll(',', '.')) ?? 0;
    try {
      await GetIt.I<HttpManager>().call(Endpoints.opportunityCreate, {
        'title': title.text.trim(), 'customerId': customerId, 'stageId': stageId,
        'valueCents': (amount * 100).round(),
      });
      await _load();
    } on ApiFailure catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _move(Map<String, dynamic> opportunity, String stageId) async {
    try {
      await GetIt.I<HttpManager>().call(Endpoints.opportunityMove, {
        'opportunityId': opportunity['id'], 'stageId': stageId,
        'revision': opportunity['revision'],
      });
      await _load();
    } on ApiFailure catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(24), children: [
    Row(children: [
      const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('CRM e oportunidades', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppTheme.ink)),
        SizedBox(height: 4), Text('Mudanças de etapa ficam registradas no histórico.',
          style: TextStyle(color: AppTheme.muted)),
      ])),
      if (_stages.isEmpty) OutlinedButton(onPressed: _initialize, child: const Text('Configurar funil')),
      const SizedBox(width: 8),
      FilledButton.icon(onPressed: _create, icon: const Icon(Icons.add), label: const Text('Nova oportunidade')),
    ]),
    const SizedBox(height: 20),
    if (_loading) const Center(child: Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator()))
    else if (_error != null) Card(child: ListTile(title: Text(_error!), trailing: TextButton(onPressed: _load, child: const Text('Tentar novamente'))))
    else if (_opportunities.isEmpty) const Card(child: Padding(padding: EdgeInsets.all(28), child: Text('Nenhuma oportunidade no funil.')))
    else Card(child: Column(children: [
      for (final item in _opportunities) ListTile(
        title: Text(item['title']?.toString() ?? ''),
        subtitle: Text('${(item['customer'] as Map?)?['name'] ?? 'Cliente'} • ${((item['stage'] as Map?)?['name']) ?? 'Sem etapa'}'),
        trailing: PopupMenuButton<String>(
          tooltip: 'Mover para etapa',
          onSelected: (id) => _move(item, id),
          itemBuilder: (_) => _stages.map((s) => PopupMenuItem<String>(
            value: s['id'].toString(), child: Text(s['name'].toString()))).toList(),
          child: const Padding(padding: EdgeInsets.all(8), child: Icon(Icons.more_vert)),
        ),
      ),
    ])),
  ]);
}
