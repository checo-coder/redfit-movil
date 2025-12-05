import 'package:flutter/material.dart';
import 'screens/login.dart'; // Importamos la pantalla de login para que sea la primera

void main() {
  runApp(const RedFitApp());
}

class RedFitApp extends StatelessWidget {
  const RedFitApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'RedFit',
      theme: ThemeData(
        // Configuración de colores globales
        primarySwatch: Colors.red,
        fontFamily: 'Arial',
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFD32F2F), // Rojo RedFit
          primary: const Color(0xFFD32F2F),
        ),
      ),
      // Definimos que la app inicie en el Login
      home: const LoginScreen(),
    );
  }
}