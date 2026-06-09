import 'package:flutter/material.dart';
import 'package:prontaentrega/core/responsive.dart';
import 'package:prontaentrega/module/distributor/distributor.controller.dart';
import 'package:prontaentrega/module/distributor/distributor.model.dart';

class DistributorProfilePage extends StatefulWidget {
  const DistributorProfilePage({super.key});

  @override
  State<DistributorProfilePage> createState() => _DistributorProfilePageState();
}

class _DistributorProfilePageState extends State<DistributorProfilePage> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _cnpj = TextEditingController();
  final _deliveryDays = TextEditingController();
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _cnpj.dispose();
    _deliveryDays.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final DistributorModel me = await DistributorController.getCurrent();
      if (!mounted) return;
      _name.text = me.name;
      _email.text = me.email;
      _phone.text = me.phoneNumber;
      _cnpj.text = me.cnpj;
      _deliveryDays.text = me.deliveryDays.toString();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final days = int.tryParse(_deliveryDays.text.trim()) ?? 0;
      await DistributorController.updateProfile(
        name: _name.text,
        email: _email.text,
        phoneNumber: _phone.text,
        cnpj: _cnpj.text,
        deliveryDays: days,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Perfil atualizado!')),
      );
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
      appBar: AppBar(title: const Text('Meu perfil')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Center(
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
                          _field(_name, 'Nome',
                              icon: Icons.business_outlined),
                          _field(_email, 'E-mail', icon: Icons.mail_outline),
                          _field(_phone, 'Telefone',
                              icon: Icons.phone_outlined),
                          _field(_cnpj, 'CNPJ',
                              icon: Icons.assignment_outlined),
                          _field(_deliveryDays, 'Dias para entrega',
                              icon: Icons.event_outlined,
                              keyboardType: TextInputType.number),
                          const SizedBox(height: 8),
                          ElevatedButton(
                            onPressed: _saving ? null : _save,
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
                                : const Text('Salvar alterações'),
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
