import 'package:flutter/material.dart';
import 'proyecto_form_state.dart';

class Paso1ClienteTipo extends StatelessWidget {
  final ProyectoFormState state;
  final List<Map<String, dynamic>> clientes;
  final List<Map<String, dynamic>> vendedores;
  final VoidCallback onChanged;

  const Paso1ClienteTipo({
    super.key,
    required this.state,
    required this.clientes,
    required this.vendedores,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final tipos = ['Landing page', 'Web Corporativa', 'Tienda en linea'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButtonFormField<int>(
          initialValue: state.clienteId,
          decoration: const InputDecoration(
            labelText: 'Seleccionar Cliente *',
            prefixIcon: Icon(Icons.person_outline),
          ),
          items: clientes
              .map((c) {
                final id = int.tryParse(c['id'].toString());
                if (id == null) return null;
                return DropdownMenuItem<int>(
                  value: id,
                  child: Text('${c['nombre']} (${c['email']})'),
                );
              })
              .whereType<DropdownMenuItem<int>>()
              .toList(),
          onChanged: (v) {
            state.clienteId = v;
            onChanged();
          },
          validator: (v) => v == null ? 'Debes seleccionar un cliente' : null,
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          initialValue: state.tipoProyecto,
          decoration: const InputDecoration(
            labelText: 'Tipo de Proyecto (Promoción) *',
            prefixIcon: Icon(Icons.web_outlined),
          ),
          items: tipos
              .map((t) => DropdownMenuItem(value: t, child: Text(t)))
              .toList(),
          onChanged: (v) {
            if (v != null) state.tipoProyecto = v;
            onChanged();
          },
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<int?>(
          initialValue: state.vendedorId,
          decoration: const InputDecoration(
            labelText: 'Vendedor Asociado (Opcional)',
            helperText: 'Si no seleccionas ninguno, se asignará al Admin.',
            prefixIcon: Icon(Icons.badge_outlined),
          ),
          items: [
            const DropdownMenuItem<int?>(
              value: null,
              child: Text('Asignado al Admin (Sin vendedor)'),
            ),
            ...vendedores.map((v) {
              final id = int.tryParse(v['id'].toString());
              if (id == null) return null;
              return DropdownMenuItem<int?>(
                value: id,
                child: Text('${v['nombre']} • ${v['codigo_afiliado']}'),
              );
            }).whereType<DropdownMenuItem<int?>>(),
          ],
          onChanged: (v) {
            state.vendedorId = v;
            final vend = vendedores.where(
              (x) => int.tryParse(x['id'].toString()) == v,
            );
            state.codigoVendedor = vend.isNotEmpty
                ? vend.first['codigo_afiliado']?.toString()
                : null;
            onChanged();
          },
        ),
      ],
    );
  }
}
