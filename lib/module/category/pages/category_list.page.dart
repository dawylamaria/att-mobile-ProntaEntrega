import 'package:flutter/material.dart';
import 'package:prontaentrega/core/app_theme.dart';
import 'package:prontaentrega/core/responsive.dart';
import 'package:prontaentrega/core/session.dart';
import 'package:prontaentrega/module/category/category.controller.dart';
import 'package:prontaentrega/module/category/category.model.dart';

class CategoryListPage extends StatefulWidget {
  const CategoryListPage({super.key});

  @override
  State<CategoryListPage> createState() => _CategoryListPageState();
}

class _CategoryListPageState extends State<CategoryListPage> {
  List<CategoryModel> categories = [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    setState(() => _loading = true);
    try {
      final list = await CategoryController.listAll();
      if (!mounted) return;
      setState(() => categories = list);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openDialog([CategoryModel? cat]) async {
    final controller = TextEditingController(text: cat?.name ?? '');

    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(cat == null ? 'Nova categoria' : 'Editar categoria'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Nome da categoria',
            prefixIcon: Icon(Icons.category_outlined),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Salvar'),
          ),
        ],
      ),
    );

    if (ok != true) return;

    try {
      if (cat?.id != null) {
        await CategoryController.update(id: cat!.id!, name: controller.text);
      } else {
        await CategoryController.create(name: controller.text);
      }
      await _fetch();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  Future<void> _delete(CategoryModel cat) async {
    if (cat.id == null) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Remover categoria'),
        content: Text(
          'Deseja remover "${cat.name}"?\n\nProdutos associados a essa categoria '
          'continuarão existindo, mas ficarão sem categoria.',
        ),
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
    if (ok != true) return;
    try {
      await CategoryController.delete(cat.id!);
      await _fetch();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = Session.userType == 'admin';
    return Scaffold(
      appBar: AppBar(title: const Text('Categorias')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openDialog(),
        icon: const Icon(Icons.add),
        label: const Text('Nova'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _fetch,
              child: categories.isEmpty
                  ? ListView(
                      padding: const EdgeInsets.all(40),
                      children: [
                        const SizedBox(height: 60),
                        Icon(Icons.category_outlined,
                            size: 52,
                            color: AppColors.textMuted
                                .withValues(alpha: 0.6)),
                        const SizedBox(height: 12),
                        Text(
                          'Nenhuma categoria criada',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Categorias são compartilhadas por toda a plataforma. '
                          'Cadastre Bebidas, Mercearia, Limpeza, etc.',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    )
                  : ResponsiveCenter(
                      maxWidth: 800,
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                      child: ListView.separated(
                        itemCount: categories.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final cat = categories[index];
                          return Card(
                            child: ListTile(
                              leading: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: AppColors.primary
                                      .withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  Icons.label_outline,
                                  color: AppColors.primary,
                                ),
                              ),
                              title: Text(cat.name,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium),
                              onTap: isAdmin ? () => _openDialog(cat) : null,
                              trailing: isAdmin
                                  ? IconButton(
                                      icon: const Icon(Icons.delete_outline,
                                          color: AppColors.danger),
                                      onPressed: () => _delete(cat),
                                    )
                                  : const Icon(Icons.lock_outline,
                                      size: 18,
                                      color: AppColors.textMuted),
                            ),
                          );
                        },
                      ),
                    ),
            ),
    );
  }
}
