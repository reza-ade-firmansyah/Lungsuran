import 'package:flutter/foundation.dart';

import 'repository.dart';

/// Status global: profil pengguna yang sedang login dan jumlah isi keranjang.
class AppState extends ChangeNotifier {
  AppState._() {
    sb.auth.onAuthStateChange.listen((_) => refresh());
  }

  static final AppState I = AppState._();

  Map<String, dynamic>? profile;
  int cartCount = 0;

  bool get loggedIn => sb.auth.currentUser != null;
  bool get isAdmin => profile?['role'] == 'admin';
  String get email => sb.auth.currentUser?.email ?? '';

  String get name {
    final n = (profile?['name'] as String?)?.trim() ?? '';
    return n.isNotEmpty ? n : (email.isNotEmpty ? email : 'Pengguna');
  }

  Future<void> refresh() async {
    try {
      profile = await Repo.myProfile();
      cartCount = await Repo.cartCount();
    } catch (_) {
      profile = null;
      cartCount = 0;
    }
    notifyListeners();
  }

  Future<void> refreshCart() async {
    try {
      cartCount = await Repo.cartCount();
    } catch (_) {}
    notifyListeners();
  }
}
