import 'package:flutter/material.dart';
import 'package:prontaentrega/core/responsive.dart';
import 'package:prontaentrega/module/headquarters/headquarters.controller.dart';
import 'package:prontaentrega/module/headquarters/headquarters.model.dart';

class HeadquartersFormPage extends StatefulWidget {
  final HeadquartersModel? initial;
  const HeadquartersFormPage({super.key, this.initial});

  @override
  State<HeadquartersFormPage> createState() => _HeadquartersFormPageState();
}

class _HeadquartersFormPageState extends State<HeadquartersFormPage> {
  late final TextEditingController _name;
  late final TextEditingController _address;
  late final TextEditingController _deliveryCost;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    final i = widget.initial;
    _name = TextEditingController(text: i?.name ?? '');
    _address = TextEditingController(text: i?.address ?? '');
    _deliveryCost =
        TextEditingController(text: i?.deliveryCost.toString() ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _address.dispose();
    _deliveryCost.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _loading = true);
    try {
      final delivery =
          double.tryParse(_deliveryCost.text.replaceAll(',', '.')) ?? 0;

      if (widget.initial?.id != null) {
        await HeadquartersController.update(
          id: widget.initial!.id!,
          name: _name.text,
          address: _address.text,
          deliveryCost: delivery,
        );
      } else {
        await HeadquartersController.create(
          name: _name.text,
          address: _address.text,
          deliveryCost: delivery,
        );
      }

      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.initial != null;
    final mobile = isMobile(context);
    return Scaffold(
      appBar: AppBar(title: Text(editing ? 'Editar sede' : 'Nova sede')),
      body: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(mobile ? 14 : 24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Card(
              child: Padding(
                padding: EdgeInsets.all(mobile ? 18 : 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _field(_name, 'Nome da sede',
                        icon: Icons.storefront_rounded),
                    _field(_address, 'Endereço',
                        icon: Icons.location_on_outlined),
                    _field(_deliveryCost, 'Custo de entrega (R\$)',
                        icon: Icons.local_shipping_outlined,
                        keyboardType: TextInputType.number),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: _loading ? null : _save,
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
                          : const Text('Salvar sede'),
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
    TextInputType? keyboardType,
    IconData? icon,
  }) {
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
