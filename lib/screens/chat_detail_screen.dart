import 'package:flutter/material.dart';
import '../services/api_service.dart';

class ChatDetailScreen extends StatefulWidget {
  final int myUserId; 
  final int doctorId; 
  final String doctorName; 

  const ChatDetailScreen({
    super.key, 
    required this.myUserId, 
    required this.doctorId,
    required this.doctorName
  });

  @override
  State<ChatDetailScreen> createState() => _ChatDetailScreenState();
}

class _ChatDetailScreenState extends State<ChatDetailScreen> {
  final TextEditingController _msgController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  List<dynamic> _mensajes = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _cargarMensajes();
  }

  // 1. OBTENER MENSAJES DE LA BD
  void _cargarMensajes() async {
    final msgs = await ApiService.getChat(widget.myUserId, widget.doctorId);
    if (mounted) {
      setState(() {
        _mensajes = msgs;
        _isLoading = false;
      });
      // Bajar scroll al fondo
      Future.delayed(const Duration(milliseconds: 100), () {
        if (_scrollController.hasClients) {
          _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
        }
      });
    }
  }

  // 2. ENVIAR MENSAJE A LA BD
  void _enviar() async {
    String texto = _msgController.text.trim();
    if (texto.isEmpty) return;

    _msgController.clear(); // Limpiar campo visualmente rápido

    // esMedico = 0 porque soy Cliente
    bool exito = await ApiService.enviarMensaje(widget.myUserId, widget.doctorId, texto, 0);

    if (exito) {
      _cargarMensajes(); // Recargar para ver el nuevo mensaje
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Error al enviar")));
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color redPrimary = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            CircleAvatar(
              backgroundColor: redPrimary,
              child: Text(widget.doctorName[0], style: const TextStyle(color: Colors.white)),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                widget.doctorName,
                style: const TextStyle(color: Colors.black, fontSize: 16),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          // ÁREA DE MENSAJES
          Expanded(
            child: _isLoading 
              ? const Center(child: CircularProgressIndicator()) 
              : _mensajes.isEmpty 
                  ? Center(child: Text("Envía un mensaje a ${widget.doctorName}"))
                  : ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.all(16),
                      itemCount: _mensajes.length,
                      itemBuilder: (context, index) {
                        final msg = _mensajes[index];
                        // Si es_medico == 0, lo envié yo (Cliente) -> Derecha/Rojo
                        final bool soyYo = msg['es_medico'] == 0; 

                        return Align(
                          alignment: soyYo ? Alignment.centerRight : Alignment.centerLeft,
                          child: Container(
                            margin: const EdgeInsets.symmetric(vertical: 4),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                            constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                            decoration: BoxDecoration(
                              color: soyYo ? redPrimary : Colors.grey.shade200,
                              borderRadius: BorderRadius.circular(16).copyWith(
                                bottomRight: soyYo ? Radius.zero : null,
                                bottomLeft: !soyYo ? Radius.zero : null,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  msg['contenido'],
                                  style: TextStyle(color: soyYo ? Colors.white : Colors.black87, fontSize: 16),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
          ),

          // ÁREA DE TEXTO (INPUT)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [BoxShadow(color: Colors.grey.shade200, blurRadius: 5, offset: const Offset(0, -2))],
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _msgController,
                    decoration: InputDecoration(
                      hintText: "Escribe un mensaje...",
                      filled: true,
                      fillColor: Colors.grey.shade100,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                GestureDetector(
                  onTap: _enviar,
                  child: CircleAvatar(
                    radius: 24,
                    backgroundColor: redPrimary,
                    child: const Icon(Icons.send, color: Colors.white, size: 20),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}