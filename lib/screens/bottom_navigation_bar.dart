// my_bottom_navigation_bar.dart

import 'package:flutter/material.dart';

class MyBottomNavigationBar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;
  final Color backgroundColor;

  MyBottomNavigationBar({
    required this.currentIndex,
    required this.onTap,
    required this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: backgroundColor),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          // ÍNDICE 0: CONSUMO (⚡ Rayo)
          Expanded(
            child: _buildNavItem(
              context, 
              Icons.flash_on, 
              0, 
              'Consumo', 
            ),
          ),
          
          // ÍNDICE 1: PAGO ($ Signo de Dólar)
          Expanded(
            child: _buildNavItem(
              context, 
              Icons.attach_money, 
              1, 
              'Pago', 
            ),
          ),
          
          // ÍNDICE 2: HISTORIAL (Gráfico de Línea)
          Expanded(
            child: _buildNavItem(
              context,
              Icons.show_chart, 
              2,
              'Historial', 
            ),
          ),
          
          // ÍNDICE 3: SOPORTE (❓ Contacto)  <--- ¡NUEVO ÍTEM!
          Expanded(
            child: _buildNavItem(
              context,
              Icons.contact_support, // Icono de soporte
              3,
              'Soporte', 
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(
    BuildContext context,
    IconData icon,
    int index,
    String label,
  ) {
    bool isSelected = currentIndex == index;
    return InkWell(
      onTap: () => onTap(index),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: 12.0,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: isSelected ? Colors.white : Colors.white54),
            const SizedBox(
              height: 4,
            ),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.white54,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}