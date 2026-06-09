import 'package:flutter/material.dart';
import 'package:prontaentrega/core/app_theme.dart';
import 'package:prontaentrega/core/responsive.dart';
import 'package:prontaentrega/module/headquarters/headquarters.controller.dart';
import 'package:prontaentrega/module/headquarters/headquarters.model.dart';
import 'package:prontaentrega/module/headquarters/pages/headquarters_form.page.dart';
import 'package:prontaentrega/module/product/pages/product_list.page.dart';

class HeadquartersListPage extends StatefulWidget {
  const HeadquartersListPage({super.key});

  @override
  State<HeadquartersListPage> createState() => _HeadquartersListPageState();
}

class _HeadquartersListPageState extends State<HeadquartersListPage> {
  List<HeadquartersModel> headquarters = [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    setState(() => _loading = true);
    try {
      final list = await HeadquartersController.listMine();
      if (!mounted) return;
      setState(() => headquarters = list);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openForm([HeadquartersModel? hq]) async {
    final updated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => HeadquartersFormPage(initial: hq)),
    );
    if (updated == true) _fetch();
  }

  Future<void> _delete(HeadquartersModel hq) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Remover sede'),
        content: Text('Deseja remover "${hq.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text('Remover'),
          ),
        ],
      ),
    );
    if (ok != true || hq.id == null) return;
    try {
      await HeadquartersController.delete(hq.id!);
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: const Text('Nova sede'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _fetch,
              child: headquarters.isEmpty
                  ? _empty()
                  : LayoutBuilder(
                      builder: (context, c) {
                        if (c.maxWidth < Breakpoints.md) {
                          return ResponsiveCenter(
                            maxWidth: 600,
                            padding:
                                const EdgeInsets.fromLTRB(12, 12, 12, 96),
                            child: ListView.separated(
                              itemCount: headquarters.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 12),
                              itemBuilder: (context, index) =>
                                  _hqCard(headquarters[index]),
                            ),
                          );
                        }
                        final cols = c.maxWidth >= Breakpoints.lg ? 3 : 2;
                        return ResponsiveCenter(
                          maxWidth: 1200,
                          padding:
                              const EdgeInsets.fromLTRB(16, 16, 16, 96),
                          child: GridView.builder(
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: cols,
                              mainAxisSpacing: 14,
                              crossAxisSpacing: 14,
                              mainAxisExtent: 260,
                            ),
                            itemCount: headquarters.length,
                            itemBuilder: (context, index) =>
                                _hqCard(headquarters[index]),
                          ),
                        );
                      },
                    ),
            ),
    );
  }

  Widget _empty() {
    return ListView(
      padding: const EdgeInsets.all(40),
      children: [
        const SizedBox(height: 80),
        Icon(Icons.store_mall_directory_outlined,
            size: 56, color: AppColors.textMuted.withValues(alpha: 0.6)),
        const SizedBox(height: 12),
        Text(
          'Nenhuma sede cadastrada ainda',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 6),
        Text(
          'Cadastre sua primeira sede para começar a vender.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }

  Widget _hqCard(HeadquartersModel hq) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => _openForm(hq),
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
                    child: const Icon(Icons.storefront_rounded,
                        color: AppColors.primary),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(hq.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style:
                                Theme.of(context).textTheme.titleLarge),
                        const SizedBox(height: 2),
                        Text(hq.address,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style:
                                Theme.of(context).textTheme.bodySmall),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert),
                    onSelected: (value) {
                      if (hq.id == null) return;
                      if (value == 'edit') _openForm(hq);
                      if (value == 'delete') _delete(hq);
                      if (value == 'products') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                ProductListPage(headquarters: hq),
                          ),
                        );
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                        value: 'products',
                        child: Text('Produtos'),
                      ),
                      PopupMenuItem(value: 'edit', child: Text('Editar')),
                      PopupMenuItem(
                          value: 'delete', child: Text('Remover')),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _chip(Icons.local_shipping_outlined,
                      'Frete R\$ ${hq.deliveryCost.toStringAsFixed(2)}'),
                ],
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ProductListPage(headquarters: hq),
                    ),
                  ),
                  icon:
                      const Icon(Icons.inventory_2_outlined, size: 18),
                  label: const Text('Gerenciar produtos'),
                ),
              ),
            ],
          ),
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
