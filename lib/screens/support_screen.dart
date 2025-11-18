// support_screen.dart (MEJORADO: Sin AppBar, con gradiente, FAQ, contactos y sin líneas blancas)
import 'package:flutter/material.dart';

class SupportScreen extends StatefulWidget {
  const SupportScreen({super.key});

  @override
  _SupportScreenState createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  // Estado para el botón de enviar (para feedback de "enviando")
  bool _isSending = false;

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
    _fadeController.forward(); // Inicia la animación de fade in
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      // FONDO TEMÁTICO: Gradiente azul oscuro (consistente con otras pantallas)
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
        child: FadeTransition( // Animación de fade in
          opacity: _fadeAnimation,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // TÍTULO PRINCIPAL
              const Text(
                'Soporte y Ayuda',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Estamos aquí para ayudarte con tu consumo de energía.',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 30),

              // 1. FORMULARIO DE CONTACTO
              const Text(
                'Envía un Mensaje',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 15),
              Container(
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
                    const Icon(Icons.support_agent, color: Colors.lightBlue, size: 40),
                    const SizedBox(height: 15),

                    // CAMPO: ASUNTO
                    _buildTextField(
                      label: 'Asunto',
                      hint: 'Ej: Problema con el pago / Pregunta sobre consumo',
                      maxLines: 1,
                    ),
                    const SizedBox(height: 20),

                    // CAMPO: MENSAJE
                    _buildTextField(
                      label: 'Mensaje',
                      hint: 'Describe tu problema o pregunta aquí...',
                      maxLines: 8,
                    ),
                    const SizedBox(height: 25),

                    // BOTÓN DE ENVIAR (con estado de loading)
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed: _isSending
                            ? null // Deshabilita mientras envía
                            : () async {
                                setState(() {
                                  _isSending = true;
                                });
                                // Simula envío (puedes conectar a Supabase o email)
                                await Future.delayed(const Duration(seconds: 2));
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Mensaje enviado. ¡Gracias!'),
                                      backgroundColor: Colors.green,
                                    ),
                                  );
                                  setState(() {
                                    _isSending = false;
                                  });
                                }
                              },
                        icon: _isSending
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.send),
                        label: Text(
                          _isSending ? 'Enviando...' : 'Enviar Solicitud',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blueAccent,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),

              // 2. CONTACTOS RÁPIDOS
              const Text(
                'Contactos Rápidos',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 15),
              // Modificación: Se eliminó el botón de Llamar y se ajustó el layout
              Column(
                children: [
                  _buildContactButton(
                    icon: Icons.email,
                    label: 'Enviar Email',
                    color: Colors.orange,
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Enviando email a soporte@timeenergy.com')),
                      );
                    },
                  ),
                  const SizedBox(height: 15), // Separación entre botones
                  _buildContactButton(
                    icon: Icons.chat_bubble,
                    label: 'Abrir Chat en Línea',
                    color: Colors.blue,
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Abriendo chat de soporte...')),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 30),

              // 3. SECCIÓN DE FAQ
              const Text(
                'Preguntas Frecuentes (FAQ)',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 15),
              _buildFAQItem(
                title: '¿Cómo pago mi factura?',
                content: 'Puedes pagar con tarjeta, SPEI, Oxxo Pay o Mercado Pago desde la pantalla de Pagos.',
              ),
              _buildFAQItem(
                title: '¿Por qué mi consumo es alto?',
                content: 'Revisa tips en la pantalla de Consumo. Factores como aire acondicionado o luces encendidas pueden aumentar el uso.',
              ),
              _buildFAQItem(
                title: '¿Cómo exporto mi historial?',
                content: 'Usa el botón "Exportar Historial" en la pantalla de Historial para descargar en PDF o CSV.',
              ),
              _buildFAQItem(
                title: '¿Qué hago si hay un error en la medición?',
                content: 'Contacta a soporte con detalles de tu medidor. Verificaremos en 24-48 horas.',
              ),

              const SizedBox(height: 40), // Espacio extra para scroll
            ],
          ),
        ),
      ),
    );
  }

  // Helper para TextFields (sin líneas blancas: hint más oscuro, sin bordes)
  Widget _buildTextField({
    required String label,
    required String hint,
    required int maxLines,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          maxLines: maxLines,
          style: const TextStyle(color: Colors.white),
          cursorColor: Colors.lightBlue, // Cursor azul sutil (no blanco)
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Colors.white38), // Gris más oscuro (no blanco brillante)
            filled: true,
            fillColor: const Color(0xFF2C2C45), // Fondo gris oscuro
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none, // Sin borde (elimina líneas)
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none, // Sin borde en estado normal
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Colors.lightBlue, width: 1.5), // Borde azul sutil al enfocar
            ),
            contentPadding: const EdgeInsets.symmetric(
              vertical: 15.0,
              horizontal: 15.0,
            ),
          ),
        ),
      ],
    );
  }

  // Helper para botones de contacto
  Widget _buildContactButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    // El container ahora asegura que el botón siempre ocupe el ancho completo disponible.
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, color: Colors.white),
        label: Text(
          label,
          style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }

  // Helper para ítems de FAQ (expansibles)
  Widget _buildFAQItem({required String title, required String content}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF1B263B).withOpacity(0.8),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.lightBlue.withOpacity(0.3)),
      ),
      child: ExpansionTile(
        collapsedBackgroundColor: Colors.transparent,
        backgroundColor: Colors.transparent,
        title: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              content,
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
          ),
        ],
        iconColor: Colors.lightBlue,
        collapsedIconColor: Colors.lightBlue,
      ),
    );
  }
}