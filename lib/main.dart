import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'core/app_theme.dart';
import 'core/constants.dart';
import 'core/routes.dart';
import 'services/auth_service.dart';
import 'services/firestore_service.dart';
import 'services/notification_service.dart';
import 'services/secure_storage_service.dart';
import 'services/storage_service.dart';
import 'services/stripe_payment_service.dart';
import 'viewmodels/admin_viewmodel.dart';
import 'viewmodels/auth_viewmodel.dart';
import 'viewmodels/branding_viewmodel.dart';
import 'viewmodels/ciudadano_viewmodel.dart';
import 'viewmodels/dependencias_viewmodel.dart';
import 'viewmodels/reportes_viewmodel.dart';
import 'viewmodels/theme_viewmodel.dart';
import 'views/auth_gate.dart';

/// Manejador de mensajes push con la app en segundo plano o cerrada.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Variables de entorno (.env)
  try {
    await dotenv.load(fileName: '.env');
  } catch (e) {
    debugPrint('No se pudo cargar .env: $e');
  }

  // 2. Firebase (usa android/app/google-services.json)
  await Firebase.initializeApp();
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  // 3. Formatos de fecha/moneda en español de México
  await initializeDateFormatting('es_MX');

  // 4. Stripe (Modo Prueba) y notificaciones
  await StripePaymentService.init();
  await NotificationService.instance.init();

  // 5. Servicios y tema persistido
  final secure = SecureStorageService();
  final themeVm = ThemeViewModel(secure);
  await themeVm.load();

  runApp(TalaApp(
    authService: AuthService(),
    firestoreService: FirestoreService(),
    storageService: StorageService(),
    stripeService: StripePaymentService(),
    secureStorage: secure,
    themeViewModel: themeVm,
  ));
}

class TalaApp extends StatelessWidget {
  const TalaApp({
    super.key,
    required this.authService,
    required this.firestoreService,
    required this.storageService,
    required this.stripeService,
    required this.secureStorage,
    required this.themeViewModel,
  });

  final AuthService authService;
  final FirestoreService firestoreService;
  final StorageService storageService;
  final StripePaymentService stripeService;
  final SecureStorageService secureStorage;
  final ThemeViewModel themeViewModel;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AuthService>.value(value: authService),
        Provider<FirestoreService>.value(value: firestoreService),
        Provider<StorageService>.value(value: storageService),
        Provider<StripePaymentService>.value(value: stripeService),
        ChangeNotifierProvider<ThemeViewModel>.value(value: themeViewModel),
        ChangeNotifierProvider(create: (_) => AuthViewModel(authService, firestoreService, secureStorage)),
        ChangeNotifierProvider(create: (_) => BrandingViewModel(firestoreService, storageService, authService)),
        ChangeNotifierProvider(create: (_) => AdminViewModel(firestoreService, authService, storageService)),
        ChangeNotifierProvider(create: (_) => CiudadanoViewModel(firestoreService, authService, stripeService)),
        ChangeNotifierProvider(create: (_) => ReportesViewModel(firestoreService, storageService, authService)),
        ChangeNotifierProvider(create: (_) => DependenciasViewModel(firestoreService, storageService, authService)),
      ],
      child: Consumer<ThemeViewModel>(
        builder: (context, theme, _) => MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: theme.mode,
          home: const AuthGate(),
          onGenerateRoute: AppRoutes.onGenerateRoute,
        ),
      ),
    );
  }
}
