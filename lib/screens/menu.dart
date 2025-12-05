import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'chat.dart';
import 'login.dart'; // <--- 1. Importamos Login para poder volver

class MenuScreen extends StatefulWidget {
  final int userId; 
  
  const MenuScreen({super.key, this.userId = 2}); 

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  List<dynamic> _menuCompleto = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _cargarMenu();
  }

  void _cargarMenu() async {
    final menu = await ApiService.getMenu(widget.userId);
    
    if (mounted) { // Verificamos si el widget sigue montado antes de setState
      setState(() {
        _menuCompleto = menu;
        _isLoading = false;
      });
    }
  }

  List<dynamic> _filtrarPorTipo(String tipo) {
    return _menuCompleto.where((item) => 
      item['tipo'].toString().toLowerCase() == tipo.toLowerCase()
    ).toList();
  }

  // Función de Logout
  void _cerrarSesion() {
    // Muestra un diálogo de confirmación (opcional, pero recomendado)
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Cerrar Sesión"),
        content: const Text("¿Estás seguro de que deseas salir?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context), // Cerrar diálogo
            child: const Text("Cancelar"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Cerrar diálogo
              
              // --- LOGOUT REAL ---
              // Navega al Login y elimina todo el historial de navegación anterior
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const LoginScreen()),
                (route) => false, 
              );
            },
            child: const Text("Salir", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Color redPrimary = Theme.of(context).colorScheme.primary;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("RedFit", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false, // Quitamos la flecha de atrás porque estamos en el Home
        
        // --- 2. BOTÓN DE LOGOUT ---
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.red),
            tooltip: 'Cerrar Sesión',
            onPressed: _cerrarSesion,
          ),
        ],
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator())
        : SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.0),
                child: Text("Menú disponible", style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 20),

              // Carrusel estático
              SizedBox(
                height: 200,
                child: PageView(
                  children: [
                    _buildFeaturedItem(Colors.grey.shade100, "https://picsum.photos/id/1080/400/200"),
                  ],
                ),
              ),
              const SizedBox(height: 30),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_menuCompleto.isEmpty)
                      const Center(child: Text("No tienes un plan asignado aún.", style: TextStyle(color: Colors.grey))),

                    if (_filtrarPorTipo("Desayuno").isNotEmpty) ...[
                      _buildSectionTitle("Desayuno"),
                      _buildHorizontalList(_filtrarPorTipo("Desayuno")),
                      const SizedBox(height: 15),
                    ],

                    if (_filtrarPorTipo("Almuerzo").isNotEmpty) ...[
                      _buildSectionTitle("Almuerzo"),
                      _buildHorizontalList(_filtrarPorTipo("Almuerzo")),
                      const SizedBox(height: 15),
                    ],

                    if (_filtrarPorTipo("Comida").isNotEmpty) ...[
                      _buildSectionTitle("Comida"),
                      _buildHorizontalList(_filtrarPorTipo("Comida")),
                      const SizedBox(height: 15),
                    ],
                    
                    if (_filtrarPorTipo("Cena").isNotEmpty) ...[
                      _buildSectionTitle("Cena"),
                      _buildHorizontalList(_filtrarPorTipo("Cena")),
                      const SizedBox(height: 15),
                    ],

                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ],
          ),
        ),
    );
  }

  Widget _buildHorizontalList(List<dynamic> recetas) {
    return SizedBox(
      height: 120, 
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: recetas.length,
        itemBuilder: (context, index) {
          final item = recetas[index];
          return Container(
            width: 140, 
            margin: const EdgeInsets.only(right: 15),
            child: _buildFoodCard(item['nombre_receta'], "https://picsum.photos/200?random=$index"),
          );
        },
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10.0),
      child: Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildFoodCard(String name, String imageUrl) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        image: DecorationImage(
          image: NetworkImage(imageUrl), 
          fit: BoxFit.cover,
          colorFilter: ColorFilter.mode(Colors.black.withOpacity(0.3), BlendMode.darken),
        ),
      ),
      alignment: Alignment.center,
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Text(
          name,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ),
    );
  }

  Widget _buildFeaturedItem(Color bgColor, String imageUrl) {
    return Container(
      color: bgColor,
      child: Image.network(imageUrl, fit: BoxFit.cover),
    );
  }
}