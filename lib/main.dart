import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:provider/provider.dart';

import 'admin/providers/admin_auth_provider.dart';
import 'providers/customer_auth_provider.dart';
import 'core/routing/app_router.dart';
import 'core/theme/app_theme.dart';
import 'firebase_options.dart';
import 'providers/cart_provider.dart';
import 'providers/catalog_provider.dart';
import 'services/admin_service.dart';
import 'services/catalog_service.dart';
import 'services/customer_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  usePathUrlStrategy();
  var firebaseAvailable = false;
  String? firebaseError;
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    firebaseAvailable = true;
  } on FirebaseException catch (error) {
    firebaseError = error.message ?? error.code;
  }

  final adminAuthProvider = AdminAuthProvider(
    service: AdminService(firebaseAvailable: firebaseAvailable),
    firebaseAvailable: firebaseAvailable,
  );
  final customerService = CustomerService(firebaseAvailable: firebaseAvailable);
  final customerAuthProvider = CustomerAuthProvider(
    service: customerService,
    firebaseAvailable: firebaseAvailable,
  );
  await adminAuthProvider.initialize();
  await customerAuthProvider.initialize();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(
          create: (_) => CatalogProvider(
            service: CatalogService(firebaseAvailable: firebaseAvailable),
            firebaseError: firebaseError,
          )..load(),
        ),
        ChangeNotifierProvider.value(value: adminAuthProvider),
        Provider.value(value: customerService),
        ChangeNotifierProvider.value(value: customerAuthProvider),
      ],
      child: const ChuplundunApp(),
    ),
  );
}

class ChuplundunApp extends StatefulWidget {
  const ChuplundunApp({super.key});

  @override
  State<ChuplundunApp> createState() => _ChuplundunAppState();
}

class _ChuplundunAppState extends State<ChuplundunApp> {
  late final router = AppRouter.create(context.read<AdminAuthProvider>());

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Chuplundun',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: router,
    );
  }
}
