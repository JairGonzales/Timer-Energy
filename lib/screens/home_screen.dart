// Archivo: lib/screens/home_screen.dart

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; 

// Tus importaciones
import 'bottom_navigation_bar.dart';
import 'support_screen.dart';
import 'menu.dart';
import 'payment_screen.dart';
import 'history_screen.dart';
import 'home_logica.dart'; // Importamos nuestra lógica

// Extensión de compatibilidad
extension HomeLogicaConnectionExt on HomeLogica {
  // El getter depende de la lógica de tiempo y consumo
  bool get isCurrentlyConnected => deviceStatus != DeviceState.disconnected;
}

// Usar DeviceState definido en home_logica.dart para evitar duplicados

// =================================================================
// PANTALLA DE CONSUMO (CONECTADA A HomeLogica)
// =================================================================

class ConsumptionScreen extends StatefulWidget {
  final String userId; 
  const ConsumptionScreen({Key? key, required this.userId}) : super(key: key);

  @override
  _ConsumptionScreenState createState() => _ConsumptionScreenState();
}

class _ConsumptionScreenState extends State<ConsumptionScreen>
    with TickerProviderStateMixin {
      
  // --- VARIABLES DE UI ---
  late AnimationController _slideController;
  late Animation<Offset> _slideAnimation;
  late PageController _pageController;
  late AnimationController _pulseController;
  late Animation<double> _scaleAnimation;

  // Lista de tips (sin cambios)
  final List<Map<String, dynamic>> _tips = [
    {
      'icon': Icons.lightbulb_outline,
      'title': 'Apaga luces innecesarias',
      'description': 'Reduce hasta un 20% tu consumo...',
    },
    {
      'icon': Icons.electrical_services,
      'title': 'Usa electrodomésticos eficientes',
      'description': 'Elige aparatos con etiqueta A+++...',
    },
    {
      'icon': Icons.power_off,
      'title': 'Desconecta cargadores',
      'description': 'Consumen energía "fantasma"...',
    },
    {
      'icon': Icons.thermostat,
      'title': 'Ajusta el termostato',
      'description': 'Baja 1°C en invierno para ahorrar 7%...',
    },
    {
      'icon': Icons.water_drop,
      'title': 'Optimiza el uso de agua caliente',
      'description': 'Duchas cortas y lava a bajas temperaturas...',
    },
  ];

  int _currentTipIndex = 0;

  // --- CONSTANTES DE UI ---
  final double maxConsumption = 500;
  final String unit = 'kWh';
  // --- FIN DE CONSTANTES ---

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    context.read<HomeLogica>().init(widget.userId);
  }

  // Función para inicializar las animaciones (sin cambios)
  void _initializeAnimations() {
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _slideController, curve: Curves.easeOut));
    _slideController.forward();

    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    )..repeat(reverse: true);

    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _pageController = PageController();
    _pageController.addListener(() {
      if (_pageController.page != null) {
        setState(() {
          _currentTipIndex = _pageController.page!.round();
        });
      }
    });
  }

  @override
  void dispose() {
    _slideController.dispose();
    _pulseController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  // Nuevo widget helper de estado
  Widget _buildConnectionStatus(DeviceState status) {
    String text;
    Color color;
    IconData icon;

    switch (status) {
      case DeviceState.loading:
          text = 'VERIFICANDO CONEXIÓN...';
          color = Colors.blueGrey;
          icon = Icons.sync;
          break;
      case DeviceState.connectedActive:
          text = 'CONECTADO y ACTIVO';
          color = Colors.green.shade600;
          icon = Icons.check_circle_outline;
          break;
      case DeviceState.disconnected:
          // ESTADO ROJO para CERO CONSUMO O DESCONEXIÓN
          text = 'DISPOSITIVO DESCONECTADO';
          color = Colors.red.shade600; 
          icon = Icons.error_outline;
          break;
      default: // Para cualquier otro estado desconocido
          text = 'ESTADO DESCONOCIDO';
          color = Colors.yellow.shade800;
          icon = Icons.warning_amber;
          break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), 
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: Colors.white,
            size: 16, 
          ),
          const SizedBox(width: 4), 
          Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 10, 
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<HomeLogica>(
      builder: (context, logica, child) {
        
        // Muestra "Cargando..."
        if (logica.isLoading) {
          return Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF1E1E2F), Color(0xFF0F1419)],
              ),
            ),
            child: const Center(
              child: CircularProgressIndicator(color: Colors.lightBlue),
            ),
          );
        }

        // Tu UI normal (ahora con datos de 'logica')
        double progressValue = logica.consumption / maxConsumption;

        return Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF1E1E2F), Color(0xFF0F1419)],
              stops: [0.0, 1.0],
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                top: 50,
                left: 20,
                child: Opacity(
                    opacity: 0.1,
                    child: Icon(Icons.bolt, color: Colors.lightBlue, size: 60)),
              ),
              Positioned(
                bottom: 100,
                right: 30,
                child: Opacity(
                    opacity: 0.1,
                    child:
                        Icon(Icons.flash_on, color: Colors.lightBlue, size: 50)),
              ),
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: SlideTransition(
                    position: _slideAnimation,
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          // 1. GRÁFICO PRINCIPAL
                          Container(
                            width: 250, 
                            padding: const EdgeInsets.all(15), 
                            decoration: BoxDecoration(
                              color: const Color(0xFF1B263B),
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.3),
                                  blurRadius: 10,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                // Indicador de estado
                                _buildConnectionStatus(logica.deviceStatus), 
                                const SizedBox(height: 20),
                                
                                const Icon(Icons.flash_on,
                                    color: Colors.lightBlue, size: 40), 
                                const SizedBox(height: 5), 
                                const Text(
                                  'Consumo Total',
                                  style: TextStyle(
                                    color: Colors.lightBlue,
                                    fontSize: 18, 
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 15), 
                                Stack(
                                  alignment: Alignment.center,
                                  children: <Widget>[
                                    SizedBox(
                                      width: 180, 
                                      height: 180, 
                                      child: CircularProgressIndicator(
                                        value: progressValue,
                                        strokeWidth: 20, 
                                        backgroundColor: Colors.white12,
                                        valueColor:
                                            const AlwaysStoppedAnimation<Color>(
                                                Color(0xFF00BFFF)),
                                      ),
                                    ),
                                    ScaleTransition(
                                      scale: _scaleAnimation,
                                      child: Text(
                                        '${logica.consumption.toStringAsFixed(2)} $unit',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 32, 
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10), 
                                const Text(
                                  'Monitorea tu consumo eléctrico en tiempo real',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 12, 
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),

                          // 3. TARJETA DE "Potencia" (MOVIDA ARRIBA)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(20),
                            margin: const EdgeInsets.symmetric(horizontal: 10),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1B263B).withOpacity(0.8),
                              borderRadius: BorderRadius.circular(15),
                              border: Border.all(
                                  color: Colors.lightBlue.withOpacity(0.3)),
                            ),
                            child: Column(
                              children: [
                                const Icon(Icons.trending_up,
                                    color: Colors.lightBlue, size: 30),
                                const SizedBox(height: 5),
                                const Text(
                                  'Potencia Actual',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold),
                                ),
                                Text(
                                  '${logica.projection.toStringAsFixed(2)} W',
                                  style: const TextStyle(
                                      color: Colors.lightBlue,
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 5),
                                const Text(
                                  'Consumo en Watts',
                                  style: TextStyle(
                                      color: Colors.white70, fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),

                          // 2. TARJETA DE "Corriente" (MOVIMIENTO ABAJO)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(20),
                            margin: const EdgeInsets.symmetric(horizontal: 10),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1B263B).withOpacity(0.8),
                              borderRadius: BorderRadius.circular(15),
                              border: Border.all(
                                  color: Colors.lightBlue.withOpacity(0.3)),
                            ),
                            child: Column(
                              children: [
                                const Icon(Icons.today,
                                    color: Colors.lightBlue, size: 30),
                                const SizedBox(height: 5),
                                const Text(
                                  'Corriente Actual',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold),
                                ),
                                Text(
                                  '${logica.dailyConsumption.toStringAsFixed(2)} A',
                                  style: const TextStyle(
                                      color: Colors.lightBlue,
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 5),
                                const Text(
                                  'Consumo en Amperes',
                                  style: TextStyle(
                                      color: Colors.white70, fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 30),

                          // 4. CARRUSEL DE TIPS (Se queda igual)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 10),
                                child: Text(
                                  'Tips para Ahorrar Energía',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 15),
                              SizedBox(
                                height: 150,
                                child: PageView.builder(
                                  controller: _pageController,
                                  itemCount: _tips.length,
                                  itemBuilder: (context, index) {
                                    final tip = _tips[index];
                                    return Container(
                                      width: double.infinity,
                                      margin: const EdgeInsets.symmetric(
                                          horizontal: 10),
                                      padding: const EdgeInsets.all(15),
                                      decoration: BoxDecoration(
                                        color: Colors.lightBlue.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(15),
                                        border: Border.all(
                                            color: Colors.lightBlue
                                                .withOpacity(0.3)),
                                      ),
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            tip['icon'] as IconData,
                                            color: Colors.yellow,
                                            size: 30,
                                          ),
                                          const SizedBox(height: 10),
                                          Text(
                                            tip['title'] as String,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                            ),
                                            textAlign: TextAlign.center,
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            tip['description'] as String,
                                            style: TextStyle(
                                                color: Colors.white70,
                                                fontSize: 12),
                                            textAlign: TextAlign.center,
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(height: 10),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 10),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children:
                                      List.generate(_tips.length, (index) {
                                    return Container(
                                      width: 8,
                                      height: 8,
                                      margin: const EdgeInsets.symmetric(
                                          horizontal: 4),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(4),
                                        color: _currentTipIndex == index
                                            ? Colors.lightBlue
                                            : Colors.white24,
                                      ),
                                    );
                                  }),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 40),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      }, // <-- Fin del builder de Consumer
    );
  }
}

// =================================================================
// HOME SCREEN (EL NAVEGADOR PRINCIPAL)
// =================================================================
// (Esta parte no necesita ningún cambio)

class HomeScreen extends StatefulWidget {
  // Recibe el ID de Perfil desde LoginScreen
  final String userId;
  final int initialIndex; 
  const HomeScreen({Key? key, required this.userId, this.initialIndex = 0}) : super(key: key);

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  final Color _appBarColor = Colors.blue;
  final Color _appBackgroundColor = const Color(0xFF1E1E2F);

  // Lista de pantallas
  late final List<Widget> _screens;

  final List<String> _titles = [
    'Time Energy',
    'Time Energy',
    'Time Energy',
    'Time Energy',
  ];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex; // Tomamos el índice inicial
    // Inicializa la lista de pantallas aquí
    _screens = [
      ConsumptionScreen(
          userId: widget.userId), // <-- Pasa el ID a ConsumptionScreen
      const PaymentScreen(),
      const HistoryScreen(),
      SupportScreen(),
    ];
  }

  void _onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: MenuScreen(userId: widget.userId, currentIndex: _currentIndex),
      appBar: AppBar(
        title: Text(_titles[_currentIndex]),
        centerTitle: true,
        backgroundColor: _appBarColor,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications),
            onPressed: () {
                // Navegación a la nueva pantalla de notificaciones
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const NotificacionScreen()),
                );
            },
          ),
        ],
        toolbarHeight: kToolbarHeight + 5, 
      ),
      body: _screens[_currentIndex],
      bottomNavigationBar: MyBottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onTabTapped,
        backgroundColor: _appBackgroundColor,
      ),
    );
  }
}

// Simple notifications screen used by the AppBar action
class NotificacionScreen extends StatelessWidget {
  const NotificacionScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notificaciones'),
        centerTitle: true,
        backgroundColor: _HomeScreenState()._appBarColor,
      ),
      backgroundColor: const Color(0xFF1E1E2F),
      body: const Center(
        child: Text(
          'No hay notificaciones',
          style: TextStyle(color: Colors.white70, fontSize: 16),
        ),
      ),
    );
  }
}