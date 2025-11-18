// Archivo: lib/services/notification_service.dart

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/material.dart';

// Instancia global del plugin
final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

class NotificationService {
  // Variable estática para controlar si la notificación de bienvenida ya se mostró.
  // Se reinicia a 'false' cada vez que la aplicación se cierra y se vuelve a abrir.
  static bool _welcomeNotificationShown = false;

  // Lista estática para almacenar las notificaciones que se muestran en la UI de NotificacionScreen
  static List<String> uiNotifications = [];

  // --- 1. Inicialización (Sintaxis v19.0.0) ---
  static Future<void> initializeNotifications() async {
    
    // Requiere un ícono para Android (usaremos el launcher por defecto si no tienes uno específico)
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher'); 
        
    // Configuración para iOS/macOS (Darwin)
    const DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings(
          requestAlertPermission: true,
          requestBadgePermission: true,
          requestSoundPermission: true,
        );

    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );

    // Inicializar con el callback requerido en la versión 19.0.0
    await flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        // Esta función se llama si el usuario toca la notificación
        print('Notificación tocada con payload: ${response.payload}');
      },
    );
  }

  // --- 2. Lógica de Notificación y Persistencia ---
  static Future<void> showWelcomeNotification() async {
    
    const String welcomeMessage = 'Estamos monitoreando en tiempo real a nuestro equipo Timer Energy.';
    
    // A. Control de Sesión: Si el banner ya se mostró, solo asegura que el mensaje esté en la lista y sale.
    if (_welcomeNotificationShown) {
      _addToUiList(welcomeMessage);
      return; 
    }

    // --- B. LÓGICA DE NOTIFICACIÓN LOCAL (Banner) ---
    const int notificationId = 100;

    // Ícono: ic_stat_enchufe debe ser una imagen PNG blanca y transparente en
    // android/app/src/main/res/drawable/
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      'time_energy_channel_id',
      'Alertas de Time Energy',
      channelDescription: 'Notificaciones sobre el estado y alertas de consumo',
      importance: Importance.max,
      priority: Priority.high,
      icon: 'ic_stat_enchufe', // <-- Ícono solicitado (Asegúrate de crearlo)
    );
    
    const NotificationDetails platformChannelSpecifics =
        NotificationDetails(android: androidPlatformChannelSpecifics);

    const String title = 'Time Energy Monitoreando';
    const String body = welcomeMessage;

    // Mostramos la notificación local (el banner)
    await flutterLocalNotificationsPlugin.show(
      notificationId,
      title,
      body,
      platformChannelSpecifics,
      payload: 'welcome_alert',
    );

    // C. Marcamos como mostrada y agregamos a la lista UI
    _welcomeNotificationShown = true;
    _addToUiList(body);
  }
  
  // Función interna para agregar el mensaje a la lista de la UI
  static void _addToUiList(String message) {
    // Formato [HH:MM] Mensaje
    final formattedMessage = '⚠️ [${DateTime.now().toLocal().toString().substring(11, 16)}] $message';
    
    // Lógica para el mensaje de monitoreo:
    if (message.contains('monitoreando')) {
        // Solo agregamos el mensaje de bienvenida/monitoreo si NO existe ya en la lista
        bool alreadyExists = uiNotifications.any((item) => item.contains('monitoreando'));
        if (!alreadyExists) {
            uiNotifications.insert(0, formattedMessage);
        }
    } else {
        // Para alertas reales (ej. de consumo), siempre se agrega
        uiNotifications.insert(0, formattedMessage);
    }
  }

  // Función de ejemplo para agregar otras alertas de consumo real
  static void addRealAlert(String message) {
      final formattedMessage = '⚡️ [${DateTime.now().toLocal().toString().substring(11, 16)}] Alerta: $message';
      uiNotifications.insert(0, formattedMessage);
  }
}