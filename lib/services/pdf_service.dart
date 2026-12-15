import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/documento_model.dart';
import '../models/usuario_model.dart';

class PdfService {
  static final _currency = NumberFormat.currency(locale: 'en_US', symbol: '\$');

  static Future<void> generarYMostrarPdf({
    required DocumentoModel documento,
    required UsuarioModel cliente,
  }) async {
    final pdf = pw.Document();

    final orangeColor = PdfColor.fromHex('#F97316');
    final amberColor = PdfColor.fromHex('#F59E0B');
    final darkColor = PdfColor.fromHex('#1D1D1F');
    final grayColor = PdfColor.fromHex('#6E6E73');
    final lightBg = PdfColor.fromHex('#F5F5F7');

    final tituloDoc = documento.esFactura ? 'FACTURA' : 'PRESUPUESTO';

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.letter,
        margin: const pw.EdgeInsets.all(40),
        build: (context) => [
          // Encabezado Corporativo
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'LA NARANJA',
                    style: pw.TextStyle(
                      fontSize: 22,
                      fontWeight: pw.FontWeight.bold,
                      letterSpacing: 2,
                      color: darkColor,
                    ),
                  ),
                  pw.Text(
                    'MARKETING LLC',
                    style: pw.TextStyle(
                      fontSize: 10,
                      letterSpacing: 4,
                      color: orangeColor,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.SizedBox(height: 8),
                  pw.Text(
                    'Hazleton, Pennsylvania 18201, United States',
                    style: pw.TextStyle(fontSize: 9, color: grayColor),
                  ),
                  pw.Text(
                    'hola@lanaranjamarketing.com',
                    style: pw.TextStyle(fontSize: 9, color: grayColor),
                  ),
                ],
              ),
              pw.Container(
                padding:
                    const pw.EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: pw.BoxDecoration(
                  color: lightBg,
                  borderRadius: pw.BorderRadius.circular(10),
                  border: pw.Border.all(color: orangeColor, width: 1),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text(
                      tituloDoc,
                      style: pw.TextStyle(
                        fontSize: 16,
                        fontWeight: pw.FontWeight.bold,
                        color: orangeColor,
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      'N° ${documento.numeroCorrelativo}',
                      style: pw.TextStyle(
                        fontSize: 11,
                        fontWeight: pw.FontWeight.bold,
                        color: darkColor,
                      ),
                    ),
                    pw.Text(
                      'Fecha: ${documento.fechaEmision}',
                      style: pw.TextStyle(fontSize: 9, color: grayColor),
                    ),
                    if (documento.fechaVencimiento != null)
                      pw.Text(
                        'Válido hasta: ${documento.fechaVencimiento}',
                        style: pw.TextStyle(fontSize: 9, color: grayColor),
                      ),
                  ],
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 28),

          // Datos del Cliente
          pw.Container(
            width: double.infinity,
            padding: const pw.EdgeInsets.all(14),
            decoration: pw.BoxDecoration(
              color: lightBg,
              borderRadius: pw.BorderRadius.circular(10),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'PREPARADO PARA:',
                  style: pw.TextStyle(
                    fontSize: 9,
                    fontWeight: pw.FontWeight.bold,
                    color: orangeColor,
                  ),
                ),
                pw.SizedBox(height: 4),
                pw.Text(
                  documento.clienteEmpresa?.isNotEmpty == true
                      ? '${documento.clienteEmpresa} (${documento.clienteNombre ?? cliente.nombre})'
                      : (documento.clienteNombre ?? cliente.nombre),
                  style: pw.TextStyle(
                    fontSize: 12,
                    fontWeight: pw.FontWeight.bold,
                    color: darkColor,
                  ),
                ),
                pw.Text(
                  documento.clienteEmail ?? cliente.email,
                  style: pw.TextStyle(fontSize: 10, color: grayColor),
                ),
                if (cliente.direccion != null && cliente.direccion!.isNotEmpty)
                  pw.Text(
                    cliente.direccion!,
                    style: pw.TextStyle(fontSize: 10, color: grayColor),
                  ),
              ],
            ),
          ),
          pw.SizedBox(height: 24),

          // Tabla de Ítems
          pw.TableHelper.fromTextArray(
            border: null,
            headerStyle: pw.TextStyle(
              color: PdfColors.white,
              fontWeight: pw.FontWeight.bold,
              fontSize: 10,
            ),
            headerDecoration: pw.BoxDecoration(
              color: darkColor,
              borderRadius: pw.BorderRadius.circular(6),
            ),
            cellStyle: pw.TextStyle(fontSize: 10, color: darkColor),
            cellPadding:
                const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            columnWidths: {
              0: const pw.FlexColumnWidth(4),
              1: const pw.FlexColumnWidth(1),
              2: const pw.FlexColumnWidth(1.5),
              3: const pw.FlexColumnWidth(1.5),
            },
            headers: [
              'Descripción del Servicio',
              'Cant.',
              'Precio Unit.',
              'Total'
            ],
            data: documento.items.map((item) {
              return [
                item.descripcion,
                item.cantidad.toString(),
                _currency.format(item.precioUnitario),
                _currency.format(item.totalLinea),
              ];
            }).toList(),
          ),
          pw.Divider(color: lightBg, thickness: 1.5),
          pw.SizedBox(height: 12),

          // Totales
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.end,
            children: [
              pw.Container(
                width: 210,
                child: pw.Column(
                  children: [
                    _filaTotal('Subtotal:',
                        _currency.format(documento.subtotal), grayColor),
                    pw.SizedBox(height: 4),
                    _filaTotal('Impuestos:',
                        _currency.format(documento.impuesto), grayColor),
                    pw.Divider(color: amberColor),
                    _filaTotal(
                      'TOTAL USD:',
                      _currency.format(documento.total),
                      orangeColor,
                      esNegrita: true,
                    ),
                  ],
                ),
              ),
            ],
          ),

          if (documento.notas != null && documento.notas!.isNotEmpty) ...[
            pw.SizedBox(height: 24),
            pw.Text(
              'Notas y Condiciones:',
              style: pw.TextStyle(
                fontSize: 10,
                fontWeight: pw.FontWeight.bold,
                color: darkColor,
              ),
            ),
            pw.SizedBox(height: 4),
            pw.Text(
              documento.notas!,
              style: pw.TextStyle(fontSize: 9, color: grayColor),
            ),
          ],

          pw.Spacer(),
          pw.Divider(color: lightBg),
          pw.Center(
            child: pw.Text(
              '© 2026 La Naranja Marketing LLC • Hazleton, PA • International Brand Studio',
              style: pw.TextStyle(fontSize: 8, color: grayColor),
            ),
          ),
        ],
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: '${documento.numeroCorrelativo}.pdf',
    );
  }

  static pw.Widget _filaTotal(
    String label,
    String valor,
    PdfColor color, {
    bool esNegrita = false,
  }) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(
          label,
          style: pw.TextStyle(
            fontSize: esNegrita ? 12 : 10,
            fontWeight: esNegrita ? pw.FontWeight.bold : pw.FontWeight.normal,
            color: color,
          ),
        ),
        pw.Text(
          valor,
          style: pw.TextStyle(
            fontSize: esNegrita ? 12 : 10,
            fontWeight: esNegrita ? pw.FontWeight.bold : pw.FontWeight.normal,
            color: color,
          ),
        ),
      ],
    );
  }
}
