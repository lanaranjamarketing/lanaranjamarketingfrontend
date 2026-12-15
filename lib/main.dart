import 'package:flutter/material.dart';
import 'theme/naranja_theme.dart';
import 'models/usuario_model.dart';
import 'services/api_service.dart';
import 'screens/login_screen.dart';
import 'screens/dashboard_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const NaranjaDashboardApp());
}

class NaranjaDashboardApp extends StatelessWidget {
  const NaranjaDashboardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'La Naranja Marketing • Portal de Clientes',
      debugShowCheckedModeBanner: false,
      theme: NaranjaTheme.lightTheme,
      home: const _AuthGate(),
    );
  }
}

class _AuthGate extends StatefulWidget {
  const _AuthGate();

  @override
  State<_AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<_AuthGate> {
  late Future<UsuarioModel?> _sesionFuture;

  @override
  void initState() {
    super.initState();
    _sesionFuture = ApiService.getUsuarioActual();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<UsuarioModel?>(
      future: _sesionFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child:
                  CircularProgressIndicator(color: NaranjaTheme.primaryOrange),
            ),
          );
        }
        final usuario = snapshot.data;
        if (usuario != null) {
          return DashboardShell(usuario: usuario);
        }
        return const LoginScreen();
      },
    );
  }
}
