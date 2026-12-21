import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class Paso1DatosProyecto extends StatefulWidget {
  final TextEditingController dominioCtrl;
  final TextEditingController rubroCtrl;
  final TextEditingController descNegocioCtrl;
  final TextEditingController refVisualCtrl;

  const Paso1DatosProyecto({
    super.key,
    required this.dominioCtrl,
    required this.rubroCtrl,
    required this.descNegocioCtrl,
    required this.refVisualCtrl,
  });

  @override
  State<Paso1DatosProyecto> createState() => _Paso1DatosProyectoState();
}

class _Paso1DatosProyectoState extends State<Paso1DatosProyecto> {
  static const List<String> _actividadesEconomicas = [
    'Abogados / Servicios Legales',
    'Agencia de Marketing / Publicidad',
    'Agencia de Viajes y Turismo',
    'Agricultura / Agroindustria',
    'Alimentos y Bebidas',
    'Arquitectura e Ingeniería',
    'Arte, Galerías y Antigüedades',
    'Automotriz / Concesionario',
    'Barbería / Peluquería',
    'Belleza, Estética y Spa',
    'Bienes Raíces / Inmobiliaria',
    'Cafetería / Panadería / Pastelería',
    'Carpintería y Ebanistería',
    'Catering y Organización de Eventos',
    'Clínica Médica / Hospital',
    'Clínica Odontológica / Dentista',
    'Comercio Electrónico (E-Commerce)',
    'Construcción y Remodelaciones',
    'Consultoría Empresarial / Negocios',
    'Contabilidad, Finanzas e Impuestos',
    'Cuidado de Niños / Guardería',
    'Deportes, Gimnasio y Fitness',
    'Diseño Gráfico / Branding',
    'Educación / Academia / Cursos Online',
    'Electricidad y Plomería',
    'Energía Solar y Renovable',
    'Entretenimiento / Música / DJ',
    'Ferretería y Materiales de Construcción',
    'Floristería y Jardinería',
    'Fotografía y Producción de Video',
    'Fumigación y Control de Plagas',
    'Hotelería y Hospedaje',
    'Iglesia / Organización Religiosa',
    'Imprenta y Personalización',
    'Joyería y Relojería',
    'Lavandería y Tintorería',
    'Limpieza Residencial y Comercial',
    'Logística, Carga y Mudanzas',
    'Manufactura e Industria',
    'Mascotas / Veterinaria / Pet Shop',
    'Mecánica y Taller Automotriz',
    'Moda, Ropa y Accesorios',
    'Mueblería y Decoración de Interiores',
    'ONG / Fundación sin Fines de Lucro',
    'Óptica y Salud Visual',
    'Peluquería y Estética Canina',
    'Psicología / Salud Mental / Coaching',
    'Restaurante / Comida Rápida / Food Truck',
    'Salud y Bienestar / Nutrición',
    'Seguridad Privada y Sistemas de Alarmas',
    'Seguros y Corretaje',
    'Servicios de IT / Soporte Técnico',
    'Software / Desarrollo de Apps / SaaS',
    'Supermercado / Bodega / Minimarket',
    'Tecnología y Venta de Electrónicos',
    'Telecomunicaciones / Internet',
    'Tienda de Regalos y Detalles',
    'Transporte / Taxi / Delivery',
    'Otro / Actividad No Listada',
  ];

  bool _verificando = false;
  bool? _dominioDisponible;
  String? _dominioVerificado;
  String? _mensajeEstado;

  String _limpiarDominio(String raw) {
    var d = raw.trim().toLowerCase();
    d = d.replaceAll(RegExp(r'^https?://'), '');
    d = d.replaceAll(RegExp(r'^www\.'), '');
    d = d.split('/').first;
    d = d.replaceAll(RegExp(r'[^a-z0-9.-]'), '');
    if (d.isNotEmpty && !d.contains('.')) {
      d = '$d.com';
    }
    return d;
  }

  Future<void> _verificarDominio() async {
    final dominio = _limpiarDominio(widget.dominioCtrl.text);
    if (dominio.isEmpty || dominio.length < 4) {
      setState(() {
        _dominioDisponible = null;
        _dominioVerificado = null;
        _mensajeEstado = 'Escribe un dominio válido (ej. tunegocio.com).';
      });
      return;
    }

    widget.dominioCtrl.text = dominio;
    setState(() {
      _verificando = true;
      _dominioDisponible = null;
      _dominioVerificado = dominio;
      _mensajeEstado = 'Consultando disponibilidad real en RDAP...';
    });

    try {
      final uri = Uri.parse('https://rdap.org/domain/${Uri.encodeComponent(dominio)}');
      final res = await http.get(
        uri,
        headers: {'Accept': 'application/rdap+json, application/json'},
      ).timeout(const Duration(seconds: 10));

      if (!mounted) return;
      if (res.statusCode == 404) {
        setState(() {
          _dominioDisponible = true;
          _mensajeEstado = '¡Excelente! "$dominio" está disponible para registrar.';
        });
      } else if (res.statusCode == 200) {
        setState(() {
          _dominioDisponible = false;
          _mensajeEstado = '"$dominio" ya se encuentra registrado. Prueba otro nombre o extensión.';
        });
      } else {
        setState(() {
          _dominioDisponible = null;
          _mensajeEstado = 'No se pudo confirmar "$dominio" (HTTP ${res.statusCode}).';
        });
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _dominioDisponible = null;
        _mensajeEstado = 'No se pudo conectar al servidor RDAP. Intenta de nuevo.';
      });
    } finally {
      if (mounted) setState(() => _verificando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final valorActual = widget.rubroCtrl.text.trim();
    final String? rubroSeleccionado =
        _actividadesEconomicas.contains(valorActual) ? valorActual : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '1. Datos del Proyecto y Negocio',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 16),

        // Dominio + Verificación real RDAP
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextFormField(
                controller: widget.dominioCtrl,
                decoration: const InputDecoration(
                  labelText: 'Dominio (verifica disponibilidad real)',
                  hintText: 'Ej. lachamba.com',
                  prefixIcon: Icon(Icons.language),
                ),
                onChanged: (_) {
                  if (_dominioVerificado != null &&
                      _limpiarDominio(widget.dominioCtrl.text) != _dominioVerificado) {
                    setState(() {
                      _dominioDisponible = null;
                      _mensajeEstado = null;
                    });
                  }
                },
              ),
            ),
            const SizedBox(width: 12),
            SizedBox(
              height: 52,
              child: ElevatedButton.icon(
                onPressed: _verificando ? null : _verificarDominio,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1D1D1F),
                  foregroundColor: Colors.white,
                ),
                icon: _verificando
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.search, size: 18),
                label: Text(_verificando ? 'Verificando...' : 'Verificar'),
              ),
            ),
          ],
        ),

        if (_mensajeEstado != null) ...[
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: _dominioDisponible == true
                  ? const Color(0xFFECFDF5)
                  : _dominioDisponible == false
                      ? const Color(0xFFFEF2F2)
                      : const Color(0xFFFFF7ED),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: _dominioDisponible == true
                    ? const Color(0xFFA7F3D0)
                    : _dominioDisponible == false
                        ? const Color(0xFFFECACA)
                        : const Color(0xFFFED7AA),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  _dominioDisponible == true
                      ? Icons.check_circle_outline
                      : _dominioDisponible == false
                          ? Icons.cancel_outlined
                          : Icons.info_outline,
                  size: 18,
                  color: _dominioDisponible == true
                      ? const Color(0xFF047857)
                      : _dominioDisponible == false
                          ? const Color(0xFFDC2626)
                          : const Color(0xFFF97316),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _mensajeEstado!,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: _dominioDisponible == true
                          ? const Color(0xFF047857)
                          : _dominioDisponible == false
                              ? const Color(0xFFDC2626)
                              : const Color(0xFF9A3412),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],

        const SizedBox(height: 16),

        // Rubro o actividad económica (Dropdown 59 opciones)
        DropdownButtonFormField<String>(
          value: rubroSeleccionado,
          isExpanded: true,
          decoration: const InputDecoration(
            labelText: 'Rubro o actividad económica',
            prefixIcon: Icon(Icons.business_center_outlined),
          ),
          hint: const Text('Selecciona una actividad económica'),
          items: _actividadesEconomicas
              .map(
                (act) => DropdownMenuItem<String>(
                  value: act,
                  child: Text(act, overflow: TextOverflow.ellipsis),
                ),
              )
              .toList(),
          onChanged: (v) {
            if (v != null) {
              setState(() => widget.rubroCtrl.text = v);
            }
          },
        ),

        const SizedBox(height: 16),

        // Descripción del negocio
        TextFormField(
          controller: widget.descNegocioCtrl,
          maxLines: 4,
          decoration: const InputDecoration(
            labelText: 'Descripción del Negocio',
            hintText: '¿Qué vende el cliente y cuál es su público objetivo?',
            alignLabelWithHint: true,
          ),
        ),

        const SizedBox(height: 16),

        // Referencias visuales (Estilo)
        TextFormField(
          controller: widget.refVisualCtrl,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Referencias visuales (Estilo)',
            hintText:
                'Enlaces de inspiración o estilo (minimalista, corporativo, moderno, etc.)',
            alignLabelWithHint: true,
          ),
        ),
      ],
    );
  }
}