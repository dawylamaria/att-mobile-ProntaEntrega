import 'package:flutter/material.dart';
import 'package:prontaentrega/core/app_theme.dart';
import 'package:prontaentrega/core/responsive.dart';
import 'package:prontaentrega/module/category/category.controller.dart';
import 'package:prontaentrega/module/category/category.model.dart';
import 'package:prontaentrega/module/distributor/distributor.controller.dart';
import 'package:prontaentrega/module/distributor/distributor.model.dart';
import 'package:prontaentrega/module/headquarters/headquarters.controller.dart';
import 'package:prontaentrega/module/headquarters/headquarters.model.dart';
import 'package:prontaentrega/module/order/pages/order_create.page.dart';
import 'package:prontaentrega/module/product/product.controller.dart';
import 'package:prontaentrega/module/product/product.model.dart';

class ProductSearchPage extends StatefulWidget {
  const ProductSearchPage({super.key});

  @override
  State<ProductSearchPage> createState() => _ProductSearchPageState();
}

class _ProductSearchPageState extends State<ProductSearchPage> {
  List<ProductModel> _products = [];
  List<CategoryModel> _categories = [];
  Map<String, HeadquartersModel> _hqs = {};
  Map<String, DistributorModel> _distributors = {};
  String? _filterCategoryId;
  String _query = '';
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    setState(() => _loading = true);
    try {
      final products = await ProductController.listApproved();
      final categories = await CategoryController.listAll();
      final hqs = await HeadquartersController.listAll();
      final dists = await DistributorController.listAll();

      if (!mounted) return;
      setState(() {
        _products = products;
        _categories = categories;
        _hqs = {for (final h in hqs) if (h.id != null) h.id!: h};
        _distributors = {
          for (final d in dists) if (d.id != null) d.id!: d,
        };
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
      final byCat =
          _filterCategoryId == null || p.categoryId == _filterCategoryId;
      final byQuery = _query.isEmpty ||
          p.name.toLowerCase().contains(_query.toLowerCase());
      return byCat && byQuery;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          _filters(),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: _fetch,
                    child: _visible.isEmpty
                        ? ListView(
                            padding: const EdgeInsets.all(40),
                            children: [
                              const SizedBox(height: 60),
                              Icon(Icons.search_off,
                                  size: 52,
                                  color: AppColors.textMuted
                                      .withValues(alpha: 0.6)),
                              const SizedBox(height: 12),
                              Text(
                                'Nenhum produto encontrado',
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                            ],
                          )
                        : LayoutBuilder(
                            builder: (context, c) {
                              if (c.maxWidth < Breakpoints.sm) {
                                return ResponsiveCenter(
                                  maxWidth: 600,
                                  padding: const EdgeInsets.fromLTRB(
                                      12, 8, 12, 16),
                                  child: ListView.separated(
                                    itemCount: _visible.length,
                                    separatorBuilder: (_, _) =>
                                        const SizedBox(height: 10),
                                    itemBuilder: (context, index) {
                                      final p = _visible[index];
                                      final hq = p.headquartersId == null
                                          ? null
                                          : _hqs[p.headquartersId];
                                      final dist = p.distributorId == null
                                          ? null
                                          : _distributors[p.distributorId];
                                      return _productRow(p, hq, dist);
                                    },
                                  ),
                                );
                              }
                              final cols = c.maxWidth >= Breakpoints.lg
                                  ? 4
                                  : c.maxWidth >= Breakpoints.md
                                      ? 3
                                      : 2;
                              return GridView.builder(
                                padding:
                                    const EdgeInsets.fromLTRB(16, 4, 16, 24),
                                gridDelegate:
                                    SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: cols,
                                  mainAxisSpacing: 14,
                                  crossAxisSpacing: 14,
                                  childAspectRatio: 0.78,
                                ),
                                itemCount: _visible.length,
                                itemBuilder: (context, index) {
                                  final p = _visible[index];
                                  final hq = p.headquartersId == null
                                      ? null
                                      : _hqs[p.headquartersId];
                                  final dist = p.distributorId == null
                                      ? null
                                      : _distributors[p.distributorId];
                                  return _productCard(p, hq, dist);
                                },
                              );
                            },
                          ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _filters() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      child: Column(
        children: [
          TextField(
            decoration: const InputDecoration(
              hintText: 'Buscar produtos...',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: (v) => setState(() => _query = v),
          ),
          const SizedBox(height: 10),
          LayoutBuilder(
            builder: (context, c) {
              const chipAvgWidth = 110.0;
              final reservedForMore = 56.0;
              final usable = c.maxWidth - reservedForMore - 110;
              final fit = (usable / (chipAvgWidth + 8)).floor();
              final visibleCount = fit < 1 ? 1 : fit;

              final selectedInOverflow = _filterCategoryId != null &&
                  _categories
                      .skip(visibleCount)
                      .any((c2) => c2.id == _filterCategoryId);

              final ordered = [..._categories];
              if (selectedInOverflow) {
                final sel = ordered.firstWhere(
                  (c2) => c2.id == _filterCategoryId,
                );
                ordered.remove(sel);
                ordered.insert(0, sel);
              }

              final visible = ordered.take(visibleCount).toList();
              final overflow = ordered.skip(visibleCount).toList();

              return SizedBox(
                height: 38,
                child: Row(
                  children: [
                    _filterChip(
                      label: 'Todas',
                      selected: _filterCategoryId == null,
                      onTap: () => setState(() => _filterCategoryId = null),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: visible.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(width: 8),
                        itemBuilder: (context, i) {
                          final cat = visible[i];
                          return _filterChip(
                            label: cat.name,
                            selected: _filterCategoryId == cat.id,
                            onTap: () => setState(
                                () => _filterCategoryId = cat.id),
                          );
                        },
                      ),
                    ),
                    if (overflow.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      _moreButton(overflow),
                    ],
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _moreButton(List<CategoryModel> overflow) {
    return InkWell(
      borderRadius: BorderRadius.circular(40),
      onTap: () => _openMoreSheet(overflow),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(40),
          border: Border.all(color: AppColors.border),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.more_horiz, size: 18, color: AppColors.textDark),
            SizedBox(width: 4),
            Text(
              'Mais',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textDark,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openMoreSheet(List<CategoryModel> overflow) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (sheetCtx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Outras categorias',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(sheetCtx),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: overflow.map((cat) {
                    final selected = _filterCategoryId == cat.id;
                    return InkWell(
                      borderRadius: BorderRadius.circular(40),
                      onTap: () {
                        setState(() => _filterCategoryId = cat.id);
                        Navigator.pop(sheetCtx);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: selected
                              ? AppColors.primary.withValues(alpha: 0.12)
                              : AppColors.background,
                          borderRadius: BorderRadius.circular(40),
                          border: Border.all(
                            color: selected
                                ? AppColors.primary
                                : AppColors.border,
                          ),
                        ),
                        child: Text(
                          cat.name,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: selected
                                ? AppColors.primary
                                : AppColors.textDark,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _filterChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(40),
      onTap: onTap,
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
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: selected ? AppColors.primary : AppColors.textDark,
          ),
        ),
      ),
    );
  }

  Widget _productRow(
    ProductModel p,
    HeadquartersModel? hq,
    DistributorModel? dist,
  ) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: hq == null
            ? null
            : () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => OrderCreatePage(
                      product: p,
                      headquarters: hq,
                      distributor: dist,
                    ),
                  ),
                ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.primary.withValues(alpha: 0.18),
                      AppColors.primary.withValues(alpha: 0.05),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.inventory_2_outlined,
                    color: AppColors.primary, size: 26),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      '${dist?.name ?? '-'} · ${hq?.name ?? '-'}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Text(
                          'R\$ ${p.value.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Estoque ${p.quantity}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(10),
                ),
                onPressed: hq == null
                    ? null
                    : () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => OrderCreatePage(
                              product: p,
                              headquarters: hq,
                              distributor: dist,
                            ),
                          ),
                        ),
                icon: const Icon(Icons.shopping_cart_outlined),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _productCard(
    ProductModel p,
    HeadquartersModel? hq,
    DistributorModel? dist,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              height: 70,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.primary.withValues(alpha: 0.18),
                    AppColors.primary.withValues(alpha: 0.05),
                  ],
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Center(
                child: Icon(Icons.inventory_2_outlined,
                    size: 32, color: AppColors.primary),
              ),
            ),
            const SizedBox(height: 10),
            Text(p.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 2),
            Text(
              '${dist?.name ?? '-'} · ${hq?.name ?? '-'}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const Spacer(),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'R\$ ${p.value.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                Text(
                  'Est. ${p.quantity}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: hq == null
                    ? null
                    : () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => OrderCreatePage(
                              product: p,
                              headquarters: hq,
                              distributor: dist,
                            ),
                          ),
                        ),
                icon: const Icon(Icons.shopping_cart_outlined, size: 16),
                label: const Text('Pedir'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
