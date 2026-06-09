import 'package:prontaentrega/core/session.dart';
import 'package:prontaentrega/module/headquarters/headquarters.model.dart';
import 'package:prontaentrega/module/headquarters/headquarters.service.dart';

class HeadquartersController {
  HeadquartersController._();

  static final HeadquartersService _service = HeadquartersService();

  static Future<HeadquartersModel> create({
    required String name,
    required double deliveryCost,
    required String address,
  }) async {
    if (name.trim().isEmpty) throw 'Informe o nome da sede.';
    if (address.trim().isEmpty) throw 'Informe o endereço da sede.';

    return _service.create(
      HeadquartersModel(
        name: name.trim(),
        deliveryCost: deliveryCost,
        address: address.trim(),
        distributorId: Session.userId,
      ),
    );
  }

  static Future<List<HeadquartersModel>> listMine() {
    return _service.listAll(distributorId: Session.userId);
  }

  static Future<List<HeadquartersModel>> listAll() => _service.listAll();

  static Future<HeadquartersModel> getById(String id) => _service.getById(id);

  static Future<void> update({
    required String id,
    required String name,
    required double deliveryCost,
    required String address,
  }) async {
    if (id.trim().isEmpty) throw 'ID inválido.';
    if (name.trim().isEmpty) throw 'Informe o nome da sede.';
    if (address.trim().isEmpty) throw 'Informe o endereço.';

    await _service.update(
      HeadquartersModel(
        id: id,
        name: name.trim(),
        deliveryCost: deliveryCost,
        address: address.trim(),
        distributorId: Session.userId,
      ),
    );
  }

  static Future<void> delete(String id) => _service.delete(id);
}
