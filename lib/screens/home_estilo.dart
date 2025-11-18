// lib/screens/home_estilo.dart
import 'package:flutter/material.dart';

class HomeEstilo {
  // --- PALETA DE COLORES ---
  static const Color primaryColor = Color(0xFF2196F3); // El azul del AppBar
  static const Color primaryLightColor = Color(0xFF64B5F6);
  static const Color accentColor = Color(0xFFFFC107);
  static const Color textColorPrimary =
      Colors
          .white; // <--- CAMBIO RECOMENDADO: Texto a blanco para el fondo oscuro
  static const Color textColorSecondary = Colors.grey;

  // --- CAMBIO CLAVE: Nuevo color de fondo oscuro (estimado como 0xFF1E2833) ---
  static const Color backgroundColor = Color(0xFF1E2833);
  // -----------------------------------------------------------------------------

  static const Color cardColor = Colors.white;
  static const Color dividerColor = Color(0xFFEEEEEE);

  // --- Color para las barras superior e inferior ---
  static const Color appBarAndBottomBarColor = Color(0xFF2C2C2C);

  // --- AppBar Mejorado ---
  static AppBar appBar = AppBar(
    title: const Text(
      'Time Energy',
      style: TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.w600,
        fontSize: 20,
      ),
    ),
    backgroundColor: primaryColor,
    elevation: 4.0,
    centerTitle: true,
    // Debe ser 'true' para que se muestre el ícono del Drawer
    automaticallyImplyLeading: true,
  );

  // --- Estilos de Texto ---
  static TextStyle welcomeMessageTextStyle = TextStyle(
    fontSize: 16,
    // Usamos Colors.white o un gris claro, ya que el fondo es oscuro ahora
    color: Colors.white70,
    fontStyle: FontStyle.italic,
  );

  // Se eliminaron todos los estilos para los elementos de conversación y perfiles.
  // Las variables borradas incluían: conversationTitleTextStyle, conversationSubtitleTextStyle,
  // avatarInitialTextColor, listItemDividerColor, popupMenuIconTheme, etc.
}
