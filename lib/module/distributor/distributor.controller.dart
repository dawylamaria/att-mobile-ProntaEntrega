import 'package:prontaentrega/core/session.dart';
import 'package:prontaentrega/module/distributor/distributor.model.dart';
import 'package:prontaentrega/module/distributor/distributor.service.dart';

class DistributorController {
  DistributorController._();

  static final DistributorService _service = DistributorService();

  static Future<List<DistributorModel>> listAll() => _service.listAll();

  static Future<DistributorModel> getById(String id) => _service.getById(id);

  static Future<DistributorModel> getCurrent() async {
    final id = Session.userId;
    if (id == null || id.isEmpty) throw 'Sessão inválida.';
    return _service.getById(id);
  }

  static Future<DistributorModel> updateProfile({
    required String name,
    required String email,
    required String phoneNumber,
    required String cnpj,
    required int deliveryDays,
  }) async {
    if (name.trim().isEmpty) throw 'Informe o nome.';
    if (email.trim().isEmpty) throw 'Informe o e-mail.';
    if (deliveryDays < 0) throw 'Dias inválidos.';

    final current = await getCurrent();
    final updated = current.copyWith(
      name: name.trim(),
      email: email.trim(),
      phoneNumber: phoneNumber.trim(),
      cnpj: cnpj.trim(),
      deliveryDays: deliveryDays,
    );
    final saved = await _service.update(updated);
    Session.userName = saved.name;
    return saved;
  }

  static Future<DistributorModel> updateDeliveryDays(int days) async {
    if (days <= 0) throw 'Informe um valor maior que zero.';
    final current = await getCurrent();
    return _service.update(current.copyWith(deliveryDays: days));
  }
}
