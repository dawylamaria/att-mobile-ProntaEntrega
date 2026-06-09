import 'package:prontaentrega/core/session.dart';
import 'package:prontaentrega/module/admin/admin.service.dart';
import 'package:prontaentrega/module/auth/auth.service.dart';
import 'package:prontaentrega/module/custumer/custumer.model.dart';
import 'package:prontaentrega/module/custumer/custumer.service.dart';
import 'package:prontaentrega/module/distributor/distributor.model.dart';
import 'package:prontaentrega/module/distributor/distributor.service.dart';

class AuthController {
  AuthController._();

  static final AuthService _auth = AuthService();
  static final CustumerService _custumers = CustumerService();
  static final DistributorService _distributors = DistributorService();
  static final AdminService _admins = AdminService();

  static String? _extractToken(Map<String, dynamic> data) {
    for (final key in ['token', 'access_token', 'access']) {
      final value = data[key];
      if (value is String && value.isNotEmpty) return value;
    }
    return null;
  }

  static Future<void> registerCustumer({
    required String name,
    required String username,
    required String email,
    required String phoneNumber,
    required String address,
    required String cnpj,
    required String password,
    required String confirmPassword,
    required bool agreement,
  }) async {
    if (!agreement) {
      throw 'É necessário aceitar os termos.';
    }
    if (password != confirmPassword) {
      throw 'As senhas não conferem.';
    }

    final authResponse = await _auth.register(
      name: name,
      username: username,
      email: email,
      phoneNumber: phoneNumber,
      password: password,
      confirmPassword: confirmPassword,
      agreement: agreement,
    );

    final token = _extractToken(authResponse);
    if (token == null) {
      throw 'Token não retornado pela API de segurança.';
    }
    Session.token = token;

    final created = await _custumers.create(
      CustumerModel(
        name: name,
        username: username,
        email: email,
        phoneNumber: phoneNumber,
        address: address,
        cnpj: cnpj,
        agreementTermsOfUsePrivacyPolicy: agreement,
      ),
    );

    Session.userType = 'custumer';
    Session.userId = created.id;
    Session.userName = created.name;
  }

  static Future<void> registerDistributor({
    required String name,
    required String username,
    required String email,
    required String phoneNumber,
    required String cnpj,
    required String password,
    required String confirmPassword,
    required bool agreement,
    int deliveryDays = 0,
  }) async {
    if (!agreement) {
      throw 'É necessário aceitar os termos.';
    }
    if (password != confirmPassword) {
      throw 'As senhas não conferem.';
    }

    final authResponse = await _auth.register(
      name: name,
      username: username,
      email: email,
      phoneNumber: phoneNumber,
      password: password,
      confirmPassword: confirmPassword,
      agreement: agreement,
    );

    final token = _extractToken(authResponse);
    if (token == null) {
      throw 'Token não retornado pela API de segurança.';
    }
    Session.token = token;

    final created = await _distributors.create(
      DistributorModel(
        name: name,
        username: username,
        email: email,
        phoneNumber: phoneNumber,
        cnpj: cnpj,
        agreementTermsOfUsePrivacyPolicy: agreement,
        deliveryDays: deliveryDays,
      ),
    );

    Session.userType = 'distributor';
    Session.userId = created.id;
    Session.userName = created.name;
  }

  static Future<LoginResult> login({
    required String login,
    required String password,
  }) async {
    final response = await _auth.login(login: login, password: password);
    final token = _extractToken(response);
    if (token == null) {
      throw 'Token não retornado pela API de segurança.';
    }
    Session.token = token;

    final admin = await _admins.getByUsername(login);
    if (admin != null) {
      Session.userType = 'admin';
      Session.userId = admin.id;
      Session.userName = admin.name;
      return LoginResult.admin();
    }

    final custumer = await _custumers.getByUsername(login);
    if (custumer != null) {
      Session.userType = 'custumer';
      Session.userId = custumer.id;
      Session.userName = custumer.name;
      return LoginResult.custumer();
    }

    final distributor = await _distributors.getByUsername(login);
    if (distributor != null) {
      Session.userType = 'distributor';
      Session.userId = distributor.id;
      Session.userName = distributor.name;
      return LoginResult.distributor(distributor.deliveryDays);
    }

    Map<String, dynamic> profile;
    try {
      profile = await _auth.me();
    } catch (_) {
      profile = {'username': login};
    }
    return LoginResult.incomplete(profile);
  }

  static Future<void> completeAsCustumer({
    required String name,
    required String username,
    required String email,
    required String phoneNumber,
    required String address,
    required String cnpj,
  }) async {
    final created = await _custumers.create(
      CustumerModel(
        name: name.trim(),
        username: username.trim(),
        email: email.trim(),
        phoneNumber: phoneNumber.trim(),
        address: address.trim(),
        cnpj: cnpj.trim(),
        agreementTermsOfUsePrivacyPolicy: true,
      ),
    );
    Session.userType = 'custumer';
    Session.userId = created.id;
    Session.userName = created.name;
  }

  static Future<int> completeAsDistributor({
    required String name,
    required String username,
    required String email,
    required String phoneNumber,
    required String cnpj,
    required int deliveryDays,
  }) async {
    final created = await _distributors.create(
      DistributorModel(
        name: name.trim(),
        username: username.trim(),
        email: email.trim(),
        phoneNumber: phoneNumber.trim(),
        cnpj: cnpj.trim(),
        agreementTermsOfUsePrivacyPolicy: true,
        deliveryDays: deliveryDays,
      ),
    );
    Session.userType = 'distributor';
    Session.userId = created.id;
    Session.userName = created.name;
    return created.deliveryDays;
  }

  static Future<void> logout() async {
    try {
      await _auth.logout();
    } catch (_) {}
    Session.clear();
  }
}

class LoginResult {
  final String? role;
  final int deliveryDays;
  final bool needsProfile;
  final Map<String, dynamic> profile;

  const LoginResult._({
    this.role,
    this.deliveryDays = 0,
    this.needsProfile = false,
    this.profile = const {},
  });

  factory LoginResult.custumer() => const LoginResult._(role: 'custumer');
  factory LoginResult.distributor(int deliveryDays) =>
      LoginResult._(role: 'distributor', deliveryDays: deliveryDays);
  factory LoginResult.admin() => const LoginResult._(role: 'admin');
  factory LoginResult.incomplete(Map<String, dynamic> profile) =>
      LoginResult._(needsProfile: true, profile: profile);
}
