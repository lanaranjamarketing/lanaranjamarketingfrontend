import 'package:flutter/material.dart';
import '../models/usuario_model.dart';
import '../services/api_service.dart';
import '../theme/naranja_theme.dart';
import 'servicios_view.dart';
import 'facturacion_view.dart';
import 'admin_servicios_view.dart';
import 'admin_clientes_view.dart';
import 'admin_vendedores_view.dart';
import 'admin_presupuestos_view.dart';
import 'proyectos_view.dart';
import 'login_screen.dart';
import 'configuracion_view.dart';

class DashboardShell extends StatefulWidget {
  final UsuarioModel usuario;
  const DashboardShell({super.key, required this.usuario});

  @override
  State<DashboardShell> createState() => _DashboardShellState();
}

class _DashboardShellState extends State<DashboardShell> {
  int _selectedIndex = 0;

  String get _rol => widget.usuario.rol.toLowerCase();
  bool get _esAdmin => _rol == 'admin';
  bool get _esVendedor => _rol == 'vendedor';

  Future<void> _cerrarSesion() async {
    await ApiService.logout();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> vistas;
    if (_esAdmin) {
      vistas = [
        const AdminServiciosView(),
        const AdminClientesView(),
        const AdminVendedoresView(),
        const AdminPresupuestosView(),
        ProyectosView(clienteId: widget.usuario.id),
        const ConfiguracionView(),
      ];
    } else if (_esVendedor) {
      vistas = [
        const AdminServiciosView(),
        const AdminClientesView(),
        ProyectosView(clienteId: widget.usuario.id),
      ];
    } else {
      vistas = [
        ServiciosView(usuario: widget.usuario),
        FacturacionView(usuario: widget.usuario),
        ProyectosView(clienteId: widget.usuario.id),
      ];
    }

    final safeIndex = _selectedIndex < vistas.length ? _selectedIndex : 0;

    return Scaffold(
      backgroundColor: NaranjaTheme.backgroundLight,
      body: Row(
        children: [
          Container(
            width: 260,
            color: NaranjaTheme.darkCharcoal,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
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
                    const SizedBox(width: 12),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'LA NARANJA',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                            letterSpacing: 1.4,
                          ),
                        ),
                        Text(
                          'MARKETING',
                          style: TextStyle(
                            color: NaranjaTheme.primaryOrange,
                            fontWeight: FontWeight.w700,
                            fontSize: 9.5,
                            letterSpacing: 2.8,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 36),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    _esAdmin
                        ? 'PANEL ADMINISTRATIVO'
                        : _esVendedor
                            ? 'PANEL DE VENDEDOR'
                            : 'MENÚ PRINCIPAL',
                    style: const TextStyle(
                      color: Colors.white38,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                if (_esAdmin) ...[
                  _navItem(0, Icons.dns_rounded, 'Servicios'),
                  const SizedBox(height: 6),
                  _navItem(1, Icons.people_alt_rounded, 'Clientes'),
                  const SizedBox(height: 6),
                  _navItem(2, Icons.badge_rounded, 'Vendedores'),
                  const SizedBox(height: 6),
                  _navItem(3, Icons.request_quote_rounded, 'Presupuestos'),
                  const SizedBox(height: 6),
                  _navItem(4, Icons.folder_special_rounded, 'Proyectos'),
                  const SizedBox(height: 6),
                  _navItem(5, Icons.settings_rounded, 'Configuración'),
                ] else if (_esVendedor) ...[
                  _navItem(0, Icons.layers_rounded, 'Servicios y Comisiones'),
                  const SizedBox(height: 6),
                  _navItem(1, Icons.people_alt_rounded, 'Mis Clientes'),
                  const SizedBox(height: 6),
                  _navItem(2, Icons.folder_special_rounded, 'Proyectos'),
                ] else ...[
                  _navItem(0, Icons.layers_rounded, 'Servicios Activos'),
                  const SizedBox(height: 6),
                  _navItem(1, Icons.receipt_long_rounded,
                      'Facturas y Presupuestos'),
                  const SizedBox(height: 6),
                  _navItem(2, Icons.folder_special_rounded, 'Proyectos'),
                ],
                const Spacer(),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.06),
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
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        widget.usuario.rol.toUpperCase(),
                        style: const TextStyle(
                            color: NaranjaTheme.primaryOrange,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1),
                      ),
                      const SizedBox(height: 12),
                      InkWell(
                        onTap: _cerrarSesion,
                        child: const Row(
                          children: [
                            Icon(Icons.logout_rounded,
                                color: NaranjaTheme.primaryOrange, size: 16),
                            SizedBox(width: 8),
                            Text(
                              'Cerrar sesión',
                              style: TextStyle(
                                color: NaranjaTheme.primaryOrange,
                                fontWeight: FontWeight.w700,
                                fontSize: 12.5,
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
          Expanded(
            child: vistas[safeIndex],
          ),
        ],
      ),
    );
  }

  Widget _navItem(int index, IconData icon, String label) {
    final active = _selectedIndex == index;
    return InkWell(
      onTap: () => setState(() => _selectedIndex = index),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          gradient: active ? NaranjaTheme.orangeGradient : null,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(icon, color: active ? Colors.white : Colors.white60, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: active ? Colors.white : Colors.white70,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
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