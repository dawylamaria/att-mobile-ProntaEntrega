import 'package:prontaentrega/module/admin/admin.model.dart';
import 'package:prontaentrega/module/admin/admin.service.dart';

class AdminController {
  AdminController._();

  static final AdminService _service = AdminService();

  static Future<AdminModel?> getByUsername(String username) =>
      _service.getByUsername(username);
}
