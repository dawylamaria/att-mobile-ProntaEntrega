import 'package:prontaentrega/module/category/category.model.dart';
import 'package:prontaentrega/module/category/category.service.dart';

class CategoryController {
  CategoryController._();

  static final CategoryService _service = CategoryService();

  static String _normalize(String value) => value.trim().toLowerCase();

  static Future<CategoryModel> create({required String name}) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) throw 'Informe o nome.';

    final existing = await listAll();
    final normalized = _normalize(trimmed);
    final dup = existing.where((c) => _normalize(c.name) == normalized).toList();
    if (dup.isNotEmpty) {
      throw 'Já existe uma categoria com esse nome.';
    }

    return _service.create(CategoryModel(name: trimmed));
  }

  static Future<List<CategoryModel>> listAll() async {
    final all = await _service.listAll();
    all.sort((a, b) =>
        a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return all;
  }

  static Future<void> update({
    required String id,
    required String name,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) throw 'Informe o nome.';

    final existing = await _service.listAll();
    final normalized = _normalize(trimmed);
    final dup = existing
        .where((c) => c.id != id && _normalize(c.name) == normalized)
        .toList();
    if (dup.isNotEmpty) {
      throw 'Já existe uma categoria com esse nome.';
    }

    await _service.update(CategoryModel(id: id, name: trimmed));
  }

  static Future<void> delete(String id) => _service.delete(id);
}
