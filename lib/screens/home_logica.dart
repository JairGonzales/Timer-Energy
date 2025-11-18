// Archivo: lib/screens/home_logica.dart

import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:http/http.dart' as http;

// Definimos los posibles estados del dispositivo para que el UI pueda reaccionar
enum DeviceState {
  loading,
  connectedActive,
  disconnected, // CAMBIO: Eliminamos connectedIdle
}

class HomeLogica extends ChangeNotifier {
  // --- VARIABLES DE ESTADO PRIVADAS ---
  bool _isLoading = true;
  String _actualUserId = '';
  double _consumption = 0.0;
  double _dailyConsumption = 0.0;
  double _projection = 0.0; // Potencia (Watts)

  DateTime _lastSuccessfulUpdate = DateTime.now().subtract(const Duration(hours: 100)); 

  // --- TIMERS ---
  Timer? _pollingTimer;

  // --- NOTIFICACIONES ---
  late FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin;

  // --- GETTERS PÚBLICOS ---
  bool get isLoading => _isLoading;
  double get consumption => _consumption;
  double get dailyConsumption => _dailyConsumption;
  double get projection => _projection;

  bool get isCurrentlyConnected {
    const maxAge = Duration(seconds: 30);
    // CAMBIO: Si la potencia es CERO O la hora es antigua, devuelve FALSE
    return _projection > 0.5 && DateTime.now().difference(_lastSuccessfulUpdate) < maxAge;
  }

  // ✅ GETTER PRINCIPAL: Determina el estado del dispositivo
  DeviceState get deviceStatus {
    // 1. Estado de carga inicial 
    if (_isLoading) return DeviceState.loading; 

    // 2. Estado de Desconexión (Fallo de tiempo O Cero Consumo)
    const maxAge = Duration(seconds: 30);
    if (_projection <= 0.5 || DateTime.now().difference(_lastSuccessfulUpdate) > maxAge) {
      return DeviceState.disconnected; // ROJO
    }

    // 3. Estado de actividad
    return DeviceState.connectedActive; // VERDE
  }
  // --- FIN GETTER PRINCIPAL ---


  // --- INICIALIZADOR ---
  void init(String userId) {
    // Inicialización de notificaciones...
    _flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const InitializationSettings initializationSettings =
        InitializationSettings(android: initializationSettingsAndroid);
    _flutterLocalNotificationsPlugin.initialize(initializationSettings);

    _fetchData(userId);

    // Iniciar el "polling" 
    _pollingTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (!_isDisposed) { 
        _fetchData(userId);
      } else {
        timer.cancel();
      }
    });
  }

  // --- LÓGICA DE DATOS (_fetchData) ---
  Future<void> _fetchData(String userId) async {
    
    final url = Uri.parse(
        'https://timerenergy-api-88-bebcbshuddbhc0hj.eastus2-01.azurewebsites.net/api/getDatos?id=$userId&ilike=true');

    try {
      final httpResponse =
          await http.get(url).timeout(const Duration(seconds: 10)); // Tiempo aumentado

      if (httpResponse.statusCode == 200) {
        final newStats = jsonDecode(httpResponse.body);
        
        final String? lastUpdateStr = newStats['ultima_actualizacion'] as String?;
        
        if (lastUpdateStr != null) {
          _actualUserId = newStats['user_id'];
          _consumption = (newStats['energia'] as num? ?? 0.0).toDouble();
          _dailyConsumption = (newStats['corriente'] as num? ?? 0.0).toDouble();
          _projection = (newStats['potencia'] as num? ?? 0.0).toDouble();
          
          _lastSuccessfulUpdate = DateTime.parse(lastUpdateStr).toLocal(); 
        }

        if (_isLoading) {
          _isLoading = false;
        }

      } else { 
        print("Error HTTP: ${httpResponse.statusCode}");
        
        // Si el servidor devuelve un error, marcamos la última actualización como antigua
        _lastSuccessfulUpdate = DateTime.now().subtract(const Duration(hours: 1));
        if (_isLoading) _isLoading = false; 
      }
    } catch (error) {
      // Falla de red (Timeout)
      print("Error en _fetchData (red): $error");
      _lastSuccessfulUpdate = DateTime.now().subtract(const Duration(hours: 1));
      if (_isLoading) _isLoading = false;
    }

    if (!_isDisposed) {
      notifyListeners();
    }
  }

  // --- LIMPIEZA ---
  bool _isDisposed = false;

  @override
  void dispose() {
    print("Disposing HomeLogica...");
    _isDisposed = true;
    _pollingTimer?.cancel();
    super.dispose();
  }
}