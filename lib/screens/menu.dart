// Archivo: lib/screens/menu.dart
import 'package:flutter/material.dart';

// Importamos las pantallas necesarias
import 'home_screen.dart';
import 'login_screen.dart'; // Para la opción 'Salir'

// Definición de colores para replicar el estilo de la imagen
const Color _menuBackgroundColor = Color(0xFF141926);
const Color _primaryBlueColor = Color(0xFF42A5F5);
const Color _secondaryTextColor = Colors.white70;

class MenuScreen extends StatelessWidget {
  final String userId; // Recibimos el userId
  final int currentIndex; // Recibimos el índice actual

  const MenuScreen({
    super.key,
    required this.userId,
    required this.currentIndex, // Inicializamos ambos
  });

  // Widget para construir cada elemento del menú
  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color iconColor = _secondaryTextColor,
    Color titleColor = _secondaryTextColor,
    int index = -1, // Índice al que debe navegar
  }) {
    // Determinamos si este es el elemento actualmente seleccionado
    bool isHighlighted = index == currentIndex;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      color: isHighlighted ? _menuBackgroundColor.withOpacity(0.1) : null,
      child: ListTile(
        leading: Icon(
          icon,
          color:
              isHighlighted
                  ? Colors.cyanAccent
                  : iconColor, // Cambiamos el color si es el seleccionado
          size: 28,
        ),
        title: Text(
          title,
          style: TextStyle(
            color:
                isHighlighted
                    ? Colors.cyanAccent
                    : titleColor, // Cambiamos el color si es el seleccionado
            fontSize: 18,
            fontWeight: FontWeight.normal,
          ),
        ),
        onTap: onTap,
      ),
    );
  }

  // Función genérica para navegar a una nueva pestaña de HomeScreen
  void _navigateToNewTab(BuildContext context, int index) {
    // Si ya estamos en esa pestaña, solo cerramos el Drawer
    if (index == currentIndex) {
      Navigator.pop(context);
      return;
    }

    // Navegamos y reemplazamos la ruta, forzando la apertura de la nueva pestaña
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder:
            (context) => HomeScreen(
              userId: userId,
              initialIndex: index, // <-- PASAMOS EL ÍNDICE CORRECTO
            ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Container(
        color: _menuBackgroundColor,
        child: Column(
          children: <Widget>[
            // --- Título de la Aplicación (Header) ---
            Container(
              height: 120.0,
              width: double.infinity,
              decoration: BoxDecoration(color: _primaryBlueColor),
              child: const Padding(
                padding: EdgeInsets.only(top: 60.0, bottom: 20.0),
                child: Center(
                  child: Text(
                    'Time Energy',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),

            // --- Lista de Opciones de Menú (Sección Scrollable) ---
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: <Widget>[
                  // 1. Consumo (Índice 0)
                  _buildMenuItem(
                    icon: Icons.flash_on,
                    title: 'Consumo',
                    index: 0,
                    onTap: () => _navigateToNewTab(context, 0),
                  ),

                  // 2. Pagos (Índice 1)
                  _buildMenuItem(
                    icon: Icons.monetization_on_outlined,
                    title: 'Pagos',
                    index: 1,
                    onTap: () => _navigateToNewTab(context, 1),
                  ),

                  // 3. Histórico (Índice 2)
                  _buildMenuItem(
                    icon: Icons.bar_chart,
                    title: 'Histórico',
                    index: 2,
                    onTap: () => _navigateToNewTab(context, 2),
                  ),

                  // 4. Problemas / Soporte (Índice 3)
                  _buildMenuItem(
                    icon: Icons.warning_amber_outlined,
                    title: 'Problemas',
                    index: 3,
                    onTap: () => _navigateToNewTab(context, 3),
                  ),

                  // 5. Configuración (Sin índice de navegación principal)
                  _buildMenuItem(
                    icon: Icons.settings_outlined,
                    title: 'Configuración',
                    onTap: () {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Navegando a Configuración..."),
                        ),
                      );
                    },
                  ),

                  const Divider(color: Colors.white12, height: 20),

                  // 6. Salir
                  _buildMenuItem(
                    icon: Icons.logout,
                    title: 'Salir',
                    titleColor: Colors.redAccent,
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (context) => LoginScreen()),
                        (Route<dynamic> route) => false,
                      );
                    },
                  ),

                  // ===================================
                  // --- IMAGEN DE "TIENDAS" Y VERSIÓN (AJUSTADO) ---
                  // ===================================
                  Padding(
                    // Padding general. El 'top' es para separarlo un poco del botón "Salir"
                    padding: const EdgeInsets.only(
                      top: 10.0,
                      left: 16.0,
                      right: 16.0,
                      bottom: 8.0,
                    ),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start, // Alineado a la izquierda
                      children: [
                        // Imagen centrada
                        Center(
                          child: Image.asset(
                            'assets/images/tiendas.png',
                            fit: BoxFit.contain,
                            width: 200,
                            height: 100,
                          ),
                        ),

                        const SizedBox(
                          height: 10,
                        ), // Más espacio entre imagen y texto (10.0)
                        // --- TEXTO DE VERSIÓN ---
                        const Text(
                          'Versión 2.0.03',
                          style: TextStyle(
                            color: _secondaryTextColor,
                            fontSize: 14, // Letras más grandes
                          ),
                        ),

                        const SizedBox(
                          height: 5,
                        ), // Espacio entre los dos textos
                        // --- CORREO ELECTRÓNICO ---
                        const Text(
                          'timerenergy@gmail.com',
                          style: TextStyle(
                            color: _secondaryTextColor,
                            fontSize: 14, // Letras más grandes
                          ),
                        ),
                      ],
                    ),
                  ),

                  // --- FIN DE IMAGEN Y VERSIÓN ---
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
