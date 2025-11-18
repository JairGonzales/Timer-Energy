// lib/screens/payment_screen.dart
import 'package:flutter/material.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  _PaymentScreenState createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen>
    with SingleTickerProviderStateMixin {
  
  // --- ANIMATION CONTROLLERS ---
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  // --- STATE VARIABLES ---
  String selectedPaymentMethod = 'Tarjeta de Crédito/Débito';

  // --- DATA MOCKS (AJUSTADOS A RANGO 280 - 500 MXN) ---
  final List<String> paymentMethods = [
    'Tarjeta de Crédito/Débito',
    'Transferencia SPEI',
    'Oxxo Pay',
    'Mercado Pago',
  ];

  // Datos de ejemplo para pagos pendientes (SOLO EL ÚLTIMO MES)
  final List<Map<String, dynamic>> pendingPayments = [
    {
      'month': 'Junio 2024',
      'amount': 'MXN \$485.50', // En rango
      'dueDate': '15/07/2024',
      'status': 'Pendiente',
    },
  ];

  // Datos de ejemplo para historial de pagos (AJUSTADOS a rango 280 - 500 MXN)
  final List<Map<String, dynamic>> paymentHistory = [
    {
      'month': 'Mayo 2024',
      'amount': 'MXN \$380.00', // En rango
      'date': '12/06/2024',
      'method': 'SPEI',
      'status': 'Pagado',
    },
    {
      'month': 'Abril 2024',
      'amount': 'MXN \$495.25', // En rango
      'date': '08/05/2024',
      'method': 'Oxxo Pay',
      'status': 'Pagado',
    },
    {
      'month': 'Marzo 2024',
      'amount': 'MXN \$290.75', // En rango
      'date': '15/04/2024',
      'method': 'Mercado Pago',
      'status': 'Pagado',
    },
    {
      'month': 'Febrero 2024',
      'amount': 'MXN \$420.00', // En rango
      'date': '15/03/2024',
      'method': 'Tarjeta de Crédito',
      'status': 'Pagado',
    },
  ];

  // Último pago (ejemplo)
  final Map<String, dynamic> lastPayment = {
    'month': 'Mayo 2024',
    'amount': 'MXN \$380.00',
    'date': '12/06/2024',
    'status': 'Pagado',
  };

  // --- CALCULATED PROPERTIES ---
  // Función para calcular saldo total pendiente (simplificada al único pendiente)
  double get totalPending {
    if (pendingPayments.isEmpty) return 0.0;
    
    // Solo toma el primer elemento (el mes actual)
    String amountStr = pendingPayments.first['amount'].replaceAll('MXN \$', '').replaceAll(',', '');
    return double.tryParse(amountStr) ?? 0.0;
  }

  // --- LIFECYCLE METHODS ---
  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeIn),
    );
    _fadeController.forward(); 
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  // --- HELPER WIDGETS ---

  // Widget helper para el resumen (ahora solo muestra el 100% de la factura actual)
  Widget _buildPaymentSummaryCard() {
    final bool hasPending = pendingPayments.isNotEmpty;
    final String monthLabel = hasPending ? pendingPayments.first['month'] : 'Sin Deuda Actual';
    final String amountLabel = hasPending ? 'MXN \$${totalPending.toStringAsFixed(2)}' : 'MXN \$0.00';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1B263B), // Fondo oscuro
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: hasPending ? Colors.lightBlue.withOpacity(0.5) : Colors.green.withOpacity(0.5)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(
                hasPending ? Icons.attach_money : Icons.check_circle,
                color: hasPending ? Colors.lightBlue : Colors.green,
                size: 30,
              ),
              Text(
                monthLabel,
                style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            'Monto a Pagar',
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 5),
          Text(
            amountLabel,
            style: const TextStyle(
              color: Colors.white, // Monto siempre en color blanco
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // Widget helper para segmentos del pie chart placeholder (Ahora solo muestra 100%)
  Widget _buildPieSegment(double percentage, Color color, String label) {
    return Column(
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
          child: const Center(
            child: Text(
              '100%',
              style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
            ),
          ),
        ),
        const SizedBox(height: 5),
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 10),
        ),
      ],
    );
  }

  // --- MAIN BUILD METHOD ---
  @override
  Widget build(BuildContext context) {
    // Ya no necesitamos calcular porcentajes, el saldo actual es 100% de la deuda.

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF1E1E2F), // Azul oscuro superior
            Color(0xFF0F1419), // Más oscuro inferior
          ],
          stops: [0.0, 1.0],
        ),
      ),
      child: SingleChildScrollView( 
        padding: const EdgeInsets.all(20.0),
        child: FadeTransition( 
          opacity: _fadeAnimation,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // Título principal
              const Text(
                'Mis Pagos',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),

              // 1. Tarjeta de Pago del Mes Actual (Reemplaza Saldo Total Pendiente)
              _buildPaymentSummaryCard(),
              const SizedBox(height: 20),

              // 2. Tarjeta de Último Pago (Mantiene su posición)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF1B263B),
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
                    const Icon(Icons.check_circle, color: Colors.green, size: 40),
                    const SizedBox(height: 10),
                    const Text(
                      'Último Pago Realizado',
                      style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${lastPayment['month']}: ${lastPayment['amount']}',
                      style: const TextStyle(color: Colors.lightBlue, fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      'Pagado el ${lastPayment['date']}',
                      style: const TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // 3. Sección de Pago Pendiente del Mes (Lista de pagos)
              const Text(
                'Detalle del Pago',
                style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),

              // Gráfico simple (Muestra la única deuda como 100% pendiente)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(15),
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFF1B263B),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.lightBlue.withOpacity(0.3)),
                ),
                child: Column(
                  children: [
                    const Text(
                      'Distribución de la Factura',
                      style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildPieSegment(100, Colors.orange, 'Actual'), // Siempre 100% de la factura actual
                      ],
                    ),
                  ],
                ),
              ),

              // Lista de pagos pendientes (Solo se muestra el único mes pendiente)
              ...pendingPayments.map((payment) => Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(15),
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1B263B).withOpacity(0.8),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: payment['status'] == 'Vencida' ? Colors.red : Colors.lightBlue.withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              payment['month'],
                              style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                            Text(
                              'Vence: ${payment['dueDate']}',
                              style: const TextStyle(color: Colors.white70, fontSize: 12),
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              payment['amount'],
                              style: const TextStyle(color: Colors.lightBlue, fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            Text(
                              payment['status'],
                              style: TextStyle(
                                color: payment['status'] == 'Vencida' ? Colors.red : Colors.green,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  )),

              const SizedBox(height: 20),

              // 4. Selector de Método de Pago
              const Text(
                'Método de Pago',
                style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5), 
                decoration: BoxDecoration(
                  color: const Color(0xFF1B263B),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.lightBlue.withOpacity(0.3)),
                ),
                child: DropdownButtonFormField<String>(
                  value: selectedPaymentMethod,
                  decoration: const InputDecoration(
                    labelText: 'Selecciona un método',
                    labelStyle: TextStyle(color: Colors.white70),
                    border: InputBorder.none,
                  ),
                  dropdownColor: const Color(0xFF1B263B),
                  style: const TextStyle(color: Colors.white),
                  icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
                  items: paymentMethods.map((method) {
                    return DropdownMenuItem<String>(
                      value: method,
                      child: Text(method),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        selectedPaymentMethod = value;
                      });
                    }
                  },
                ),
              ),
              const SizedBox(height: 20),

              // 5. Botón para Pagar Ahora
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Procesando pago de MXN \$${totalPending.toStringAsFixed(2)} con $selectedPaymentMethod...'),
                        backgroundColor: Colors.lightBlue,
                      ),
                    );
                  },
                  icon: const Icon(Icons.payment, color: Colors.white),
                  label: const Text(
                    'Pagar Ahora',
                    style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.lightBlue,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
              const SizedBox(height: 15),

              // 6. Botones adicionales
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Abriendo factura PDF...')),
                        );
                      },
                      icon: const Icon(Icons.picture_as_pdf, color: Colors.white),
                      label: const Text(
                        'Ver Factura PDF',
                        style: TextStyle(color: Colors.white, fontSize: 14),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Configurando autopago...')),
                        );
                      },
                      icon: const Icon(Icons.autorenew, color: Colors.white),
                      label: const Text(
                        'Autopago',
                        style: TextStyle(color: Colors.white, fontSize: 14),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // 7. Sección de Historial de Pagos
              const Text(
                'Historial de Pagos',
                style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              ...paymentHistory.take(4).map((payment) => Container( 
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.green.withOpacity(0.3)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Columna Izquierda (con Expanded para evitar desbordamiento)
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                payment['month'],
                                style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
                              ),
                              Text(
                                'Pagado: ${payment['date']} | Método: ${payment['method']}',
                                style: const TextStyle(color: Colors.white70, fontSize: 11),
                                overflow: TextOverflow.ellipsis, 
                              ),
                            ],
                          ),
                        ),
                        // Monto a la Derecha
                        Text(
                          payment['amount'],
                          style: const TextStyle(color: Colors.green, fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  )),

              const SizedBox(height: 40), 
            ],
          ),
        ),
      ),
    );
  }
}