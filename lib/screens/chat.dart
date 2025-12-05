import 'package:flutter/material.dart';
import 'chat_detail_screen.dart';

class ChatListScreen extends StatefulWidget {
  final int userId; // Necesitamos tu ID para saber quién envía los mensajes

  // Si no se pasa ID (por pruebas), usamos el 1 por defecto
  const ChatListScreen({super.key, this.userId = 1});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  // Datos simulados para la vista visual (basado en tu mockup)
  final List<Map<String, dynamic>> _chats = [
    {
      "id_medico": 2, // <--- ESTE ES EL ID REAL DE TU MÉDICO (ASAEL)
      "name": "Dr. Asael Alejandro", // Nombre del médico asignado
      "message": "Hola, ¿cómo vas con la dieta?",
      "time": "9:40 AM",
      "avatar": "https://ui-avatars.com/api/?name=Asael+Alejandro&background=D32F2F&color=fff",
      "unread": true,
    },
    {
      "id_medico": 3, // Otros chats de prueba
      "name": "Soporte RedFit",
      "message": "Tu suscripción está activa.",
      "time": "Yesterday",
      "avatar": "https://ui-avatars.com/api/?name=Soporte&background=0D47A1&color=fff",
      "unread": false,
    },
  ];

  @override
  Widget build(BuildContext context) {
    final Color redPrimary = Theme.of(context).colorScheme.primary;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false, // Sin flecha atrás porque está en el MainScreen
        title: const Text(
          "Mensajes",
          style: TextStyle(color: Colors.black, fontSize: 28, fontWeight: FontWeight.bold),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Image.asset('assets/miniredfit.png', width: 40, height: 40), 
          )
        ],
      ),
      body: Column(
        children: [
          // Barra de búsqueda
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 10),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Buscar',
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                filled: true,
                fillColor: const Color(0xFFF0F0F0),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
              ),
            ),
          ),
          
          // Lista
          Expanded(
            child: ListView.separated(
              itemCount: _chats.length,
              separatorBuilder: (context, index) => const Divider(indent: 90, endIndent: 20),
              itemBuilder: (context, index) {
                final chat = _chats[index];
                return _buildChatItem(chat, redPrimary);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChatItem(Map<String, dynamic> chat, Color redColor) {
    return InkWell(
      onTap: () {
        // NAVEGAR AL CHAT REAL
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ChatDetailScreen(
              myUserId: widget.userId,     // YO (Cliente)
              doctorId: chat['id_medico'], // ÉL (Médico ID 2)
              doctorName: chat['name'],
            ),
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        child: Row(
          children: [
            // Punto rojo si no leído
            if (chat['unread'])
              Container(margin: const EdgeInsets.only(right: 8), width: 8, height: 8, decoration: BoxDecoration(color: redColor, shape: BoxShape.circle))
            else
              const SizedBox(width: 16),

            // Avatar
            CircleAvatar(
              radius: 28,
              backgroundImage: NetworkImage(chat['avatar']),
            ),
            const SizedBox(width: 15),

            // Textos
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(chat['name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      Text(chat['time'], style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(chat['message'], maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.grey.shade600)),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}