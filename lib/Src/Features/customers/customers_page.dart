import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import '../../Core/api/endpoints.dart';
import '../../Core/http/http_manager.dart';
import '../../Core/theme/app_theme.dart';

class CustomersPage extends StatefulWidget {
  const CustomersPage({super.key});
  @override
  State<CustomersPage> createState() => _CustomersPageState();
}

class _CustomersPageState extends State<CustomersPage> {
  List<Map<String, dynamic>> _items = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final result = await GetIt.I<HttpManager>().call(Endpoints.customersList);
      final data = result['data'] as Map<String, dynamic>;
      final items = (data['items'] as List? ?? [])
          .whereType<Map<String, dynamic>>().toList();
      if (mounted) setState(() { _items = items; _loading = false; });
    } on ApiFailure catch (e) {
      if (mounted) setState(() { _error = e.message; _loading = false; });
    } catch (_) {
      if (mounted) setState(() { _error = 'Não foi possível carregar os clientes.'; _loading = false; });
    }
  }

  Future<void> _create() async {
    final form = GlobalKey<FormState>();
    final name = TextEditingController();
    final email = TextEditingController();
    final phone = TextEditingController();
    final result = await showDialog<bool>(context: context, builder: (dialogContext) =>
      AlertDialog(
        title: const Text('Novo cliente'),
        content: Form(key: form, child: SizedBox(width: 420, child: Column(
          mainAxisSize: MainAxisSize.min, children: [
            TextFormField(controller: name, decoration: const InputDecoration(labelText: 'Nome / razão social'),
              validator: (v) => v == null || v.trim().isEmpty ? 'Informe o nome.' : null),
            const SizedBox(height: 12),
            TextFormField(controller: email, decoration: const InputDecoration(labelText: 'E-mail (opcional)')),
            const SizedBox(height: 12),
            TextFormField(controller: phone, decoration: const InputDecoration(labelText: 'Telefone (opcional)')),
          ],
        ))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () {
            if (form.currentState!.validate()) Navigator.pop(dialogContext, true);
          }, child: const Text('Salvar')),
        ],
      ));
    if (result != true) return;
    try {
      await GetIt.I<HttpManager>().call(Endpoints.customersCreate, {
        'name': name.text.trim(), 'email': email.text.trim(), 'phone': phone.text.trim(),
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
        Text('Clientes', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppTheme.ink)),
        SizedBox(height: 4),
        Text('A carteira é filtrada no servidor conforme sua empresa e seu perfil.',
          style: TextStyle(color: AppTheme.muted)),
      ])),
      FilledButton.icon(onPressed: _create, icon: const Icon(Icons.add), label: const Text('Novo cliente')),
    ]),
    const SizedBox(height: 20),
    if (_loading) const Center(child: Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator()))
    else if (_error != null) _Message(text: _error!, action: _load, actionLabel: 'Tentar novamente')
    else if (_items.isEmpty) const _Message(text: 'Nenhum cliente encontrado nesta carteira.')
    else Card(child: Column(children: [
      for (final item in _items) ListTile(
        leading: const CircleAvatar(backgroundColor: Color(0xFFEAF0FC),
          child: Icon(Icons.business_outlined, color: AppTheme.blue)),
        title: Text(item['name']?.toString() ?? 'Cliente'),
        subtitle: Text([item['email'], item['phone']].where((v) => v != null && v.toString().isNotEmpty).join(' • ')),
        trailing: const Icon(Icons.chevron_right, color: AppTheme.muted),
      ),
    ])),
  ]);
}

class _Message extends StatelessWidget {
  const _Message({required this.text, this.action, this.actionLabel});
  final String text;
  final VoidCallback? action;
  final String? actionLabel;

  @override
  Widget build(BuildContext context) => Card(child: Padding(
    padding: const EdgeInsets.all(28),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      Text(text, textAlign: TextAlign.center, style: const TextStyle(color: AppTheme.muted)),
      if (action != null) TextButton(onPressed: action, child: Text(actionLabel!)),
    ]),
  ));
}
