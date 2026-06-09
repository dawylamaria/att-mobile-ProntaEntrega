import 'package:prontaentrega/core/session.dart';
import 'package:prontaentrega/module/product/product.model.dart';
import 'package:prontaentrega/module/product/product.service.dart';

class ProductController {
  ProductController._();

  static final ProductService _service = ProductService();

  static Future<ProductModel> create({
    required String name,
    required String headquartersId,
    required String categoryId,
    required int minimumPurchase,
    required double value,
    required int quantity,
  }) async {
    if (name.trim().isEmpty) throw 'Informe o nome do produto.';
    if (minimumPurchase < 1) throw 'A quantidade mínima deve ser ≥ 1.';
    if (value <= 0) throw 'Informe um valor válido.';
    if (quantity < 0) throw 'Quantidade inválida.';

    return _service.create(
      ProductModel(
        name: name.trim(),
        categoryId: categoryId,
        headquartersId: headquartersId,
        distributorId: Session.userId,
        minimumPurchase: minimumPurchase,
        value: value,
        quantity: quantity,
        status: ProductStatus.pendente,
      ),
    );
  }

  static Future<List<ProductModel>> listByHeadquarters(String hqId) =>
      _service.list(headquartersId: hqId);

  static Future<List<ProductModel>> listByCategory(String categoryId) =>
      _service.list(categoryId: categoryId);

  static Future<List<ProductModel>> listAll() => _service.list();

  static Future<List<ProductModel>> listApproved() =>
      _service.list(status: ProductStatus.aprovado);

  static Future<List<ProductModel>> listPending() =>
      _service.list(status: ProductStatus.pendente);

  static Future<List<ProductModel>> listMineByStatus(String? status) =>
      _service.list(distributorId: Session.userId, status: status);

  static Future<List<ProductModel>> listMine() =>
      _service.list(distributorId: Session.userId);

  static Future<ProductModel> getById(String id) => _service.getById(id);

  static Future<void> update({
    required String id,
    required String name,
    required String headquartersId,
    required String categoryId,
    required int minimumPurchase,
    required double value,
    required int quantity,
  }) async {
    if (name.trim().isEmpty) throw 'Informe o nome do produto.';
    if (minimumPurchase < 1) throw 'A quantidade mínima deve ser ≥ 1.';
    if (value <= 0) throw 'Informe um valor válido.';
    if (quantity < 0) throw 'Quantidade inválida.';

    final current = await _service.getById(id);
    await _service.update(
      ProductModel(
        id: id,
        name: name.trim(),
        categoryId: categoryId,
        headquartersId: headquartersId,
        distributorId: Session.userId,
        minimumPurchase: minimumPurchase,
        value: value,
        quantity: quantity,
        status: current.status,
        approvalReason: current.approvalReason,
      ),
    );
  }

  static Future<ProductModel> approve(ProductModel product) async {
    if (product.id == null) throw 'Produto sem ID.';
    return _service.update(product.copyWith(
      status: ProductStatus.aprovado,
      approvalReason: '',
    ));
  }

  static Future<ProductModel> reject(ProductModel product, String reason) async {
    if (product.id == null) throw 'Produto sem ID.';
    if (reason.trim().isEmpty) throw 'Informe o motivo da reprovação.';
    return _service.update(product.copyWith(
      status: ProductStatus.reprovado,
      approvalReason: reason.trim(),
    ));
  }

  static Future<void> delete(String id) => _service.delete(id);
}
