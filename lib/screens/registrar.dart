import 'package:flutter/material.dart';
import '../services/api_service.dart'; // Importa tu servicio de API
import 'metas.dart'; // Importante para ir a las metas

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  // Controladores de texto
  final _nameController = TextEditingController(); 
  final _emailController = TextEditingController();
  final _passController = TextEditingController();
  final _confirmPassController = TextEditingController();
  
  bool _isLoading = false; // Para mostrar cargando en el botón

  void _handleRegister() async {
    String nombre = _nameController.text.trim();
    String email = _emailController.text.trim();
    String pass = _passController.text.trim();
    String confirmPass = _confirmPassController.text.trim();

    // 1. Validaciones locales
    if (nombre.isEmpty || email.isEmpty || pass.isEmpty) {
      _showMsg("Llena todos los campos", Colors.red);
      return;
    }

    if (pass != confirmPass) {
      _showMsg("Las contraseñas no coinciden", Colors.black87);
      return;
    }

    setState(() => _isLoading = true);

    // 2. LLAMADA A LA API
    final result = await ApiService.register(nombre, email, pass);

    setState(() => _isLoading = false);

    // 3. Manejo del resultado
    if (result['success']) {
      _showMsg("Cuenta creada exitosamente", Colors.green);
      
      // --- PASO CLAVE ---
      // Obtenemos el ID que nos devolvió la base de datos
      int newUserId = result['data']['id_cli']; 

      // Navegamos a Metas pasando ese ID para seguir configurando el perfil
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => MetasScreen(userId: newUserId)),
      );
    } else {
      _showMsg(result['message'], Colors.red);
    }
  }

  void _showMsg(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: color),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Color redPrimary = Theme.of(context).colorScheme.primary;
    final Color inputFill = const Color(0xFFF0F4FA);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios), 
          onPressed: () => Navigator.pop(context)
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
               Text(
                 'Crear cuenta', 
                 style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: redPrimary)
               ),
               const SizedBox(height: 20),
               
               // Campo: Nombre (Nuevo)
               TextField(
                 controller: _nameController,
                 decoration: InputDecoration(
                   hintText: 'Nombre completo', 
                   filled: true, 
                   fillColor: inputFill, 
                   border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none)
                  )
               ),
               const SizedBox(height: 10),

               // Campo: Correo
               TextField(
                 controller: _emailController, 
                 decoration: InputDecoration(
                   hintText: 'Correo', 
                   filled: true, 
                   fillColor: inputFill, 
                   enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.red, width: 1)),
                   focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: redPrimary, width: 2)),
                  )
               ),
               const SizedBox(height: 10),
               
               // Campo: Contraseña
               TextField(
                 controller: _passController, 
                 obscureText: true, 
                 decoration: InputDecoration(hintText: 'Contraseña', filled: true, fillColor: inputFill, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none))
               ),
               const SizedBox(height: 10),
               
               // Campo: Confirmar Contraseña
               TextField(
                 controller: _confirmPassController, 
                 obscureText: true, 
                 decoration: InputDecoration(hintText: 'Confirma contraseña', filled: true, fillColor: inputFill, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none))
               ),
               const SizedBox(height: 30),
               
               // Botón Registrarte
               SizedBox(
                 width: double.infinity,
                 child: ElevatedButton(
                  onPressed: _isLoading ? null : _handleRegister, 
                  style: ElevatedButton.styleFrom(backgroundColor: redPrimary, padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                  child: _isLoading 
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Registrarte', style: TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold)),
                 ),
               ),
               
               const SizedBox(height: 20),
               // Enlace al Login
               Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Ya tienes una cuenta "),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Text("Inicia sesión", style: TextStyle(color: redPrimary, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}