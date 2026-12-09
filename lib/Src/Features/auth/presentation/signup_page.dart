import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:get_it/get_it.dart';
import 'package:signals_flutter/signals_flutter.dart';
import 'controllers/auth_controller.dart';
import '../../../Core/theme/app_theme.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});
  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final _controller = GetIt.I<AuthController>();
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _company = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _name.dispose();
    _company.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _controller.isSubmitting.value) return;
    final created = await _controller.signup(
      name: _name.text.trim(),
      companyName: _company.text.trim(),
      email: _email.text.trim(),
      password: _password.text,
    );
    if (!created || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Empresa cadastrada. Entre com seu e-mail e senha.')),
    );
    context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.hexagon_rounded, color: AppTheme.gold, size: 42),
                      const SizedBox(height: 14),
                      const Text('Cadastre sua empresa',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800, color: AppTheme.ink)),
                      const SizedBox(height: 8),
                      const Text('Crie o acesso inicial de administrador. Depois, convide sua equipe.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppTheme.muted)),
                      const SizedBox(height: 24),
                      TextFormField(
                        controller: _name,
                        decoration: const InputDecoration(labelText: 'Seu nome'),
                        validator: (v) => v == null || v.trim().length < 2 ? 'Informe seu nome.' : null,
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _company,
                        decoration: const InputDecoration(labelText: 'Nome da empresa'),
                        validator: (v) => v == null || v.trim().length < 2 ? 'Informe o nome da empresa.' : null,
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(labelText: 'E-mail de acesso'),
                        validator: (v) => v == null || !v.contains('@') ? 'Informe um e-mail válido.' : null,
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _password,
                        obscureText: _obscure,
                        decoration: InputDecoration(
                          labelText: 'Senha (mínimo 8 caracteres)',
                          suffixIcon: IconButton(
                            onPressed: () => setState(() => _obscure = !_obscure),
                            icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off),
                          ),
                        ),
                        validator: (v) => v == null || v.length < 8 ? 'Use pelo menos 8 caracteres.' : null,
                        onFieldSubmitted: (_) => _submit(),
                      ),
                      Watch((context) {
                        final error = _controller.error.value;
                        if (error == null) return const SizedBox.shrink();
                        return Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Text(error, style: const TextStyle(color: Colors.red)),
                        );
                      }),
                      const SizedBox(height: 20),
                      Watch((context) {
                        final sending = _controller.isSubmitting.value;
                        return FilledButton(
                          onPressed: sending ? null : _submit,
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            backgroundColor: AppTheme.blue,
                          ),
                          child: sending
                            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                            : const Text('Criar conta da empresa'),
                        );
                      }),
                      Watch((context) => TextButton(
                        onPressed: _controller.isSubmitting.value ? null : () => context.go('/login'),
                        child: const Text('Já tenho acesso'),
                      )),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
