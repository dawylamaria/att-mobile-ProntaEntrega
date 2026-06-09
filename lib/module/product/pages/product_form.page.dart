import 'package:flutter/material.dart';
import 'package:prontaentrega/core/responsive.dart';
import 'package:prontaentrega/module/category/category.controller.dart';
import 'package:prontaentrega/module/category/category.model.dart';
import 'package:prontaentrega/module/headquarters/headquarters.model.dart';
import 'package:prontaentrega/module/product/product.controller.dart';
import 'package:prontaentrega/module/product/product.model.dart';

class ProductFormPage extends StatefulWidget {
  final HeadquartersModel headquarters;
  final ProductModel? initial;
  const ProductFormPage({
    super.key,
    required this.headquarters,
    this.initial,
  });

  @override
  State<ProductFormPage> createState() => _ProductFormPageState();
}

class _ProductFormPageState extends State<ProductFormPage> {
  late final TextEditingController _name;
  late final TextEditingController _min;
  late final TextEditingController _value;
  late final TextEditingController _qty;

  List<CategoryModel> _categories = [];
  String? _selectedCategoryId;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    final i = widget.initial;
    _name = TextEditingController(text: i?.name ?? '');
    _min = TextEditingController(text: i?.minimumPurchase.toString() ?? '1');
    _value = TextEditingController(text: i?.value.toString() ?? '');
    _qty = TextEditingController(text: i?.quantity.toString() ?? '');
    _selectedCategoryId = i?.categoryId;
    _loadCategories();
  }

  @override
  void dispose() {
    _name.dispose();
    _min.dispose();
    _value.dispose();
    _qty.dispose();
    super.dispose();
  }

  Future<void> _loadCategories() async {
    try {
      final list = await CategoryController.listAll();
      if (!mounted) return;
      setState(() => _categories = list);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  Future<void> _save() async {
    final hqId = widget.headquarters.id;
    if (hqId == null) return;
    if (_selectedCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecione uma categoria.')),
      );
      return;
    }
    setState(() => _loading = true);
    try {
      final min = int.tryParse(_min.text) ?? 0;
      final qty = int.tryParse(_qty.text) ?? 0;
      final val = double.tryParse(_value.text.replaceAll(',', '.')) ?? 0;

      if (widget.initial?.id != null) {
        await ProductController.update(
          id: widget.initial!.id!,
          name: _name.text,
          headquartersId: hqId,
          categoryId: _selectedCategoryId!,
          minimumPurchase: min,
          value: val,
          quantity: qty,
        );
      } else {
        await ProductController.create(
          name: _name.text,
          headquartersId: hqId,
          categoryId: _selectedCategoryId!,
          minimumPurchase: min,
          value: val,
          quantity: qty,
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
      appBar: AppBar(title: Text(editing ? 'Editar produto' : 'Novo produto')),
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
                    _field(_name, 'Nome do produto',
                        icon: Icons.inventory_2_outlined),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedCategoryId,
                      decoration: const InputDecoration(
                        labelText: 'Categoria',
                        prefixIcon: Icon(Icons.category_outlined),
                      ),
                      items: _categories
                          .map(
                            (c) => DropdownMenuItem(
                              value: c.id,
                              child: Text(c.name),
                            ),
                          )
                          .toList(),
                      onChanged: (v) =>
                          setState(() => _selectedCategoryId = v),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _field(_min, 'Qtd. mínima',
                              icon: Icons.confirmation_number_outlined,
                              keyboardType: TextInputType.number,
                              dense: true),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _field(_qty, 'Estoque',
                              icon: Icons.inventory_outlined,
                              keyboardType: TextInputType.number,
                              dense: true),
                        ),
                      ],
                    ),
                    _field(_value, 'Valor unitário (R\$)',
                        icon: Icons.attach_money,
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
                          : const Text('Salvar produto'),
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
    bool dense = false,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: dense ? 0 : 12),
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
