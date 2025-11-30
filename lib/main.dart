import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
// Asegúrate de importar tu pantalla principal (la crearemos en el siguiente paso)
import 'screens/dashboard_screen.dart'; 

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Aquí están TUS credenciales exactas (tomadas de tu imagen)
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: "AIzaSyCRQYXav_pKYUlGdgtWDCrMR1OPQbVVK8o",
      authDomain: "gestion-380c4.firebaseapp.com",
      projectId: "gestion-380c4",
      storageBucket: "gestion-380c4.firebasestorage.app",
      messagingSenderId: "90127922638",
      appId: "1:90127922638:web:f269f5b5415cfceb2ca79f",
    ),
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gestión Denuncias PNL',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        // Ajuste visual para que se parezca al diseño web administrativo
        scaffoldBackgroundColor: const Color(0xFFF4F6F9), 
      ),
      home: DashboardScreen(), // Esta pantalla la crearemos ahora
    );
  }
}