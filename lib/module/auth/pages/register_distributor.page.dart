import 'package:flutter/material.dart';
import 'package:prontaentrega/core/responsive.dart';
import 'package:prontaentrega/module/auth/auth.controller.dart';
import 'package:prontaentrega/module/shell/distributor_shell.page.dart';

class RegisterDistributorPage extends StatefulWidget {
  const RegisterDistributorPage({super.key});

  @override
  State<RegisterDistributorPage> createState() =>
      _RegisterDistributorPageState();
}

class _RegisterDistributorPageState extends State<RegisterDistributorPage> {
  final _name = TextEditingController();
  final _username = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _cnpj = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  final _deliveryDays = TextEditingController();
  bool _agree = false;
  bool _loading = false;

  @override
  void dispose() {
    _name.dispose();
    _username.dispose();
    _email.dispose();
    _phone.dispose();
    _cnpj.dispose();
    _password.dispose();
    _confirm.dispose();
    _deliveryDays.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _loading = true);
    try {
      final days = int.tryParse(_deliveryDays.text.trim()) ?? 0;
      await AuthController.registerDistributor(
        name: _name.text.trim(),
        username: _username.text.trim(),
        email: _email.text.trim(),
        phoneNumber: _phone.text.trim(),
        cnpj: _cnpj.text.trim(),
        password: _password.text,
        confirmPassword: _confirm.text,
        agreement: _agree,
        deliveryDays: days,
      );
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const DistributorShellPage()),
        (_) => false,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final mobile = isMobile(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Cadastro de Distribuidora')),
      body: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(mobile ? 16 : 24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Card(
              child: Padding(
                padding: EdgeInsets.all(mobile ? 18 : 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Crie sua conta',
                        style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 4),
                    Text(
                      'Preencha os dados da sua distribuidora.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 20),
                    _field(_name, 'Nome',
                        icon: Icons.business_outlined),
                    _field(_username, 'Usuário',
                        icon: Icons.alternate_email),
                    _field(_email, 'E-mail',
                        icon: Icons.mail_outline),
                    _field(_phone, 'Telefone (11 dígitos)',
                        icon: Icons.phone_outlined),
                    _field(_cnpj, 'CNPJ',
                        icon: Icons.assignment_outlined),
                    _field(_deliveryDays, 'Dias para entrega (pode definir depois)',
                        icon: Icons.event_outlined,
                        keyboardType: TextInputType.number),
                    _field(_password, 'Senha',
                        obscure: true, icon: Icons.lock_outline),
                    _field(_confirm, 'Confirmar senha',
                        obscure: true, icon: Icons.lock_outline),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      title: const Text(
                          'Aceito os termos de uso e política de privacidade'),
                      value: _agree,
                      onChanged: (v) => setState(() => _agree = v ?? false),
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: _loading ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                      ),
                      child: _loading
                          ? const SizedBox(
                              height: 22,
                              width: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.4,
                                color: Colors.white,
                              ),
                            )
                          : const Text('Cadastrar'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController c,
    String label, {
    bool obscure = false,
    IconData? icon,
    TextInputType? keyboardType,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: c,
        obscureText: obscure,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: icon == null ? null : Icon(icon),
        ),
      ),
    );
  }
}
