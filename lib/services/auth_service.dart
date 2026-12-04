class AuthService {
  static const String _kasirUsername = 'kasir';
  static const String _kasirPassword = 'kasir123';
  static const String _ownerUsername = 'owner';
  static const String _ownerPassword = 'owner123';

  static String currentUsername = '';
  static String currentRole = '';
  static String namaKasir = '';
  static String noTeleponKasir = '';
  static String alamatKasir = '';

  static bool login(String username, String password, String role) {
    final valid = role == 'Owner'
        ? username == _ownerUsername && password == _ownerPassword
        : username == _kasirUsername && password == _kasirPassword;

    if (valid) {
      currentUsername = username;
      currentRole = role;
    }
    return valid;
  }

  static void logout() {
    currentUsername = '';
    currentRole = '';
    namaKasir = '';
    noTeleponKasir = '';
    alamatKasir = '';
  }
}
