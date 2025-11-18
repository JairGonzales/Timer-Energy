// Archivo: lib/screens/notificacion_screen.dart

import 'package:flutter/material.dart';
import '../utils/app_styles.dart'; 
import 'notification_service.dart'; // <-- Importamos el servicio

class NotificacionScreen extends StatefulWidget {
  const NotificacionScreen({Key? key}) : super(key: key);

  @override
  State<NotificacionScreen> createState() => _NotificacionScreenState();
}

class _NotificacionScreenState extends State<NotificacionScreen> {
  
  @override
  void initState() {
    super.initState();
    
    // ** PUNTO CLAVE: Inicia el ciclo de notificación/persistencia **
    // Esto mostrará el banner (solo una vez por sesión) y agregará el mensaje a la lista.
    NotificationService.showWelcomeNotification();
    
    // Forzamos un redibujado de la UI después de un pequeño retraso
    Future.delayed(const Duration(milliseconds: 50), () {
      if (mounted) {
        setState(() {}); 
      }
    });
  }
  
  @override
  Widget build(BuildContext context) {
    const Color _appBackgroundColor = Color(0xFF1E1E2F);
    
    // Leemos la lista de alertas del servicio.
    final List<String> alerts = NotificationService.uiNotifications;
    
    return Scaffold(
      backgroundColor: _appBackgroundColor,
      
      // *** IMPORTANTE: ELIMINADO EL APPBAR ***
      // La barra superior es proporcionada por el HomeScreen para mantener la barra inferior visible.
      
      body: alerts.isEmpty
          ? Center(
              child: Padding(
                padding: AppStyles.screenPadding,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(
                      Icons.notifications_active_outlined,
                      color: Colors.yellow,
                      size: 60,
                    ),
                    SizedBox(height: 20),
                    Text(
                      'No hay alertas recientes.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      '(El ESP32 debe superar los límites de consumo para ver alertas.)',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white54,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : ListView.builder(
              padding: AppStyles.screenPadding.copyWith(top: 10),
              itemCount: alerts.length,
              itemBuilder: (context, index) {
                final alertMessage = alerts[index];
                
                // Determina si es el mensaje de bienvenida o una alerta real.
                final isWelcomeMessage = alertMessage.contains('monitoreando');
                
                return Card(
                  margin: const EdgeInsets.only(bottom: 15),
                  color: const Color(0xFF1B263B), 
                  elevation: 5,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(
                        color: isWelcomeMessage ? Colors.lightBlue.withOpacity(0.5) : Colors.red.withOpacity(0.5), 
                        width: 0.5),
                  ),
                  child: ListTile(
                    leading: Icon(
                      isWelcomeMessage ? Icons.info_outline : Icons.bolt,
                      color: isWelcomeMessage ? Colors.yellow : Colors.red,
                    ),
                    title: Text(
                      alertMessage,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                        fontSize: 14,
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}