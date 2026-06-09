class Session {
  Session._();

  static String? token;
  static String? userType;
  static String? userId;
  static String? userName;

  static bool get isLogged => token != null && token!.isNotEmpty;

  static void clear() {
    token = null;
    userType = null;
    userId = null;
    userName = null;
  }
}
