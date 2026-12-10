import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_constants.dart';
import '../../core/routing/app_routes.dart';

class PublicSideDrawer extends StatelessWidget {
  const PublicSideDrawer({required this.onAboutTap, super.key});

  final VoidCallback onAboutTap;

  @override
  Widget build(BuildContext context) {
    final router = GoRouter.of(context);
    return Drawer(
      width: 300,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
              child: Row(
                children: [
                  Image.asset(
                    'assets/images/chuplundun_logo.png',
                    width: 48,
                    height: 48,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => const Icon(
                      Icons.lunch_dining,
                      color: AppConstants.primary,
                      size: 40,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      AppConstants.businessName,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.storefront_outlined),
              title: const Text('Chuplundun'),
              subtitle: const Text('Acceso superadmin'),
              onTap: () {
                Navigator.of(context).pop();
                router.push(AppRoutes.adminLogin);
              },
            ),
            ListTile(
              leading: const Icon(Icons.person_outline),
              title: const Text('Cliente'),
              subtitle: const Text('Registro con Google'),
              onTap: () {
                Navigator.of(context).pop();
                router.push(AppRoutes.customer);
              },
            ),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('Nosotros'),
              onTap: () {
                Navigator.of(context).pop();
                onAboutTap();
              },
            ),
          ],
        ),
      ),
    );
  }
}
