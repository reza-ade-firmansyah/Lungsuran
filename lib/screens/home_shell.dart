import 'package:flutter/material.dart';

import '../app_state.dart';
import 'auth_screens.dart';
import 'cart_screen.dart';
import 'catalog_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'sell_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.I,
      builder: (context, _) {
        final app = AppState.I;
        final pages = <Widget>[
          const HomeScreen(),
          const CatalogScreen(),
          app.loggedIn
              ? const SellScreen()
              : const LoginPrompt(message: 'Masuk untuk mulai menjual barang thrift-mu.'),
          app.loggedIn
              ? const CartScreen()
              : const LoginPrompt(message: 'Masuk untuk melihat keranjang belanjamu.'),
          const ProfileScreen(),
        ];
        return Scaffold(
          body: pages[_index],
          bottomNavigationBar: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: (i) => setState(() => _index = i),
            destinations: [
              const NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home),
                  label: 'Beranda'),
              const NavigationDestination(
                  icon: Icon(Icons.grid_view_outlined),
                  selectedIcon: Icon(Icons.grid_view_rounded),
                  label: 'Katalog'),
              const NavigationDestination(
                  icon: Icon(Icons.storefront_outlined),
                  selectedIcon: Icon(Icons.storefront),
                  label: 'Jual'),
              NavigationDestination(
                icon: Badge(
                  isLabelVisible: app.cartCount > 0,
                  label: Text('${app.cartCount}'),
                  child: const Icon(Icons.shopping_bag_outlined),
                ),
                selectedIcon: Badge(
                  isLabelVisible: app.cartCount > 0,
                  label: Text('${app.cartCount}'),
                  child: const Icon(Icons.shopping_bag),
                ),
                label: 'Keranjang',
              ),
              const NavigationDestination(
                  icon: Icon(Icons.person_outline),
                  selectedIcon: Icon(Icons.person),
                  label: 'Profil'),
            ],
          ),
        );
      },
    );
  }
}
