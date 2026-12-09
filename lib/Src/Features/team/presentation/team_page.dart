import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import '../../../Core/api/endpoints.dart';
import '../../../Core/http/http_manager.dart';
import '../../../Core/theme/app_theme.dart';

class TeamPage extends StatefulWidget {
  const TeamPage({super.key});
  @override
  State<TeamPage> createState() => _TeamPageState();
}

class _TeamPageState extends State<TeamPage> {
  List<Map<String, dynamic>> _items = [];
  bool _loading = true;
  String? _error;
  @override
  void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final response = await GetIt.I<HttpManager>().call(Endpoints.teamList);
      final data = response['data'] as Map<String, dynamic>;
      if (mounted) setState(() {
        _items = (data['items'] as List? ?? []).whereType<Map<String, dynamic>>().toList();
        _loading = false;
      });
    } on ApiFailure catch (e) {
      if (mounted) setState(() { _error = e.message; _loading = false; });
    } catch (_) {
      if (mounted) setState(() { _error = 'Não foi possível carregar a equipe.'; _loading = false; });
    }
  }
  Future<void> _add() async {
    final form = GlobalKey<FormState>();
    final username = TextEditingController();
    String role = 'seller';
    final save = await showDialog<bool>(context: context, builder: (ctx) => StatefulBuilder(
      builder: (ctx, setDialog) => AlertDialog(
        title: const Text('Vincular integrante'),
        content: Form(key: form, child: SizedBox(width: 400, child: Column(
          mainAxisSize: MainAxisSize.min, children: [
            TextFormField(controller: username, decoration: const InputDecoration(labelText: 'Login já criado no sistema'),
              validator: (v) => v == null || v.trim().isEmpty ? 'Informe o login.' : null),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(value: role, decoration: const InputDecoration(labelText: 'Papel'),
              items: const [
                DropdownMenuItem(value: 'seller', child: Text('Vendedor')),
                DropdownMenuItem(value: 'manager', child: Text('Gerente')),
              ], onChanged: (v) { if (v != null) setDialog(() => role = v); }),
            const SizedBox(height: 10),
            const Text('A conta precisa existir no Parse antes de ser vinculada.',
              style: TextStyle(color: AppTheme.muted, fontSize: 12)),
          ],
        ))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () { if (form.currentState!.validate()) Navigator.pop(ctx, true); },
            child: const Text('Vincular')),
        ],
      ),
    ));
    if (save != true) return;
    try {
      await GetIt.I<HttpManager>().call(Endpoints.teamAddMember,
        {'username': username.text.trim(), 'role': role});
      await _load();
    } on ApiFailure catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(24), children: [
    Row(children: [
      const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Equipe e acesso', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppTheme.ink)),
        SizedBox(height: 4), Text('Papéis são verificados pelo servidor em cada operação.',
          style: TextStyle(color: AppTheme.muted)),
      ])),
      FilledButton.icon(onPressed: _add, icon: const Icon(Icons.person_add_alt_1), label: const Text('Vincular usuário')),
    ]),
    const SizedBox(height: 20),
    if (_loading) const Center(child: Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator()))
    else if (_error != null) Card(child: ListTile(title: Text(_error!), trailing: TextButton(onPressed: _load, child: const Text('Recarregar'))))
    else if (_items.isEmpty) const Card(child: Padding(padding: EdgeInsets.all(28), child: Text('Nenhum integrante encontrado.')))
    else Card(child: Column(children: [
      for (final m in _items) ListTile(
        leading: const CircleAvatar(child: Icon(Icons.person_outline)),
        title: Text(m['name']?.toString().isNotEmpty == true ? m['name'].toString() : m['username']?.toString() ?? 'Usuário'),
        subtitle: Text(m['username']?.toString() ?? ''),
        trailing: Chip(label: Text(_roleLabel(m['role']?.toString()))),
      ),
    ])),
  ]);
  String _roleLabel(String? role) => switch (role) {
    'owner' => 'Proprietário', 'admin' => 'Administrador', 'manager' => 'Gerente',
    'seller' => 'Vendedor', _ => role ?? '—',
  };
}
