import 'package:flutter/material.dart';
import 'package:prontaentrega/core/app_theme.dart';
import 'package:prontaentrega/core/responsive.dart';
import 'package:prontaentrega/module/auth/auth.controller.dart';
import 'package:prontaentrega/module/auth/pages/complete_profile.page.dart';
import 'package:prontaentrega/module/distributor/pages/delivery_days_setup.page.dart';
import 'package:prontaentrega/module/shell/admin_shell.page.dart';
import 'package:prontaentrega/module/shell/custumer_shell.page.dart';
import 'package:prontaentrega/module/shell/distributor_shell.page.dart';

class LoginPage extends StatefulWidget {
  final String role;
  const LoginPage({super.key, required this.role});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _login = TextEditingController();
  final TextEditingController _password = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _login.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _doLogin() async {
    setState(() => _loading = true);
    try {
      final result = await AuthController.login(
        login: _login.text.trim(),
        password: _password.text,
      );

      if (!mounted) return;

      Widget next;
      if (result.needsProfile) {
        next = CompleteProfilePage(profile: result.profile);
      } else if (result.role == 'admin') {
        next = const AdminShellPage();
      } else if (result.role == 'distributor') {
        next = result.deliveryDays > 0
            ? const DistributorShellPage()
            : const DeliveryDaysSetupPage();
      } else {
        next = const CustumerShellPage();
      }

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => next),
        (route) => false,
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
    final isDistributor = widget.role == 'distributor';
    final mobile = isMobile(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Entrar')),
      body: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(mobile ? 16 : 24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Card(
              child: Padding(
                padding: EdgeInsets.all(mobile ? 18 : 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            isDistributor
                                ? Icons.local_shipping_rounded
                                : Icons.storefront_rounded,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            isDistributor
                                ? 'Acesso da Distribuidora'
                                : 'Acesso do Cliente',
                            style:
                                Theme.of(context).textTheme.titleLarge,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Use seu usuário ou e-mail cadastrado.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 22),
                    TextField(
                      controller: _login,
                      decoration: const InputDecoration(
                        labelText: 'Usuário ou e-mail',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _password,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Senha',
                        prefixIcon: Icon(Icons.lock_outline),
                      ),
                    ),
                    const SizedBox(height: 22),
                    ElevatedButton(
                      onPressed: _loading ? null : _doLogin,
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
                          : const Text('Entrar'),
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
}
