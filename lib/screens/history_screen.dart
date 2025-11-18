// lib/screens/history_screen.dart
import 'package:flutter/material.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  _HistoryScreenState createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  // Datos de ejemplo para historial de consumo (en MXN, puedes fetch de Supabase más adelante)
  final List<Map<String, dynamic>> historyData = [
    {
      'month': 'Octubre 2023',
      'consumption': 350,
      'cost': 'MXN \$1,850.50',
      'status': 'Normal',
    },
    {
      'month': 'Septiembre 2023',
      'consumption': 420,
      'cost': 'MXN \$2,230.00',
      'status': 'Alto',
    },
    {
      'month': 'Agosto 2023',
      'consumption': 280,
      'cost': 'MXN \$1,480.00',
      'status': 'Bajo',
    },
    {
      'month': 'Julio 2023',
      'consumption': 310,
      'cost': 'MXN \$1,640.00',
      'status': 'Normal',
    },
    {
      'month': 'Junio 2023',
      'consumption': 390,
      'cost': 'MXN \$2,065.00',
      'status': 'Normal',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      // FONDO TEMÁTICO: Gradiente oscuro similar a Consumo y Pagos (energía eléctrica)
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF1E1E2F), // Azul oscuro superior (cielo nocturno/eléctrico)
            Color(0xFF0F1419), // Más oscuro inferior (profundidad)
          ],
          stops: [0.0, 1.0],
        ),
      ),
      child: SingleChildScrollView( // Para scroll si hay mucho historial
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            // Título principal
            const Text(
              'Mi Historial',
              style: TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),

            // 1. GRÁFICO SIMPLE DE HISTORIAL (Consumo Mensual - Barras)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF1B263B), // Fondo oscuro para la tarjeta
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Colors.lightBlue.withOpacity(0.3)),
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
                  const Icon(Icons.show_chart, color: Colors.lightBlue, size: 40), // Icono temático
                  const SizedBox(height: 10),
                  const Text(
                    'Consumo Mensual (kWh)',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 15),
                  // Gráfico de barras simple (placeholder; altura proporcional al consumo)
                  SizedBox(
                    height: 120,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: historyData.take(5).map((data) {
                        double maxHeight = 100.0; // Altura máxima de la barra
                        // Escala a 500 kWh max
                        double barHeight = (data['consumption'] / 500) * maxHeight; 
                        Color barColor = data['status'] == 'Alto' 
                            ? Colors.red 
                            : data['status'] == 'Bajo' 
                                ? Colors.green 
                                : Colors.lightBlue;
                        return Column(
                          children: [
                            // Barra
                            Container(
                              width: 30,
                              height: barHeight,
                              decoration: BoxDecoration(
                                color: barColor,
                                borderRadius: const BorderRadius.vertical(top: Radius.circular(5)),
                              ),
                            ),
                            const SizedBox(height: 5),
                            // Etiqueta del mes (abreviada)
                            Text(
                              data['month'].split(' ')[0].substring(0, 3), // E.g., "Oct"
                              style: const TextStyle(color: Colors.white70, fontSize: 10),
                            ),
                            // Valor
                            Text(
                              '${data['consumption']}',
                              style: const TextStyle(color: Colors.white, fontSize: 10),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'Últimos 5 meses (máx. 500 kWh)',
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            // 2. SECCIÓN DE HISTORIAL DETALLADO
            const Text(
              'Detalles por Mes',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            // ✅ CORRECCIÓN: Se añadió la coma aquí para resolver el error "Expected an identifier".
            const SizedBox(height: 10), 

            // Lista dinámica de historial (tarjetas por mes)
            ...historyData.map((data) => Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(15),
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1B263B).withOpacity(0.8),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: data['status'] == 'Alto' 
                          ? Colors.red 
                          : Colors.lightBlue.withOpacity(0.3),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Izquierda: Mes y consumo
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            data['month'],
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Consumo: ${data['consumption']} kWh',
                            style: const TextStyle(color: Colors.white70, fontSize: 12),
                          ),
                        ],
                      ),
                      // Derecha: Costo y estado
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            data['cost'],
                            style: const TextStyle(
                              color: Colors.lightBlue,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            data['status'],
                            style: TextStyle(
                              color: data['status'] == 'Alto' 
                                  ? Colors.red 
                                  : data['status'] == 'Bajo' 
                                      ? Colors.green 
                                      : Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                )),

            const SizedBox(height: 30),

            // 3. BOTÓN DE ACCIÓN (e.g., exportar o ver más detalles)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  // Lógica futura: Exportar a PDF/CSV, o navegar a pantalla de detalles
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Exportando historial de consumo...'),
                      backgroundColor: Colors.lightBlue,
                    ),
                  );
                },
                icon: const Icon(Icons.download, color: Colors.white),
                label: const Text(
                  'Exportar Historial',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.lightBlue,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 40), // Espacio extra para scroll
          ],
        ),
      ),
    );
  }
}