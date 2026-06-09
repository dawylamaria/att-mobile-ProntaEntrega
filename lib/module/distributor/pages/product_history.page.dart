import 'package:flutter/material.dart';
import 'package:prontaentrega/core/app_theme.dart';
import 'package:prontaentrega/core/responsive.dart';
import 'package:prontaentrega/module/category/category.controller.dart';
import 'package:prontaentrega/module/category/category.model.dart';
import 'package:prontaentrega/module/product/product.controller.dart';
import 'package:prontaentrega/module/product/product.model.dart';

class ProductHistoryPage extends StatefulWidget {
  const ProductHistoryPage({super.key});

  @override
  State<ProductHistoryPage> createState() => _ProductHistoryPageState();
}

class _ProductHistoryPageState extends State<ProductHistoryPage> {
  List<ProductModel> _products = [];
  Map<String, CategoryModel> _categories = {};
  String _filter = 'todos';
  String? _categoryFilter;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    setState(() => _loading = true);
    try {
      final products = await ProductController.listMine();
      final cats = await CategoryController.listAll();
      if (!mounted) return;
      setState(() {
        _products = products;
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

  List<ProductModel> get _visible {
    return _products.where((p) {
      if (_filter != 'todos' && p.status != _filter) return false;
      if (_categoryFilter != null && p.categoryId != _categoryFilter) {
        return false;
      }
      return true;
    }).toList();
  }

  int _count(String status) =>
      _products.where((p) => p.status == status).length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _fetch,
              child: Column(
                children: [
                  _filters(),
                  Expanded(
                    child: _visible.isEmpty
                        ? ListView(
                            padding: const EdgeInsets.all(40),
                            children: [
                              const SizedBox(height: 60),
                              Icon(Icons.history,
                                  size: 52,
                                  color: AppColors.textMuted
                                      .withValues(alpha: 0.6)),
                              const SizedBox(height: 12),
                              Text('Nada por aqui',
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleLarge),
                            ],
                          )
                        : ResponsiveCenter(
                            maxWidth: 900,
                            padding:
                                const EdgeInsets.fromLTRB(16, 4, 16, 24),
                            child: ListView.separated(
                              itemCount: _visible.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (context, index) =>
                                  _card(_visible[index]),
                            ),
                          ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _filters() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      child: Column(
        children: [
          SizedBox(
            height: 38,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _filterChip('todos', 'Todos (${_products.length})'),
                const SizedBox(width: 8),
                _filterChip(ProductStatus.pendente,
                    'Pendentes (${_count(ProductStatus.pendente)})'),
                const SizedBox(width: 8),
                _filterChip(ProductStatus.aprovado,
                    'Aprovados (${_count(ProductStatus.aprovado)})'),
                const SizedBox(width: 8),
                _filterChip(ProductStatus.reprovado,
                    'Reprovados (${_count(ProductStatus.reprovado)})'),
              ],
            ),
          ),
          if (_categories.isNotEmpty) ...[
            const SizedBox(height: 8),
            SizedBox(
              height: 38,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _categories.length + 1,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (ctx, i) {
                  if (i == 0) {
                    return _categoryChip(null, 'Todas as categorias');
                  }
                  final cat = _categories.values.elementAt(i - 1);
                  return _categoryChip(cat.id, cat.name);
                },
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _filterChip(String value, String label) {
    final selected = _filter == value;
    return InkWell(
      borderRadius: BorderRadius.circular(40),
      onTap: () => setState(() => _filter = value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primary.withValues(alpha: 0.12)
              : Colors.white,
          borderRadius: BorderRadius.circular(40),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Text(label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: selected ? AppColors.primary : AppColors.textDark,
            )),
      ),
    );
  }

  Widget _categoryChip(String? id, String label) {
    final selected = _categoryFilter == id;
    return InkWell(
      borderRadius: BorderRadius.circular(40),
      onTap: () => setState(() => _categoryFilter = id),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.navy.withValues(alpha: 0.08)
              : Colors.white,
          borderRadius: BorderRadius.circular(40),
          border: Border.all(
            color: selected ? AppColors.navy : AppColors.border,
          ),
        ),
        child: Text(label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: selected ? AppColors.navy : AppColors.textDark,
            )),
      ),
    );
  }

  Widget _card(ProductModel p) {
    final cat = p.categoryId == null ? null : _categories[p.categoryId];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(p.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 2),
                      Text(cat?.name ?? '-',
                          style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
                Text('R\$ ${p.value.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    )),
              ],
            ),
            const SizedBox(height: 8),
            _statusChip(p.status),
            if (p.status == ProductStatus.reprovado &&
                (p.approvalReason ?? '').isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.danger.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.info_outline,
                        size: 14, color: AppColors.danger),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Motivo: ${p.approvalReason}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.danger,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _statusChip(String status) {
    Color bg;
    Color fg;
    String label;
    IconData icon;
    switch (status) {
      case ProductStatus.aprovado:
        bg = AppColors.success.withValues(alpha: 0.14);
        fg = AppColors.success;
        label = 'Aprovado';
        icon = Icons.check_circle_outline;
        break;
      case ProductStatus.reprovado:
        bg = AppColors.danger.withValues(alpha: 0.12);
        fg = AppColors.danger;
        label = 'Reprovado';
        icon = Icons.cancel_outlined;
        break;
      case ProductStatus.pendente:
      default:
        bg = const Color(0xFFFFF4D6);
        fg = const Color(0xFF8A6300);
        label = 'Pendente';
        icon = Icons.schedule;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(40),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: fg),
          const SizedBox(width: 6),
          Text(label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: fg,
              )),
        ],
      ),
    );
  }
}
