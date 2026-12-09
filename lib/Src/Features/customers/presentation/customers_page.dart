import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import '../../../Core/api/endpoints.dart';
import '../../../Core/http/http_manager.dart';
import '../../../Core/theme/app_theme.dart';

class CustomersPage extends StatefulWidget {
  const CustomersPage({super.key});
  @override
  State<CustomersPage> createState() => _CustomersPageState();
}

class _CustomersPageState extends State<CustomersPage> {
  List<Map<String, dynamic>> _items = [];
  List<Map<String, dynamic>> _tables = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final results = await Future.wait([
        GetIt.I<HttpManager>().call(Endpoints.customersList),
        GetIt.I<HttpManager>().call(Endpoints.priceTablesList),
      ]);
      final data = results[0]['data'] as Map<String, dynamic>;
      if (mounted) setState(() {
        _items = (data['items'] as List? ?? []).whereType<Map<String, dynamic>>().toList();
        _tables = (((results[1]['data'] as Map)['items']) as List? ?? []).whereType<Map<String, dynamic>>().toList();
        _loading = false;
      });
    } on ApiFailure catch (e) {
      if (mounted) setState(() { _error = e.message; _loading = false; });
    } catch (_) {
      if (mounted) setState(() { _error = 'Não foi possível carregar os clientes.'; _loading = false; });
    }
  }

  Future<void> _create() async {
    final form = GlobalKey<FormState>();
    final name = TextEditingController();
    final document = TextEditingController();
    final email = TextEditingController();
    final phone = TextEditingController();
    final contactName = TextEditingController();
    final contactEmail = TextEditingController();
    final contactPhone = TextEditingController();
    final street = TextEditingController();
    final number = TextEditingController();
    final city = TextEditingController();
    final state = TextEditingController();
    final postalCode = TextEditingController();
    String? tableId;
    final saved = await showDialog<bool>(context: context, builder: (ctx) => StatefulBuilder(
      builder: (ctx, setDialog) => AlertDialog(
        title: const Text('Novo cliente'),
        content: Form(key: form, child: SizedBox(width: 520, child: SingleChildScrollView(child: Column(
          mainAxisSize: MainAxisSize.min, children: [
            TextFormField(controller: name, decoration: const InputDecoration(labelText: 'Nome / razão social'),
              validator: (v) => v == null || v.trim().isEmpty ? 'Informe o nome.' : null),
            const SizedBox(height: 10),
            TextFormField(controller: document, decoration: const InputDecoration(labelText: 'Documento')),
            const SizedBox(height: 10),
            TextFormField(controller: email, decoration: const InputDecoration(labelText: 'E-mail principal')),
            const SizedBox(height: 10),
            TextFormField(controller: phone, decoration: const InputDecoration(labelText: 'Telefone principal')),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(value: tableId, decoration: const InputDecoration(labelText: 'Tabela de preço (opcional)'),
              items: [
                const DropdownMenuItem<String>(value: null, child: Text('Usar preço base')),
                ..._tables.map((t) => DropdownMenuItem<String>(value: t['id'].toString(), child: Text(t['name'].toString()))),
              ], onChanged: (v) => setDialog(() => tableId = v)),
            const SizedBox(height: 14),
            const Align(alignment: Alignment.centerLeft, child: Text('Contato principal', style: TextStyle(fontWeight: FontWeight.w700))),
            const SizedBox(height: 8),
            TextField(controller: contactName, decoration: const InputDecoration(labelText: 'Nome do contato')),
            const SizedBox(height: 8),
            TextField(controller: contactEmail, decoration: const InputDecoration(labelText: 'E-mail do contato')),
            const SizedBox(height: 8),
            TextField(controller: contactPhone, decoration: const InputDecoration(labelText: 'Telefone do contato')),
            const SizedBox(height: 14),
            const Align(alignment: Alignment.centerLeft, child: Text('Endereço principal', style: TextStyle(fontWeight: FontWeight.w700))),
            const SizedBox(height: 8),
            TextField(controller: street, decoration: const InputDecoration(labelText: 'Rua / avenida')),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(child: TextField(controller: number, decoration: const InputDecoration(labelText: 'Número'))),
              const SizedBox(width: 10),
              Expanded(child: TextField(controller: city, decoration: const InputDecoration(labelText: 'Cidade'))),
            ]),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(child: TextField(controller: state, decoration: const InputDecoration(labelText: 'UF'))),
              const SizedBox(width: 10),
              Expanded(child: TextField(controller: postalCode, decoration: const InputDecoration(labelText: 'CEP'))),
            ]),
          ],
        )))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () { if (form.currentState!.validate()) Navigator.pop(ctx, true); },
            child: const Text('Salvar cliente')),
        ],
      ),
    ));
    if (saved != true) return;
    try {
      await GetIt.I<HttpManager>().call(Endpoints.customersCreate, {
        'name': name.text.trim(), 'document': document.text.trim(),
        'email': email.text.trim(), 'phone': phone.text.trim(),
        if (tableId != null) 'priceTableId': tableId,
        if (contactName.text.trim().isNotEmpty || contactEmail.text.trim().isNotEmpty || contactPhone.text.trim().isNotEmpty)
          'contacts': [{'name': contactName.text, 'email': contactEmail.text, 'phone': contactPhone.text, 'role': 'principal'}],
        if (street.text.trim().isNotEmpty)
          'addresses': [{'label': 'Principal', 'street': street.text, 'number': number.text,
            'city': city.text, 'state': state.text, 'postalCode': postalCode.text}],
      });
      await _load();
    } on ApiFailure catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _details(String id) async {
    try {
      final result = await GetIt.I<HttpManager>().call(Endpoints.customersGet, {'customerId': id});
      final data = result['data'] as Map<String, dynamic>;
      final customer = data['item'] as Map<String, dynamic>;
      final orders = (data['recentOrders'] as List? ?? []).whereType<Map<String, dynamic>>().toList();
      if (!mounted) return;
      await showDialog<void>(context: context, builder: (ctx) => AlertDialog(
        title: Text(customer['name']?.toString() ?? 'Cliente'),
        content: SizedBox(width: 500, child: SingleChildScrollView(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            Text('Documento: ${customer['document'] ?? '—'}'),
            const SizedBox(height: 8),
            Text('E-mail: ${customer['email'] ?? '—'}'),
            const SizedBox(height: 8),
            Text('Telefone: ${customer['phone'] ?? '—'}'),
            const Divider(height: 24),
            const Text('Contatos', style: TextStyle(fontWeight: FontWeight.w700)),
            for (final contact in (customer['contacts'] as List? ?? []).whereType<Map<String, dynamic>>())
              Text('${contact['name']} • ${contact['email']} • ${contact['phone']}'),
            const SizedBox(height: 10),
            const Text('Endereços', style: TextStyle(fontWeight: FontWeight.w700)),
            for (final address in (customer['addresses'] as List? ?? []).whereType<Map<String, dynamic>>())
              Text('${address['street']}, ${address['number']} • ${address['city']}/${address['state']} • CEP ${address['postalCode']}'),
            const SizedBox(height: 10),
            const Text('Pedidos recentes', style: TextStyle(fontWeight: FontWeight.w700)),
            for (final order in orders) Text('${order['status']} • ${_money(order['totalCents'])}'),
            const SizedBox(height: 10),
            const Text('Histórico', style: TextStyle(fontWeight: FontWeight.w700)),
            for (final event in (customer['history'] as List? ?? []).whereType<Map<String, dynamic>>())
              Text('${event['action']} • ${event['at']}'),
          ],
        ))),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Fechar'))],
      ));
    } on ApiFailure catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _assignSeller(String customerId) async {
    try {
      final response = await GetIt.I<HttpManager>().call(Endpoints.teamList);
      final members = (((response['data'] as Map)['items']) as List? ?? [])
          .whereType<Map<String, dynamic>>().where((m) => m['role'] == 'seller').toList();
      if (members.isEmpty) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Vincule vendedores à equipe antes de montar a carteira.')));
        return;
      }
      String membershipId = members.first['membershipId'].toString();
      final saved = await showDialog<bool>(context: context, builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialog) => AlertDialog(
          title: const Text('Atribuir carteira'),
          content: DropdownButtonFormField<String>(value: membershipId,
            items: members.map((m) => DropdownMenuItem(value: m['membershipId'].toString(),
              child: Text((m['name']?.toString().isNotEmpty == true ? m['name'] : m['username']).toString()))).toList(),
            onChanged: (v) { if (v != null) setDialog(() => membershipId = v); }),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Atribuir')),
          ],
        ),
      ));
      if (saved == true) {
        await GetIt.I<HttpManager>().call(Endpoints.customerAssignSeller,
          {'customerId': customerId, 'membershipId': membershipId});
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cliente atribuído ao vendedor.')));
      }
    } on ApiFailure catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  String _money(dynamic cents) => 'R\$ ${((int.tryParse(cents?.toString() ?? '') ?? 0) / 100).toStringAsFixed(2).replaceAll('.', ',')}';

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(24), children: [
    Row(children: [
      const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Clientes', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppTheme.ink)),
        SizedBox(height: 4), Text('A carteira é filtrada no servidor conforme sua empresa e seu perfil.',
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
        leading: const CircleAvatar(backgroundColor: Color(0xFFEAF0FC), child: Icon(Icons.business_outlined, color: AppTheme.blue)),
        title: Text(item['name']?.toString() ?? 'Cliente'),
        subtitle: Text([item['email'], item['phone']].where((v) => v != null && v.toString().isNotEmpty).join(' • ')),
        onTap: () => _details(item['id'].toString()),
        trailing: Wrap(spacing: 0, children: [
          IconButton(tooltip: 'Atribuir vendedor', onPressed: () => _assignSeller(item['id'].toString()),
            icon: const Icon(Icons.assignment_ind_outlined)),
          const Icon(Icons.chevron_right, color: AppTheme.muted),
        ]),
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
  Widget build(BuildContext context) => Card(child: Padding(padding: const EdgeInsets.all(28),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      Text(text, textAlign: TextAlign.center, style: const TextStyle(color: AppTheme.muted)),
      if (action != null) TextButton(onPressed: action, child: Text(actionLabel!)),
    ]),
  ));
}
