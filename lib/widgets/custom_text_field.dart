import 'package:flutter/material.dart';

class CustomTextField extends StatelessWidget {
  final TextEditingController controller; // Controlador del campo de texto.
  final String labelText; // Etiqueta del campo de texto.
  final bool obscureText; // Determina si el texto será oculto.
  final String? Function(String?)? validator; // Función de validación.
  final TextInputType? keyboardType; // AÑADIDO: Tipo de teclado para el campo de texto.
  final String? prefixText; // AÑADIDO: Texto que aparece antes de la entrada del usuario.

  const CustomTextField({
    Key? key,
    required this.controller,
    required this.labelText,
    this.obscureText = false,
    this.validator,
    this.keyboardType, // AÑADIDO: Incluir en el constructor
    this.prefixText, // AÑADIDO: Incluir en el constructor
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType, // PASADO: Asignar el tipo de teclado al TextFormField
      validator: validator,
      decoration: InputDecoration(
        labelText: labelText,
        prefixText: prefixText, // PASADO: Asignar el texto de prefijo a la decoración
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.0), // Borde redondeado
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.0),
          borderSide: BorderSide(color: Colors.grey.shade400), // Color del borde cuando está habilitado
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.0),
          borderSide: BorderSide(color: Colors.blue.shade700, width: 2.0), // Color y grosor del borde cuando tiene foco
        ),
        filled: true, // El campo tendrá un color de fondo
        fillColor: Colors.grey.shade100, // Color de fondo del campo
        contentPadding: EdgeInsets.symmetric(vertical: 15.0, horizontal: 20.0), // Relleno interno
      ),
    );
  }
}