import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'editar.dart';

class MetasScreen extends StatefulWidget {
  final int userId; // Recibimos el ID del usuario logueado
  
  // Constructor para pedir el ID (si vienes de login o registro)
  // Si no lo tienes aún implementado en el paso anterior, usa un valor fijo temporalmente
  const MetasScreen({super.key, this.userId = 0}); 

  @override
  State<MetasScreen> createState() => _MetasScreenState();
}

class _MetasScreenState extends State<MetasScreen> {
  List<dynamic> _objetivos = [];
  int? _selectedIdObj; // Guardamos el ID, no el string
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _cargarObjetivos();
  }

  void _cargarObjetivos() async {
    final lista = await ApiService.getObjetivos();
    setState(() {
      _objetivos = lista;
      _isLoading = false;
    });
  }

  void _guardarYContinuar() async {
    if (_selectedIdObj == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Selecciona un objetivo")));
      return;
    }

    // Si el userId es 0 (porque no lo pasamos), mostramos error o usamos uno de prueba
    if (widget.userId == 0) {
       // Solo para pruebas si no has conectado el paso de parámetros
       Navigator.push(context, MaterialPageRoute(builder: (context) => EditProfileScreen(userId: widget.userId)));
       return;
    }

    // Guardar en BD
    bool exito = await ApiService.updateCliente(widget.userId, {
      "id_obj": _selectedIdObj
    });

    if (exito) {
      Navigator.push(context, MaterialPageRoute(builder: (context) => EditProfileScreen(userId: widget.userId)));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Error al guardar")));
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color redPrimary = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Metas", style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios), onPressed: () => Navigator.pop(context)),
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator())
        : Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(24.0),
                children: [
                  const Text("Empezaremos con tus metas", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  const Text("Selecciona el objetivo que consideres más adecuado", style: TextStyle(fontSize: 16, color: Colors.grey)),
                  const SizedBox(height: 30),

                  // Lista dinámica desde DB
                  ..._objetivos.map((obj) {
                    final bool isSelected = _selectedIdObj == obj['id_obj'];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8F9FE),
                        borderRadius: BorderRadius.circular(12),
                        border: isSelected ? Border.all(color: redPrimary, width: 2) : Border.all(color: Colors.transparent),
                      ),
                      child: CheckboxListTile(
                        value: isSelected,
                        title: Text(obj['nom_obj'], style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text(obj['desc_obj'], style: const TextStyle(fontSize: 12)),
                        activeColor: redPrimary,
                        onChanged: (bool? value) {
                          setState(() {
                            // Solo permite uno a la vez (Radio behavior)
                            _selectedIdObj = obj['id_obj'];
                          });
                        },
                      ),
                    );
                  }),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _guardarYContinuar,
                  style: ElevatedButton.styleFrom(backgroundColor: redPrimary, padding: const EdgeInsets.symmetric(vertical: 16)),
                  child: const Text('Siguiente', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                ),
              ),
            ),
          ],
        ),
    );
  }
}