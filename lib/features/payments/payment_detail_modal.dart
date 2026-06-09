import 'package:flutter/material.dart';

class PaymentDetailModal extends StatelessWidget {
  final Map<String, dynamic> data;

  const PaymentDetailModal({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final String nombre = data['nombreEstudiante'] ?? 'Sin Nombre';
    final String cedula = data['cedula'] ?? 'Sin Cédula';
    final String concepto = data['conceptoPago'] ?? 'Sin Concepto';
    final String banco = data['banco'] ?? 'Sin Banco';
    final String comprobante = data['numeroComprobante'] ?? 'Sin Número';
    final String fecha = data['fechaTransferencia'] ?? 'Sin Fecha';
    final double monto = (data['monto'] ?? 0.0).toDouble();

    final String qrString =
        "$nombre,$cedula,$banco,$comprobante,$fecha,${monto.toStringAsFixed(2)}";

    return Container(
      padding: const EdgeInsets.all(24.0),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 50,
              height: 4,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const Text(
              'Detalle del Comprobante',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const Divider(height: 24),
            _buildInfoRow('Estudiante:', nombre),
            _buildInfoRow('Cédula:', cedula),
            _buildInfoRow('Concepto:', concepto),
            _buildInfoRow('Banco Emisor:', banco),
            _buildInfoRow('N° Comprobante:', comprobante),
            _buildInfoRow('Fecha:', fecha),
            _buildInfoRow('Monto Total:', '\$${monto.toStringAsFixed(2)}',
                isMonto: true),
            const SizedBox(height: 24),
            const Text(
              'Código QR de Verificación',
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey.shade200, width: 2),
                  boxShadow: const [
                    BoxShadow(
                        color: Colors.black12,
                        blurRadius: 6,
                        offset: Offset(0, 3))
                  ]),
              child: Image.network(
                'https://api.qrserver.com/v1/create-qr-code/?size=180x180&data=${Uri.encodeComponent(qrString)}',
                width: 160,
                height: 160,
                fit: BoxFit
                    .contain, // ¡CORREGIDO AQUÍ! Antes causaba el error por usar Alignment
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return const SizedBox(
                    width: 160,
                    height: 160,
                    child: Center(child: CircularProgressIndicator()),
                  );
                },
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: 160,
                    height: 160,
                    color: Colors.grey.shade100,
                    child:
                        const Icon(Icons.qr_code, size: 80, color: Colors.grey),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'ID: $comprobante',
              style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {bool isMonto = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(
                  fontWeight: FontWeight.w600, color: Colors.black54)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontWeight: isMonto ? FontWeight.bold : FontWeight.normal,
                color: isMonto ? Colors.green : Colors.black87,
                fontSize: isMonto ? 16 : 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
