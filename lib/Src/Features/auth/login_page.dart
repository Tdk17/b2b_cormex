import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:get_it/get_it.dart';
import '../../Core/api/endpoints.dart';
import '../../Core/auth/auth_session.dart';
import '../../Core/http/http_manager.dart';
import '../../Core/theme/app_theme.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _password = TextEditingController();
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate() || _sending) return;
    setState(() { _sending = true; _error = null; });
    try {
      final result = await GetIt.I<HttpManager>().call(Endpoints.authLogin, {
        'username': _username.text.trim(),
        'password': _password.text,
      });
      final data = result['data'];
      if (data is! Map<String, dynamic> || data['sessionToken'] is! String) {
        throw const ApiFailure(code: 'INVALID_RESPONSE',
            message: 'Resposta de autenticação inválida.');
      }
      AuthSession.token = data['sessionToken'] as String;
      GetIt.I<HttpManager>().setSessionToken(AuthSession.token);
      if (mounted) context.go('/dashboard');
    } on ApiFailure catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'Não foi possível conectar ao servidor.');
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 760;
    return Scaffold(
      body: Row(children: [
        if (wide)
          Expanded(child: Container(
            color: AppTheme.navy,
            padding: const EdgeInsets.all(48),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.hexagon_rounded, color: AppTheme.gold, size: 42),
                SizedBox(height: 22),
                Text('CormeX B2B', style: TextStyle(color: Colors.white,
                    fontSize: 36, fontWeight: FontWeight.w800)),
                SizedBox(height: 12),
                SizedBox(width: 420, child: Text(
                  'Pedidos, clientes e oportunidades comerciais em um só lugar.',
                  style: TextStyle(color: Color(0xFFB7C4D8), fontSize: 16, height: 1.6))),
              ],
            ),
          )),
        Expanded(child: Center(child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(padding: const EdgeInsets.all(28),
            child: Form(key: _formKey, child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!wide) const Center(child: Icon(Icons.hexagon_rounded,
                    color: AppTheme.gold, size: 38)),
                const Text('Acessar sua conta', style: TextStyle(
                    color: AppTheme.ink, fontSize: 25, fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                const Text('Entre com o usuário criado pela sua empresa.',
                    style: TextStyle(color: AppTheme.muted)),
                const SizedBox(height: 26),
                TextFormField(
                  controller: _username,
                  decoration: const InputDecoration(labelText: 'Usuário ou e-mail'),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Informe seu usuário.' : null,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _password,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'Senha'),
                  validator: (value) => value == null || value.isEmpty
                      ? 'Informe sua senha.' : null,
                  onFieldSubmitted: (_) => _login(),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(_error!, style: const TextStyle(color: Colors.red)),
                ],
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: _sending ? null : _login,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: AppTheme.blue,
                  ),
                  child: _sending
                      ? const SizedBox(width: 20, height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text('Entrar'),
                ),
                const SizedBox(height: 14),
                const Text('A criação de contas é controlada pelo administrador.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppTheme.muted, fontSize: 12)),
              ],
            )),
          ),
        ))),
      ]),
    );
  }
}
