import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  // AJUSTA ESTA IP SEGÚN TU CASO (Ver nota arriba)
  static const String baseUrl = "http://localhost:8000"; 

  // --- LOGIN ---
  static Future<Map<String, dynamic>> login(String mail, String password) async {
    final url = Uri.parse('$baseUrl/login');
    
    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "mail": mail,
          "password": password,
        }),
      );

      if (response.statusCode == 200) {
        return {"success": true, "data": jsonDecode(response.body)};
      } else {
        // Error del servidor (ej. 401, 404)
        final errorData = jsonDecode(response.body);
        return {"success": false, "message": errorData['detail'] ?? "Error desconocido"};
      }
    } catch (e) {
      return {"success": false, "message": "Error de conexión: $e"};
    }
  }

  // --- REGISTRO ---
  static Future<Map<String, dynamic>> register(String nombre, String mail, String password) async {
    final url = Uri.parse('$baseUrl/register');

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "nom_usr": nombre, // Tu API pide nom_usr
          "mail": mail,
          "password": password,
          // Enviamos opcionales como nulos o valores por defecto
          "edad": 0,
          "peso": 0.0,
          "altura": 0.0
        }),
      );

      if (response.statusCode == 200) {
        return {"success": true, "data": jsonDecode(response.body)};
      } else {
        final errorData = jsonDecode(response.body);
        return {"success": false, "message": errorData['detail'] ?? "Error al registrar"};
      }
    } catch (e) {
      return {"success": false, "message": "Error de conexión: $e"};
    }
  }
  static Future<List<dynamic>> getObjetivos() async {
    final url = Uri.parse('$baseUrl/objetivos');
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        return jsonDecode(response.body); // Devuelve la lista [{}, {}]
      } else {
        return [];
      }
    } catch (e) {
      return [];
    }
  }

  // Actualizar datos del cliente (Meta, Peso, etc.)
  static Future<bool> updateCliente(int idCli, Map<String, dynamic> datos) async {
    final url = Uri.parse('$baseUrl/cliente/$idCli');
    try {
      final response = await http.put(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(datos),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  static Future<List<dynamic>> getMenu(int userId) async {
    final url = Uri.parse('$baseUrl/menu/$userId');
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        return jsonDecode(response.body); // Devuelve lista de planes
      } else {
        return [];
      }
    } catch (e) {
      return [];
    }
  }
static Future<List<dynamic>> getChat(int idCliente, int idMedico) async {
    final url = Uri.parse('$baseUrl/chat/$idCliente/$idMedico');
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        return [];
      }
    } catch (e) {
      return [];
    }
  }
  static Future<bool> enviarMensaje(int idRemitente, int idDestinatario, String contenido, int esMedico) async {
    final url = Uri.parse('$baseUrl/enviar_mensaje');
    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "id_remitente": idRemitente,
          "id_destinatario": idDestinatario,
          "contenido": contenido,
          "es_medico": esMedico
        }),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}