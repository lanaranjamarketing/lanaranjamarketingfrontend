import 'package:flutter/material.dart';
import '../theme/naranja_theme.dart';
import '../models/usuario_model.dart';
import '../services/api_service.dart';
import 'login_screen.dart';
import 'servicios_view.dart';
import 'facturacion_view.dart';

class DashboardShell extends StatefulWidget {
  final UsuarioModel usuario;

  const DashboardShell({super.key, required this.usuario});

  @override
  State<DashboardShell> createState() => _DashboardShellState();
}

class _DashboardShellState extends State<DashboardShell> {
  int _indiceActual = 0;

  Future<void> _cerrarSesion() async {
    await ApiService.logout();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final esEscritorio = MediaQuery.of(context).size.width >= 850;
    final vistas = [
      ServiciosView(usuario: widget.usuario),
      FacturacionView(usuario: widget.usuario),
    ];

    return Scaffold(
      appBar: esEscritorio
          ? null
          : AppBar(
              title: const Text('LA NARANJA MARKETING'),
              actions: [
                IconButton(
                  tooltip: 'Cerrar sesión',
                  onPressed: _cerrarSesion,
                  icon: const Icon(Icons.logout_rounded),
                ),
              ],
            ),
      bottomNavigationBar: esEscritorio
          ? null
          : NavigationBar(
              selectedIndex: _indiceActual,
              onDestinationSelected: (i) => setState(() => _indiceActual = i),
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.layers_outlined),
                  selectedIcon: Icon(Icons.layers_rounded),
                  label: 'Servicios Activos',
                ),
                NavigationDestination(
                  icon: Icon(Icons.receipt_long_outlined),
                  selectedIcon: Icon(Icons.receipt_long_rounded),
                  label: 'Facturas y Presupuestos',
                ),
              ],
            ),
      body: Row(
        children: [
          if (esEscritorio)
            Container(
              width: 265,
              color: NaranjaTheme.darkCharcoal,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Logo Lateral
                  Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          gradient: NaranjaTheme.orangeGradient,
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: const Icon(Icons.hub_rounded,
                            color: Colors.white, size: 20),
                      ),
                      const SizedBox(width: 10),
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'LA NARANJA',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                              letterSpacing: 1.5,
                            ),
                          ),
                          Text(
                            'MARKETING',
                            style: TextStyle(
                              color: NaranjaTheme.amberGold,
                              fontWeight: FontWeight.w700,
                              fontSize: 9,
                              letterSpacing: 3,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 36),
                  const Text(
                    'MENÚ PRINCIPAL',
                    style: TextStyle(
                      color: Colors.white38,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.4,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _itemMenu(
                    indice: 0,
                    icono: Icons.layers_rounded,
                    titulo: 'Servicios Activos',
                  ),
                  const SizedBox(height: 8),
                  _itemMenu(
                    indice: 1,
                    icono: Icons.receipt_long_rounded,
                    titulo: 'Facturas y Presupuestos',
                  ),
                  const Spacer(),
                  // Tarjeta de Perfil
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.07),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.usuario.nombre,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 13.5,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          widget.usuario.empresa.isNotEmpty
                              ? widget.usuario.empresa
                              : widget.usuario.email,
                          style: const TextStyle(
                            color: Colors.white60,
                            fontSize: 12,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 12),
                        InkWell(
                          onTap: _cerrarSesion,
                          child: const Row(
                            children: [
                              Icon(Icons.logout_rounded,
                                  color: NaranjaTheme.amberGold, size: 16),
                              SizedBox(width: 6),
                              Text(
                                'Cerrar sesión',
                                style: TextStyle(
                                  color: NaranjaTheme.amberGold,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          Expanded(child: vistas[_indiceActual]),
        ],
      ),
    );
  }

  Widget _itemMenu({
    required int indice,
    required IconData icono,
    required String titulo,
  }) {
    final seleccionado = _indiceActual == indice;
    return InkWell(
      onTap: () => setState(() => _indiceActual = indice),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          gradient: seleccionado ? NaranjaTheme.orangeGradient : null,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(
              icono,
              size: 20,
              color: seleccionado ? Colors.white : Colors.white70,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                titulo,
                style: TextStyle(
                  color: seleccionado ? Colors.white : Colors.white70,
                  fontWeight: seleccionado ? FontWeight.w700 : FontWeight.w500,
                  fontSize: 13.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
