import 'package:flutter/material.dart';
import 'package:prontaentrega/core/app_theme.dart';
import 'package:prontaentrega/core/session.dart';
import 'package:prontaentrega/module/auth/auth.controller.dart';
import 'package:prontaentrega/module/auth/pages/home.page.dart';
import 'package:prontaentrega/module/category/pages/category_list.page.dart';
import 'package:prontaentrega/module/distributor/pages/distributor_profile.page.dart';
import 'package:prontaentrega/module/distributor/pages/product_history.page.dart';
import 'package:prontaentrega/module/headquarters/pages/headquarters_list.page.dart';
import 'package:prontaentrega/module/order/pages/order_list.page.dart';

class DistributorShellPage extends StatefulWidget {
  const DistributorShellPage({super.key});

  @override
  State<DistributorShellPage> createState() => _DistributorShellPageState();
}

class _DistributorShellPageState extends State<DistributorShellPage> {
  int _index = 0;

  final _pages = const [
    HeadquartersListPage(),
    OrderListPage(),
    ProductHistoryPage(),
  ];

  Future<void> _logout() async {
    await AuthController.logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const HomePage()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final titles = ['Minhas sedes', 'Pedidos recebidos', 'Histórico de produtos'];
    return Scaffold(
      appBar: AppBar(title: Text(titles[_index])),
      drawer: _drawer(),
      body: _pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            selectedIcon: Icon(Icons.storefront),
            label: 'Sedes',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Pedidos',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history),
            label: 'Histórico',
          ),
        ],
      ),
    );
  }

  Widget _drawer() {
    return Drawer(
      backgroundColor: Colors.white,
      child: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.navy, Color(0xFF13476A)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: AppColors.primary.withValues(alpha: 0.2),
                    child: const Icon(Icons.local_shipping_rounded,
                        color: Colors.white),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    Session.userName ?? 'Distribuidora',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    'Conta de distribuidora',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.75),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            ListTile(
              leading: const Icon(Icons.category_outlined),
              title: const Text('Categorias'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const CategoryListPage(),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.person_outline),
              title: const Text('Meu perfil'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const DistributorProfilePage(),
                  ),
                ).then((_) => setState(() {}));
              },
            ),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Sair'),
              onTap: _logout,
            ),
          ],
        ),
      ),
    );
  }
}
