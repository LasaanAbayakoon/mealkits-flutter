import 'package:flutter/material.dart';
import '../services/mock_auth_service.dart';


class FreshBiteHeader extends StatelessWidget implements PreferredSizeWidget {
  const FreshBiteHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: const Text(
        'FreshBite',
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      backgroundColor: Colors.green[800],
      foregroundColor: Colors.white,
      actions: [
        Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu),
            onPressed: () => Scaffold.of(context).openEndDrawer(),
          ),
        ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}


class FreshBiteDrawer extends StatelessWidget {
  const FreshBiteDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(color: Colors.green),
            child: Text(
              'Menu',
              style: TextStyle(color: Colors.white, fontSize: 24),
            ),
          ),
          ListTile(
            title: const Text('Home'),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.pushReplacementNamed(context, '/home');
            },
          ),
          ListTile(
            title: const Text('Landing Page'),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.pushReplacementNamed(context, '/');
            },
          ),
          ListTile(
            title: const Text('About Us'),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.pushReplacementNamed(context, '/about');
            },
          ),
          ListTile(
            title: const Text('Meals'),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.pushReplacementNamed(context, '/products');
            },
          ),
          ListTile(
            title: const Text('Cart'),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.pushReplacementNamed(context, '/cart');
            },
          ),
          ListTile(
            title: const Text('Logout'),
            textColor: Colors.red,
            onTap: () async {
              // Logout the user and redirect to landing page
              await MockAuthService().logout();
              Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
            },
          ),
        ],
      ),
    );
  }
}


class FreshBiteScaffold extends StatelessWidget {
  final Widget body;
  final bool showDrawer;

  const FreshBiteScaffold({
    super.key,
    required this.body,
    this.showDrawer = true,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const FreshBiteHeader(),
      endDrawer: showDrawer ? const FreshBiteDrawer() : null,
      body: body,
    );
  }
}
