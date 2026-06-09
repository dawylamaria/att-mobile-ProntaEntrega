import 'package:prontaentrega/core/session.dart';
import 'package:prontaentrega/module/custumer/custumer.model.dart';
import 'package:prontaentrega/module/custumer/custumer.service.dart';

class CustumerController {
  CustumerController._();

  static final CustumerService _service = CustumerService();

  static Future<List<CustumerModel>> listAll() => _service.listAll();

  static Future<CustumerModel> getCurrent() async {
    final id = Session.userId;
    if (id == null || id.isEmpty) throw 'Sessão inválida.';
    return _service.getById(id);
  }

  static Future<CustumerModel> updateProfile({
    required String name,
    required String email,
    required String phoneNumber,
    required String address,
    required String cnpj,
  }) async {
    if (name.trim().isEmpty) throw 'Informe o nome.';
    if (email.trim().isEmpty) throw 'Informe o e-mail.';

    final current = await getCurrent();
    final updated = current.copyWith(
      name: name.trim(),
      email: email.trim(),
      phoneNumber: phoneNumber.trim(),
      address: address.trim(),
      cnpj: cnpj.trim(),
    );
    final saved = await _service.update(updated);
    Session.userName = saved.name;
    return saved;
  }
}
