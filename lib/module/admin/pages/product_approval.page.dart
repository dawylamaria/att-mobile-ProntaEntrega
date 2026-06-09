import 'package:flutter/material.dart';
import 'package:prontaentrega/core/app_theme.dart';
import 'package:prontaentrega/core/responsive.dart';
import 'package:prontaentrega/module/category/category.controller.dart';
import 'package:prontaentrega/module/category/category.model.dart';
import 'package:prontaentrega/module/distributor/distributor.controller.dart';
import 'package:prontaentrega/module/distributor/distributor.model.dart';
import 'package:prontaentrega/module/product/product.controller.dart';
import 'package:prontaentrega/module/product/product.model.dart';

class ProductApprovalPage extends StatefulWidget {
  const ProductApprovalPage({super.key});

  @override
  State<ProductApprovalPage> createState() => _ProductApprovalPageState();
}

class _ProductApprovalPageState extends State<ProductApprovalPage> {
  List<ProductModel> _pending = [];
  Map<String, DistributorModel> _distributors = {};
  Map<String, CategoryModel> _categories = {};
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    setState(() => _loading = true);
    try {
      final pending = await ProductController.listPending();
      final dists = await DistributorController.listAll();
      final cats = await CategoryController.listAll();
      if (!mounted) return;
      setState(() {
        _pending = pending;
        _distributors = {for (final d in dists) if (d.id != null) d.id!: d};
        _categories = {for (final c in cats) if (c.id != null) c.id!: c};
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _approve(ProductModel p) async {
    try {
      await ProductController.approve(p);
      await _fetch();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  Future<void> _reject(ProductModel p) async {
    final controller = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Reprovar produto'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
                'Informe o motivo para que a distribuidora possa ajustar.'),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              autofocus: true,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Motivo',
                prefixIcon: Icon(Icons.edit_note),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Voltar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text('Reprovar'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await ProductController.reject(p, controller.text);
      await _fetch();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _fetch,
              child: _pending.isEmpty
                  ? ListView(
                      padding: const EdgeInsets.all(40),
                      children: [
                        const SizedBox(height: 80),
                        Icon(Icons.task_alt,
                            size: 52,
                            color: AppColors.success
                                .withValues(alpha: 0.6)),
                        const SizedBox(height: 12),
                        Text('Nenhum produto pendente',
                            textAlign: TextAlign.center,
                            style:
                                Theme.of(context).textTheme.titleLarge),
                        const SizedBox(height: 4),
                        Text('Todos os produtos foram revisados.',
                            textAlign: TextAlign.center,
                            style:
                                Theme.of(context).textTheme.bodySmall),
                      ],
                    )
                  : ResponsiveCenter(
                      maxWidth: 900,
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                      child: ListView.separated(
                        itemCount: _pending.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: 12),
                        itemBuilder: (context, index) =>
                            _card(_pending[index]),
                      ),
                    ),
            ),
    );
  }

  Widget _card(ProductModel p) {
    final dist = p.distributorId == null ? null : _distributors[p.distributorId];
    final cat = p.categoryId == null ? null : _categories[p.categoryId];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.inventory_2_outlined,
                      color: AppColors.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(p.name,
                          style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 2),
                      Text('${dist?.name ?? '-'} · ${cat?.name ?? '-'}',
                          style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
                Text('R\$ ${p.value.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                    )),
              ],
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _chip(Icons.inventory_outlined, 'Estoque ${p.quantity}'),
                _chip(Icons.confirmation_number_outlined,
                    'Mín ${p.minimumPurchase}'),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _reject(p),
                    icon: const Icon(Icons.close, size: 18),
                    label: const Text('Reprovar'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.danger,
                      side: const BorderSide(color: AppColors.danger),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _approve(p),
                    icon: const Icon(Icons.check, size: 18),
                    label: const Text('Aprovar'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _chip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(40),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.textMuted),
          const SizedBox(width: 6),
          Text(text,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textDark,
              )),
        ],
      ),
    );
  }
}
