// Archivo: lib/screens/login_screen.dart

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http; // Importamos http
import 'dart:convert'; // Importamos convert
import 'package:firebase_messaging/firebase_messaging.dart';

import '../widgets/custom_text_field.dart';
import '../widgets/custom_button.dart';
// import 'register_screen.dart'; // Eliminado
import 'home_screen.dart';
import '../utils/app_styles.dart';
import 'dart:async';
import 'dart:math';

class LoginScreen extends StatefulWidget {
  LoginScreen({Key? key}) : super(key: key);

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  
  final TextEditingController _deviceIdController = TextEditingController(); // El campo principal

  // Variables para la animación (Sin cambios)
  double _currentSpreadRadius = 4.0;
  double _currentBlurRadius = 20.0;
  Color _rayColor = Colors.cyan.shade300;
  double _shaderShift = 0.0; 
  Timer? _timer;
  final Random _random = Random();

  // --- NUEVAS VARIABLES PARA HOJAS ---
  final int _leafCount = 85; 
  List<double> _leafX = []; 
  List<double> _leafY = []; 
  List<double> _leafSize = []; 
  List<double> _leafCycle = []; 
  
  void _initializeLeaves() {
    for (int i = 0; i < _leafCount; i++) {
      _leafX.add(_random.nextDouble() * 350 + 20); 
      _leafY.add(_random.nextDouble() * 750 + 50); 
      _leafSize.add(20.0 + _random.nextDouble() * 50.0); 
      _leafCycle.add(_random.nextDouble() * 2.0); 
    }
  }
  // --- FIN DE NUEVAS VARIABLES PARA HOJAS ---

  @override
  void initState() {
    super.initState();
    _initializeLeaves(); 
    _startLightningAnimation(); 
  }

  @override
  void dispose() {
    _timer?.cancel();
    _deviceIdController.dispose(); 
    super.dispose();
  }

  void _startLightningAnimation() {
    const double _growthSpeed = 0.02;
    
    _timer = Timer.periodic(const Duration(milliseconds: 60), (timer) { 
      if (mounted) {
        setState(() {
          // Lógica del logo (Sin cambios)
          _currentSpreadRadius = 5.0 + _random.nextDouble() * 5.0; 
          _currentBlurRadius = 20.0 + _random.nextDouble() * 30.0; 
          double r = _random.nextDouble();
          if (r > 0.8) _rayColor = Colors.lightBlue.shade300;
          else if (r > 0.6) _rayColor = Colors.cyan.shade300;
          else if (r > 0.4) _rayColor = Colors.white; 
          else _rayColor = Colors.blue.shade800; 
          _shaderShift += 0.025; 
          if (_shaderShift > 1.0) _shaderShift = 0.0;
          
          // Lógica de las hojas (CRECIMIENTO Y RESPAWN)
          for (int i = 0; i < _leafCount; i++) {
            _leafCycle[i] += _growthSpeed; 
            
            // Si el ciclo termina (alcanza 2.0), reseteamos su posición y ciclo
            if (_leafCycle[i] >= 2.0) { 
              _leafCycle[i] = 0.0; 
              _leafX[i] = _random.nextDouble() * 350 + 20; 
              _leafY[i] = _random.nextDouble() * 750 + 50; 
              _leafSize[i] = 20.0 + _random.nextDouble() * 50.0; 
            }
          }
        });
      }
    });
  }

  // Lógica de Login (CON PRINTS)
  void _login() async {
    if (_formKey.currentState!.validate()) {
      
      final deviceId = _deviceIdController.text.trim(); 

      // 1. URL de la API para LEER datos (Login)
      final loginUrl = Uri.parse(
        'https://timerenergy-api-88-bebcbshuddbhc0hj.eastus2-01.azurewebsites.net/api/getDatos?id=$deviceId&ilike=true'
      );

      print('--- INICIANDO LOGIN ---'); 
      print('LOGIN: ID de Perfil a buscar: $deviceId'); 
      print('LOGIN: Llamando a la API de verificación: $loginUrl'); 


      try {
        // 2. Intentamos hacer login (ver si el ID existe)
        final httpResponse = await http.get(loginUrl).timeout(const Duration(seconds: 5));
        
        print('LOGIN: Respuesta HTTP Código: ${httpResponse.statusCode}'); 

        if (!mounted) return; 

        if (httpResponse.statusCode == 200) {
          // ¡ÉXITO! La API encontró el ID.
          
          // --- REGISTRO DEL TOKEN ---
          _registerFCMToken(deviceId); 
          // --- FIN DE REGISTRO DEL TOKEN ---

          if (!mounted) return;
          
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => HomeScreen(userId: deviceId), 
            ),
          );

        } else if (httpResponse.statusCode == 404) {
          // ¡NO ENCONTRADO!
          ScaffoldMessenger.of(context).showSnackBar(
           const SnackBar(
              content: Text(
                'ID de Perfil no encontrado. Verifica que esté escrito correctamente.',
              ),
            ),
          );
        } else {
          // Otro error (500, 401, etc.)
          print('LOGIN ERROR: Cuerpo de la respuesta: ${httpResponse.body}'); 
          throw Exception('Error de la API: ${httpResponse.statusCode}');
        }

      } catch (error) {
        // Error de red, timeout, etc.
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Ocurrió un error de conexión: $error'),
          ),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor, completa todos los campos correctamente'),
        ),
      );
    }
  }

  // Lógica de registrar token (CORREGIDA)
  Future<void> _registerFCMToken(String userId) async {
    try {
      String? fcmToken = await FirebaseMessaging.instance.getToken();
      if (fcmToken == null) {
        print('FCM: No se pudo obtener el token FCM.'); 
        return;
      }
      
      final url = Uri.parse(
        'https://timerenergy-api-88-bebcbshuddbhc0hj.eastus2-01.azurewebsites.net/api/registerFCMToken'
        // ENVIAMOS DATOS EN LA URL (QUERY STRING)
        + '?user_id=$userId&fcm_token=$fcmToken' 
      );
      
      // ELIMINAMOS LA CONSTRUCCIÓN DEL BODY Y EL HEADERS INNECESARIO
      print('FCM: Llamando a la API de registro...'); 
      print('FCM: URL Completa: $url'); 

      // ⚠️ ¡CORRECCIÓN FINAL! Quitamos el header Content-Type para evitar el error 400.
      final httpResponse = await http.post(
        url,
        // headers: { 'Content-Type': 'application/json' }, <-- ELIMINADO
        body: null, // Aseguramos que el cuerpo sea nulo
      );

      print('FCM: Respuesta HTTP Código: ${httpResponse.statusCode}'); 
      if (httpResponse.statusCode == 200) {
        print('FCM: Token FCM registrado en Azure con éxito.'); 
      } else {
        print('FCM ERROR: Respuesta del servidor (detalles): ${httpResponse.body}'); 
      }

    } catch (e) {
      print('FCM EXCEPCIÓN: $e'); 
    }
  }


  // Widget helper para crear un ícono de hoja (Sin cambios)
  Widget _buildLeafIcon(int index) {
    final double cycle = _leafCycle[index];
    final double scale = cycle <= 1.0 ? cycle : 1.0; 
    final double opacity = cycle <= 1.0 ? 0.7 : 0.7 - (cycle - 1.0) * 0.7; 

    return Positioned(
      left: _leafX[index], 
      top: _leafY[index], 
      child: Opacity(
        opacity: opacity.clamp(0.0, 0.7), 
        child: Transform.rotate(
          angle: index.toDouble() * 0.5,
          child: Transform.scale(
            scale: scale,
            child: Icon(
              Icons.eco, 
              size: _leafSize[index], 
              color: Colors.lightGreen.shade400,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Definimos el helper dentro del build
    Widget _buildLeafIcon(int index) {
      final double cycle = _leafCycle[index];
      final double scale = cycle <= 1.0 ? cycle : 1.0; 
      final double opacity = cycle <= 1.0 ? 0.7 : 0.7 - (cycle - 1.0) * 0.7; 

      return Positioned(
        left: _leafX[index], 
        top: _leafY[index], 
        child: Opacity(
          opacity: opacity.clamp(0.0, 0.7), 
          child: Transform.rotate(
            angle: index.toDouble() * 0.5,
            child: Transform.scale(
              scale: scale,
              child: Icon(
                Icons.eco, 
                size: _leafSize[index], 
                color: Colors.lightGreen.shade400,
              ),
            ),
          ),
        ),
      );
    }
    
    return Scaffold(
      appBar: AppBar(
        title: const Text(''), 
        centerTitle: true,
        backgroundColor: Colors.blue, 
        elevation: 0, 
      ),
      
      body: Stack(
        children: [
          
          // HOJAS DINÁMICAS 
          ...List.generate(_leafCount, (index) => _buildLeafIcon(index)),

          // CONTENIDO PRINCIPAL (Centrado)
          Center(
            child: SingleChildScrollView(
              padding: AppStyles.screenPadding,
              child: ConstrainedBox( 
                constraints: const BoxConstraints(maxWidth: 300.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 20), 

                      // LOGO CON ANIMACIÓN 
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 120),
                        curve: Curves.linear,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: _rayColor.withOpacity(0.9),
                              blurRadius: _currentBlurRadius,
                              spreadRadius: _currentSpreadRadius,
                            ),
                            BoxShadow(
                              color: Colors.white.withOpacity(0.9),
                              blurRadius: _currentBlurRadius / 5,
                              spreadRadius: _currentSpreadRadius / 4,
                            ),
                          ],
                        ),
                        child: ShaderMask(
                          shaderCallback: (Rect bounds) {
                            return LinearGradient(
                              colors: [
                                Colors.cyan.withOpacity(0.5),
                                Colors.lightBlue.shade700.withOpacity(0.8),
                                Colors.cyan.withOpacity(0.5),
                              ],
                              stops: [
                                0.0 + _shaderShift,
                                0.5 + _shaderShift,
                                1.0 + _shaderShift
                              ],
                              tileMode: TileMode.repeated,
                            ).createShader(bounds);
                          },
                          blendMode: BlendMode.overlay, 
                          child: Image.asset(
                            'assets/images/logo.png', 
                            height: 300,
                          ),
                        ),
                      ),
                      const SizedBox(height: 40),

                      // CustomTextField for ID de Perfil
                      CustomTextField(
                        controller: _deviceIdController,
                        labelText: 'ID de Perfil', 
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Por favor, ingresa tu ID de Perfil';
                          }
                          return null;
                        },
                      ),
                      
                      const SizedBox(height: 15),
                      Text(
                        'Este es el identificador único de tu dispositivo (ej: "test_user").',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 30),

                      // CustomButton
                      CustomButton(
                        text: 'Iniciar sesión',
                        onPressed: _login,
                      ),
                      
                      const SizedBox(height: 30),

                      // Botón de registro eliminado
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ), 
    );
  }
}