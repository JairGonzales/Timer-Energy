// main.dart - Versión corregida SIN SUPABASE

import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
// import 'package:supabase_flutter/supabase_flutter.dart'; // <-- ELIMINADO
import 'package:permission_handler/permission_handler.dart'; // Se mantiene para permisos

// Importaciones de tus pantallas y lógicas
import 'screens/login_screen.dart';
import 'utils/app_colors.dart';
import 'screens/home_logica.dart';
import 'screens/fcm_handler.dart';
import 'screens/notification_service.dart'; // <-- IMPORTANTE: PARA LA NOTIFICACIÓN LOCAL

// === GLOBAL NAVIGATOR KEY ===
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();

  print("Manejando mensaje en segundo plano: ${message.messageId}");
  print("Data del mensaje en segundo plano: ${message.data}");

  if (message.notification != null) {
    FCMHandler.showLocalNotification(
      title: message.notification?.title ?? 'Nueva Notificación',
      body: message.notification?.body ?? 'Tienes un nuevo mensaje.',
      payload: message.data['route'] ?? null,
    );
  } else if (message.data.isNotEmpty) {
    FCMHandler.showLocalNotification(
      title: message.data['notification_title'] ?? 'Nuevo Mensaje',
      body:
          message.data['notification_body'] ?? 'Has recibido un nuevo mensaje.',
      payload: message.data['route'] ?? null,
    );
  }
}

// === FUNCIÓN PARA SOLICITAR PERMISOS DEL SISTEMA ===
Future<void> _requestSystemPermissions() async {
  print('Solicitando permisos del sistema...');

  final messaging = FirebaseMessaging.instance;
  NotificationSettings settings = await messaging.requestPermission(
    alert: true,
    announcement: false,
    badge: true,
    carPlay: false,
    criticalAlert: false,
    provisional: false,
    sound: true,
  );
  print('Estado de permisos de notificación: ${settings.authorizationStatus}');
  if (settings.authorizationStatus == AuthorizationStatus.authorized ||
      settings.authorizationStatus == AuthorizationStatus.provisional) {
    print('Permiso de notificación concedido o provisional.');
  } else {
    print('Permiso de notificación denegado o no determinado.');
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Inicialización de Firebase
  await Firebase.initializeApp();

  // 2. Inicialización del servicio de Notificaciones Local/FCM
  await NotificationService.initializeNotifications(); // Inicializa el plugin local
  await FCMHandler.initNotifications(); // Inicializa listeners de Firebase

  await _requestSystemPermissions();
  
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => HomeLogica()) 
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();

    // *** Manejo de mensajes FCM en primer plano (Foreground) ***
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('FCM: Mensaje en primer plano recibido: ${message.messageId}');

      if (message.notification != null) {
        FCMHandler.showLocalNotification(
          title: message.notification?.title ?? 'Nueva Notificación',
          body: message.notification?.body ?? 'Tienes un nuevo mensaje.',
          payload: message.data['route'] ?? null,
        );
      } else if (message.data.isNotEmpty) {
        FCMHandler.showLocalNotification(
          title: message.data['notification_title'] ?? 'Nuevo Mensaje',
          body: message.data['notification_body'] ??
              'Has recibido un nuevo mensaje.',
          payload: message.data['route'] ?? null,
        );
      }
    });

    // Se eliminó la lógica de Supabase.auth aquí
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      title: 'Messenger Platinet',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: AppColors.primarySwatch,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      
      // La aplicación SIEMPRE inicia en LoginScreen.
      home: LoginScreen(), 
      
      routes: {
        '/loginScreen': (context) => LoginScreen(),
      },
    );
  }
}