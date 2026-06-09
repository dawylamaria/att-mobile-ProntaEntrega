import 'package:flutter/material.dart';
import 'package:prontaentrega/core/app_theme.dart';
import 'package:prontaentrega/core/responsive.dart';
import 'package:prontaentrega/module/auth/auth.controller.dart';
import 'package:prontaentrega/module/distributor/pages/delivery_days_setup.page.dart';
import 'package:prontaentrega/module/shell/custumer_shell.page.dart';
import 'package:prontaentrega/module/shell/distributor_shell.page.dart';

class CompleteProfilePage extends StatefulWidget {
  final Map<String, dynamic> profile;
  const CompleteProfilePage({super.key, required this.profile});

  @override
  State<CompleteProfilePage> createState() => _CompleteProfilePageState();
}

class _CompleteProfilePageState extends State<CompleteProfilePage> {
  late final TextEditingController _name;
  late final TextEditingController _username;
  late final TextEditingController _email;
  late final TextEditingController _phone;
  final _address = TextEditingController();
  final _cnpj = TextEditingController();
  final _deliveryDays = TextEditingController();

  String _role = 'custumer';
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final p = widget.profile;
    _name = TextEditingController(text: (p['name'] ?? '').toString());
    _username = TextEditingController(text: (p['username'] ?? '').toString());
    _email = TextEditingController(text: (p['email'] ?? '').toString());
    _phone = TextEditingController(text: (p['phone_number'] ?? '').toString());
  }

  @override
  void dispose() {
    _name.dispose();
    _username.dispose();
    _email.dispose();
    _phone.dispose();
    _address.dispose();
    _cnpj.dispose();
    _deliveryDays.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_name.text.trim().isEmpty || _username.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nome e usuário são obrigatórios.')),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      if (_role == 'custumer') {
        await AuthController.completeAsCustumer(
          name: _name.text,
          username: _username.text,
          email: _email.text,
          phoneNumber: _phone.text,
          address: _address.text,
          cnpj: _cnpj.text,
        );
        if (!mounted) return;
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const CustumerShellPage()),
          (_) => false,
        );
      } else {
        final days = int.tryParse(_deliveryDays.text.trim()) ?? 0;
        await AuthController.completeAsDistributor(
          name: _name.text,
          username: _username.text,
          email: _email.text,
          phoneNumber: _phone.text,
          cnpj: _cnpj.text,
          deliveryDays: days,
        );
        if (!mounted) return;
        final next = days > 0
            ? const DistributorShellPage()
            : const DeliveryDaysSetupPage();
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => next),
          (_) => false,
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final mobile = isMobile(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Completar cadastro')),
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
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.person_add_alt,
                              color: AppColors.primary),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text('Quase lá!',
                              style:
                                  Theme.of(context).textTheme.titleLarge),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Seu acesso foi confirmado, mas ainda faltam alguns dados '
                      'para finalizar seu cadastro no ProntaEntrega.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 18),
                    Text('Você é:',
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: _typeChoice('custumer', 'Cliente',
                              Icons.storefront_rounded),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _typeChoice('distributor', 'Distribuidora',
                              Icons.local_shipping_rounded),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    _field(_name, 'Nome', icon: Icons.badge_outlined),
                    _field(_username, 'Usuário',
                        icon: Icons.alternate_email),
                    _field(_email, 'E-mail', icon: Icons.mail_outline),
                    _field(_phone, 'Telefone', icon: Icons.phone_outlined),
                    _field(_cnpj, 'CNPJ', icon: Icons.assignment_outlined),
                    if (_role == 'custumer')
                      _field(_address, 'Endereço',
                          icon: Icons.location_on_outlined)
                    else
                      _field(_deliveryDays, 'Dias para entrega',
                          icon: Icons.event_outlined,
                          keyboardType: TextInputType.number),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: _saving ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                      ),
                      child: _saving
                          ? const SizedBox(
                              height: 22,
                              width: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.4,
                                color: Colors.white,
                              ),
                            )
                          : const Text('Concluir cadastro'),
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

  Widget _typeChoice(String value, String label, IconData icon) {
    final selected = _role == value;
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: () => setState(() => _role = value),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primary.withValues(alpha: 0.12)
              : Colors.white,
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
            width: selected ? 1.4 : 1,
          ),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(icon,
                color: selected ? AppColors.primary : AppColors.textMuted,
                size: 22),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color:
                      selected ? AppColors.primary : AppColors.textDark,
                ),
              ),
            ),
            if (selected)
              const Icon(Icons.check_circle, color: AppColors.primary, size: 18),
          ],
        ),
      ),
    );
  }

  Widget _field(TextEditingController c, String label,
      {IconData? icon, TextInputType? keyboardType}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: c,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: icon == null ? null : Icon(icon),
        ),
      ),
    );
  }
}
