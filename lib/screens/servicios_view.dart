import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../theme/naranja_theme.dart';
import '../models/usuario_model.dart';
import '../models/servicio_model.dart';
import '../services/api_service.dart';

class ServiciosView extends StatefulWidget {
  final UsuarioModel usuario;

  const ServiciosView({super.key, required this.usuario});

  @override
  State<ServiciosView> createState() => _ServiciosViewState();
}

class _ServiciosViewState extends State<ServiciosView> {
  late Future<List<ServicioModel>> _serviciosFuture;
  final _currency = NumberFormat.currency(locale: 'en_US', symbol: '\$');

  @override
  void initState() {
    super.initState();
    _recargar();
  }

  void _recargar() {
    setState(() {
      _serviciosFuture = ApiService.getServiciosActivos(widget.usuario.id);
    });
  }

  IconData _iconoCategoria(String cat) {
    switch (cat.toLowerCase()) {
      case 'websites':
        return Icons.language_rounded;
      case 'app':
        return Icons.phone_iphone_rounded;
      case 'diseño':
        return Icons.palette_outlined;
      case 'social media':
        return Icons.campaign_outlined;
      default:
        return Icons.dns_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<ServicioModel>>(
      future: _serviciosFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: NaranjaTheme.primaryOrange),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Error al cargar servicios: ${snapshot.error}'),
                const SizedBox(height: 12),
                ElevatedButton(
                    onPressed: _recargar, child: const Text('Reintentar')),
              ],
            ),
          );
        }

        final servicios = snapshot.data ?? [];
        final activos = servicios.where((s) => s.estado == 'Activo').length;
        final totalMensual = servicios.fold<double>(
          0.0,
          (suma, item) => suma + item.montoMensual,
        );

        return SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Cabecera
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hola, ${widget.usuario.nombre}',
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: NaranjaTheme.darkCharcoal,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Resumen de tus activos digitales y servicios contratados',
                        style: TextStyle(
                            color: NaranjaTheme.mutedSlate, fontSize: 14),
                      ),
                    ],
                  ),
                  IconButton.filledTonal(
                    onPressed: _recargar,
                    icon: const Icon(Icons.refresh_rounded),
                    tooltip: 'Actualizar datos',
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Tarjetas KPI Bento
              Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  _kpiCard(
                    titulo: 'Servicios Activos',
                    valor: '$activos de ${servicios.length}',
                    icono: Icons.check_circle_outline_rounded,
                    destacada: true,
                  ),
                  _kpiCard(
                    titulo: 'Inversión Mensual',
                    valor: _currency.format(totalMensual),
                    icono: Icons.payments_outlined,
                  ),
                  _kpiCard(
                    titulo: 'Soporte Directo',
                    valor: '+1 347 7976771',
                    icono: Icons.support_agent_rounded,
                  ),
                ],
              ),
              const SizedBox(height: 28),

              const Text(
                'Detalle de Servicios',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: NaranjaTheme.darkCharcoal,
                ),
              ),
              const SizedBox(height: 14),

              if (servicios.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(36),
                  decoration: BoxDecoration(
                    color: NaranjaTheme.surfaceWhite,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: const Center(
                    child: Text(
                      'Aún no tienes servicios registrados en tu cuenta.',
                      style: TextStyle(color: NaranjaTheme.mutedSlate),
                    ),
                  ),
                )
              else
                LayoutBuilder(
                  builder: (context, constraints) {
                    final columnas = constraints.maxWidth > 950
                        ? 3
                        : (constraints.maxWidth > 600 ? 2 : 1);
                    final anchoTarjeta =
                        (constraints.maxWidth - (16 * (columnas - 1))) /
                            columnas;

                    return Wrap(
                      spacing: 16,
                      runSpacing: 16,
                      children: servicios.map((srv) {
                        return SizedBox(
                          width: anchoTarjeta,
                          child: Card(
                            child: Padding(
                              padding: const EdgeInsets.all(22),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(10),
                                        decoration: BoxDecoration(
                                          color: NaranjaTheme.softOrangeBg,
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        child: Icon(
                                          _iconoCategoria(srv.categoria),
                                          color: NaranjaTheme.primaryOrange,
                                          size: 22,
                                        ),
                                      ),
                                      _badgeEstado(srv.estado),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    srv.categoria.toUpperCase(),
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: NaranjaTheme.primaryOrange,
                                      letterSpacing: 1,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    srv.nombreServicio,
                                    style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  if (srv.dominioOProyecto.isNotEmpty) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      srv.dominioOProyecto,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: NaranjaTheme.mutedSlate,
                                      ),
                                    ),
                                  ],
                                  const Divider(height: 28),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const Text(
                                            'Tarifa',
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: NaranjaTheme.mutedSlate,
                                            ),
                                          ),
                                          Text(
                                            '${_currency.format(srv.montoMensual)}/mes',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                              fontSize: 14,
                                            ),
                                          ),
                                        ],
                                      ),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.end,
                                        children: [
                                          const Text(
                                            'Renovación',
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: NaranjaTheme.mutedSlate,
                                            ),
                                          ),
                                          Text(
                                            srv.fechaRenovacion ?? 'Continua',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w600,
                                              fontSize: 13,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _kpiCard({
    required String titulo,
    required String valor,
    required IconData icono,
    bool destacada = false,
  }) {
    return Container(
      width: 250,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color:
            destacada ? NaranjaTheme.darkCharcoal : NaranjaTheme.surfaceWhite,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.black.withValues(alpha: 0.05)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: destacada
                  ? NaranjaTheme.primaryOrange.withValues(alpha: 0.2)
                  : NaranjaTheme.softOrangeBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icono, color: NaranjaTheme.primaryOrange, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: TextStyle(
                    fontSize: 12,
                    color: destacada ? Colors.white60 : NaranjaTheme.mutedSlate,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  valor,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: destacada ? Colors.white : NaranjaTheme.darkCharcoal,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _badgeEstado(String estado) {
    final esActivo = estado == 'Activo';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: esActivo ? const Color(0xFFE8F8EE) : const Color(0xFFFFF4E5),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        estado,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: esActivo ? const Color(0xFF15803D) : const Color(0xFFB45309),
        ),
      ),
    );
  }
}
