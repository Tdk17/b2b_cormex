import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get_it/get_it.dart';
import '../../../Core/api/endpoints.dart';
import '../../../Core/http/http_manager.dart';
import '../../../Core/theme/app_theme.dart';

class DataTransferPage extends StatefulWidget {
  const DataTransferPage({super.key});
  @override
  State<DataTransferPage> createState() => _DataTransferPageState();
}

class _DataTransferPageState extends State<DataTransferPage> {
  final _csv = TextEditingController();
  String _kind = 'customers';
  bool _working = false;
  Map<String, dynamic>? _result;

  Future<void> _import() async {
    if (_csv.text.trim().isEmpty || _working) return;
    setState(() { _working = true; _result = null; });
    try {
      final endpoint = _kind == 'customers' ? Endpoints.importCustomersCsv : Endpoints.importProductsCsv;
      final response = await GetIt.I<HttpManager>().call(endpoint, {'csv': _csv.text});
      if (mounted) setState(() { _result = response['data'] as Map<String, dynamic>; _working = false; });
    } on ApiFailure catch (e) {
      if (mounted) setState(() { _result = {'errors': [{'line': 0, 'message': e.message}], 'accepted': []}; _working = false; });
    }
  }
  Future<void> _export() async {
    setState(() => _working = true);
    try {
      final response = await GetIt.I<HttpManager>().call(Endpoints.exportOrdersCsv);
      final csv = ((response['data'] as Map<String, dynamic>)['csv'] ?? '').toString();
      if (!mounted) return;
      await showDialog<void>(context: context, builder: (ctx) => AlertDialog(
        title: const Text('Exportação de pedidos'),
        content: SizedBox(width: 700, child: SingleChildScrollView(child: SelectableText(csv))),
        actions: [
          TextButton(onPressed: () async {
            await Clipboard.setData(ClipboardData(text: csv));
            if (ctx.mounted) Navigator.pop(ctx);
          }, child: const Text('Copiar CSV')),
          FilledButton(onPressed: () => Navigator.pop(ctx), child: const Text('Fechar')),
        ],
      ));
    } on ApiFailure catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }
  @override
  void dispose() { _csv.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(24), children: [
    Row(children: [
      const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Importação e exportação', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppTheme.ink)),
        SizedBox(height: 4), Text('CSV até 1 MiB e 500 linhas. A resposta aponta erros por linha.',
          style: TextStyle(color: AppTheme.muted)),
      ])),
      OutlinedButton.icon(onPressed: _working ? null : _export, icon: const Icon(Icons.download_outlined), label: const Text('Exportar pedidos')),
    ]),
    const SizedBox(height: 20),
    Card(child: Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      DropdownButtonFormField<String>(value: _kind, decoration: const InputDecoration(labelText: 'Tipo de importação'),
        items: const [
          DropdownMenuItem(value: 'customers', child: Text('Clientes')),
          DropdownMenuItem(value: 'products', child: Text('Produtos')),
        ], onChanged: _working ? null : (v) { if (v != null) setState(() => _kind = v); }),
      const SizedBox(height: 14),
      TextField(controller: _csv, minLines: 8, maxLines: 12,
        decoration: const InputDecoration(labelText: 'Cole o conteúdo do CSV', alignLabelWithHint: true,
          hintText: 'name,document,email,phone\nEmpresa Exemplo,123456789,contato@exemplo.com,47999990000')),
      const SizedBox(height: 14),
      FilledButton.icon(onPressed: _working ? null : _import,
        icon: _working ? const SizedBox(width: 16,height: 16,child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.upload_file),
        label: const Text('Importar')),
    ]))),
    if (_result != null) ...[
      const SizedBox(height: 16),
      Card(child: Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Resultado: ${(_result!['accepted'] as List? ?? []).length} importados, ${(_result!['errors'] as List? ?? []).length} erros',
          style: const TextStyle(fontWeight: FontWeight.w700)),
        for (final error in (_result!['errors'] as List? ?? []).whereType<Map<String, dynamic>>())
          ListTile(dense: true, leading: const Icon(Icons.error_outline, color: Colors.red),
            title: Text('Linha ${error['line'] ?? '?'}'), subtitle: Text(error['message']?.toString() ?? 'Erro')),
      ]))),
    ],
  ]);
}
