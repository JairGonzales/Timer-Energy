// lib/screens/fcm_handler.dart

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart'; // Para defaultTargetPlatform
// import 'package:shared_preferences/shared_preferences.dart'; // <-- CAMBIO: Eliminado
// import 'package:supabase_flutter/supabase_flutter.dart'; // <-- CAMBIO: Eliminado
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/material.dart'; // Importa esto para WidgetsBinding y GlobalKey
import '../main.dart'; // Importa main.dart para acceder a navigatorKey

// --- FUNCIÓN TOP-LEVEL PARA MANEJAR LA RESPUESTA DE NOTIFICACIÓN EN SEGUNDO PLANO ---
// (Esta función se queda igual)
@pragma(
  'vm:entry-point',
) 
void notificationTapBackground(NotificationResponse notificationResponse) {
  debugPrint(
    'Local Notification Tapped (Background/Terminated - Top-level): ${notificationResponse.payload}',
  );
  if (notificationResponse.payload != null &&
      notificationResponse.payload!.isNotEmpty) {
    if (navigatorKey.currentState != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        navigatorKey.currentState!.pushNamed(notificationResponse.payload!);
      });
    } else {
      debugPrint(
        'navigatorKey.currentState es null, no se pudo navegar en segundo plano.',
      );
    }
  }
}

class FCMHandler {
  // --- CAMBIO: Eliminamos las claves y variables de Supabase ---
  // static const String _fcmTokenKey = 'fcmToken'; 

  static final FlutterLocalNotificationsPlugin
  _flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

  /// Inicializa la configuración para las notificaciones locales y los listeners de FCM.
  ///
  /// **Debe llamarse una vez al inicio de la aplicación** (e.g., en `main.dart`).
  static Future<void> initNotifications() async {
    // --- 1. Configuración de flutter_local_notifications (Sin cambios) ---
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const DarwinInitializationSettings
    initializationSettingsIOS = DarwinInitializationSettings(
      requestAlertPermission:
          false, 
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    const InitializationSettings initializationSettings =
        InitializationSettings(
          android: initializationSettingsAndroid,
          iOS: initializationSettingsIOS,
        );

    await _flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (
        NotificationResponse notificationResponse,
      ) async {
        debugPrint(
          'Local Notification Tapped (Foreground): ${notificationResponse.payload}',
        );
        if (notificationResponse.payload != null &&
            notificationResponse.payload!.isNotEmpty) {
          if (navigatorKey.currentState != null) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              navigatorKey.currentState!.pushNamed(
                notificationResponse.payload!,
              );
            });
          }
        }
      },
      onDidReceiveBackgroundNotificationResponse:
          notificationTapBackground, // Referencia a la función top-level
    );

    // Solicitar permisos de notificación para iOS (para flutter_local_notifications)
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      await _flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
          >()
          ?.requestPermissions(alert: true, badge: true, sound: true);
    }

    // --- 2. Manejo de mensajes FCM (Listeners) ---
    // (Esta parte se queda igual, solo escucha y muestra)
    
    // Manejar mensajes cuando la aplicación está en primer plano
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint(
        'FCM Message received (Foreground): ${message.notification?.title}',
      );
      if (message.notification != null) {
        showLocalNotification(
          title: message.notification!.title ?? 'Notificación',
          body: message.notification!.body ?? '',
          payload:
              message.data['route'], 
        );
      }
    });

    // Manejar la interacción con la notificación cuando la aplicación está en segundo plano
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      debugPrint(
        'FCM Message opened app (Background): ${message.notification?.title}',
      );
      if (message.data['route'] != null && navigatorKey.currentState != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          navigatorKey.currentState!.pushNamed(message.data['route']);
        });
      }
    });

    // Manejar la interacción con la notificación cuando la aplicación está terminada
    RemoteMessage? initialMessage =
        await FirebaseMessaging.instance.getInitialMessage();
    if (initialMessage != null) {
      debugPrint(
        'FCM initial message (Terminated): ${initialMessage.notification?.title}',
      );
      if (initialMessage.data['route'] != null &&
          navigatorKey.currentState != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          navigatorKey.currentState!.pushNamed(initialMessage.data['route']);
        });
      }
    }

    // --- 3. CAMBIO: ¡ELIMINADO! ---
    // Ya no manejamos el token aquí.
    // await handleFCMToken(); 
  }

  /// Muestra una notificación local (Sin cambios)
  static Future<void> showLocalNotification({
    required String title,
    required String body,
    String? payload,
  }) async {
    const AndroidNotificationDetails
    androidPlatformChannelSpecifics = AndroidNotificationDetails(
      'your_channel_id', // ¡Cámbialo por uno significativo!
      'Your Channel Name', 
      channelDescription:
          'Channel for general notifications', 
      importance: Importance.max, 
      priority: Priority.high, 
      ticker:
          'ticker', 
    );
    const NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
    );

    await _flutterLocalNotificationsPlugin.show(
      0, 
      title,
      body,
      platformChannelSpecifics,
      payload: payload, 
    );
  }

  // ==========================================================
  // <-- CAMBIO: TODAS LAS FUNCIONES DE MANEJO DE TOKEN FUERON ELIMINADAS
  // ==========================================================
  
  // static Future<String?> _getToken() async { ... } // ¡ELIMINADO!
  // static Future<String?> _getLocalFCMToken() async { ... } // ¡ELIMINADO!
  // static Future<void> _saveLocalFCMToken(String token) async { ... } // ¡ELIMINADO!
  // static Future<void> sendTokenToSupabase(String token) async { ... } // ¡ELIMINADO!
  // static Future<void> handleFCMToken() async { ... } // ¡ELIMINADO!
  // static Future<void> resendTokenOnLogin() async { ... } // ¡ELIMINADO!

}