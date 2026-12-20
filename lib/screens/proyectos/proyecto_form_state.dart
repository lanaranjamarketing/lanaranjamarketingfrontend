import 'dart:typed_data';
import 'package:flutter/material.dart';

class ProyectoFormState {
  int? clienteId;
  String? clienteNombre;
  String tipoProyecto = 'Landing page';
  int? vendedorId; // null = asignado al Admin
  String? codigoVendedor;

  final dominioCtrl = TextEditingController();
  String extensionDominio = '.com';
  String rubro = 'Comercio / Tienda';

  Uint8List? logoBytes;
  String? logoNombre;

  final Map<String, TextEditingController> seccionesCtrl = {
    'Home': TextEditingController(),
    'Nosotros': TextEditingController(),
    'Servicios': TextEditingController(),
    'Historia': TextEditingController(),
    'Contacto': TextEditingController(),
    'Mision': TextEditingController(),
    'Vision': TextEditingController(),
    'Otro': TextEditingController(),
  };

  // Datos devueltos por el servidor tras procesar
  int? proyectoId;
  String? logoProcesadoUrl;
  List<dynamic> paletas = [];
  String promptGenerado = '';
  int disenoSeleccionado = 1;

  void dispose() {
    dominioCtrl.dispose();
    for (final c in seccionesCtrl.values) {
      c.dispose();
    }
  }
}