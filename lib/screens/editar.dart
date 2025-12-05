import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'main.dart';  // Para ir al menú principal al finalizar
import 'metas.dart'; // Para regresar a metas si das atrás

class EditProfileScreen extends StatefulWidget {
  final int userId; 

  const EditProfileScreen({super.key, required this.userId});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  // Controladores
  final TextEditingController _heightController = TextEditingController();
  
  // Variables de estado
  String _birthDateLabel = "Seleccionar fecha";
  DateTime? _selectedDate;
  int _calculatedAge = 0;
  
  // Peso (Lista generada de 40kg a 190kg)
  String _selectedWeight = "70 kg";
  final List<String> _weights = List.generate(150, (index) => "${index + 40} kg");

  bool _isLoading = false;

  void _guardarPerfil() async {
    // 1. Validaciones
    if (_heightController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Ingresa tu altura")));
      return;
    }

    // Parsear datos
    double altura = double.tryParse(_heightController.text) ?? 0.0;
    double peso = double.parse(_selectedWeight.split(" ")[0]); // Extraer el número de "70 kg"

    setState(() => _isLoading = true);

    // 2. Llamada a la API (Actualizar Cliente)
    bool exito = await ApiService.updateCliente(widget.userId, {
      "altura": altura,
      "peso": peso,
      "edad": _calculatedAge,
    });

    setState(() => _isLoading = false);

    if (exito) {
      // 3. Éxito: Ir a la Pantalla Principal (y borrar historial de registro)
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => MainScreen(userId: widget.userId)),
        (route) => false, 
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Error al guardar perfil")));
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color redPrimary = Theme.of(context).colorScheme.primary;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Editar perfil", style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
          // --- CORRECCIÓN DE PANTALLA BLANCA ---
          // Forzamos la reconstrucción de la pantalla de Metas al volver
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => MetasScreen(userId: widget.userId)),
            );
          },
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 10.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Foto de perfil (Placeholder)
            Center(
              child: Stack(
                children: [
                  Container(
                    width: 120, height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.indigo.shade900, width: 1),
                      image: const DecorationImage(
                         image: NetworkImage("https://picsum.photos/200"), 
                         fit: BoxFit.cover
                      )
                    ),
                  ),
                  Positioned(
                    bottom: 0, right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: redPrimary, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)),
                      child: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            // Campo Altura
            _buildLabel("Altura (en metros, ej: 1.70)"),
            TextField(
              controller: _heightController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: _inputDecoration(),
            ),
            const SizedBox(height: 15),

            // Selector Fecha
            _buildLabel("Fecha de nacimiento"),
            GestureDetector(
              onTap: () => _selectDate(context),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(8)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(_birthDateLabel, style: const TextStyle(fontSize: 16)),
                    const Icon(Icons.calendar_today, size: 20),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 15),

            // Selector Peso
            _buildLabel("Seleccionar peso"),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(8)),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedWeight,
                  isExpanded: true,
                  icon: const Icon(Icons.keyboard_arrow_down),
                  items: _weights.map((String value) {
                    return DropdownMenuItem<String>(value: value, child: Text(value));
                  }).toList(),
                  onChanged: (newValue) => setState(() => _selectedWeight = newValue!),
                ),
              ),
            ),
            const SizedBox(height: 40),

            // Botón Continuar
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _guardarPerfil,
                style: ElevatedButton.styleFrom(
                  backgroundColor: redPrimary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: _isLoading 
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white))
                  : const Text('Continuar', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text) => Padding(padding: const EdgeInsets.only(bottom: 8.0), child: Text(text, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)));
  
  InputDecoration _inputDecoration() {
    return InputDecoration(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: Colors.grey.shade300)),
    );
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1940),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _birthDateLabel = "${picked.day}/${picked.month}/${picked.year}";
        _calculatedAge = DateTime.now().year - picked.year;
      });
    }
  }
}