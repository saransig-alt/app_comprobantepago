import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class RegisterPaymentPage extends StatefulWidget {
  const RegisterPaymentPage({super.key});

  @override
  State<RegisterPaymentPage> createState() => _RegisterPaymentPageState();
}

class _RegisterPaymentPageState extends State<RegisterPaymentPage> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  final TextEditingController _nombreController = TextEditingController();
  final TextEditingController _cedulaController = TextEditingController();
  final TextEditingController _conceptoController = TextEditingController();
  final TextEditingController _bancoController = TextEditingController();
  final TextEditingController _comprobanteController = TextEditingController();
  final TextEditingController _fechaController = TextEditingController();
  final TextEditingController _montoController = TextEditingController();

  Future<void> _guardarComprobante() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final user = FirebaseAuth.instance.currentUser;

      await FirebaseFirestore.instance.collection('comprobantes').add({
        'uidUsuario': user?.uid ?? 'Desconocido',
        'nombreEstudiante': _nombreController.text.trim(),
        'cedula': _cedulaController.text.trim(),
        'conceptoPago': _conceptoController.text.trim(),
        'banco': _bancoController.text.trim(),
        'numeroComprobante': _comprobanteController.text.trim(),
        'fechaTransferencia': _fechaController.text.trim(),
        'monto': double.tryParse(_montoController.text.trim()) ?? 0.0,
        'fechaRegistro': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Comprobante registrado con éxito'),
              backgroundColor: Colors.green),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('Error al guardar en Firestore: $e'),
            backgroundColor: Colors.redAccent),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _abrirCamaraEscaneo() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          title: const Text('Escaneando Código QR...',
              textAlign: TextAlign.center),
          content: SizedBox(
            width: 320,
            height: 320,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: MobileScanner(
                fit: BoxFit.cover,
                onDetect: (capture) {
                  final List<Barcode> barcodes = capture.barcodes;
                  for (final barcode in barcodes) {
                    if (barcode.rawValue != null) {
                      final String datosObtenidos = barcode.rawValue!;
                      Navigator.pop(context);
                      _procesarDatosQR(datosObtenidos);
                      break;
                    }
                  }
                },
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar',
                  style: TextStyle(color: Colors.redAccent)),
            ),
          ],
        );
      },
    );
  }

  void _procesarDatosQR(String datosLeidos) {
    try {
      List<String> partes = datosLeidos.split(',');
      if (partes.length >= 6) {
        setState(() {
          _nombreController.text = partes[0].trim();
          _cedulaController.text = partes[1].trim();
          _bancoController.text = partes[2].trim();
          _comprobanteController.text = partes[3].trim();
          _fechaController.text = partes[4].trim();
          _montoController.text = partes[5].trim();

          _conceptoController.clear();
        });
      } else {
        setState(() {
          _conceptoController.text = datosLeidos;
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Error al procesar la estructura del QR'),
            backgroundColor: Colors.amber),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: AppBar(
        title: const Text('Registrar Pago',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        centerTitle: true,
        backgroundColor: Colors.blueAccent,
        elevation: 0,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ElevatedButton.icon(
                        onPressed: _abrirCamaraEscaneo,
                        icon: const Icon(Icons.camera_alt),
                        label: const Text('Escanear Código QR'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFE3F2FD),
                          foregroundColor: Colors.blueAccent,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                          textStyle: const TextStyle(
                              fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(height: 24),
                      const Row(
                        children: [
                          Icon(Icons.edit_note, color: Colors.grey),
                          SizedBox(width: 8),
                          Text(
                            'Campos del Comprobante',
                            style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey),
                          ),
                        ],
                      ),
                      const Divider(height: 24, thickness: 1),
                      _buildTextField(
                          _nombreController, 'Estudiante', Icons.person),
                      _buildTextField(_cedulaController, 'Cédula', Icons.badge,
                          keyboardType: TextInputType.number),
                      _buildTextField(_conceptoController, 'Concepto de Pago',
                          Icons.description),
                      _buildTextField(_bancoController, 'Banco Emisor',
                          Icons.account_balance),
                      _buildTextField(_comprobanteController,
                          'Número de Comprobante', Icons.receipt_long,
                          keyboardType: TextInputType.number),
                      _buildTextField(
                          _fechaController,
                          'Fecha de Transferencia (DD/MM/AAAA)',
                          Icons.calendar_today),
                      _buildTextField(
                          _montoController, 'Monto', Icons.attach_money,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true)),
                      const SizedBox(height: 16),
                      _isLoading
                          ? const Center(child: CircularProgressIndicator())
                          : ElevatedButton(
                              onPressed: _guardarComprobante,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blueAccent,
                                foregroundColor: Colors.white,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12)),
                                textStyle: const TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.bold),
                                elevation: 2,
                              ),
                              child: const Text('Guardar Registro'),
                            ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
      TextEditingController controller, String label, IconData icon,
      {TextInputType keyboardType = TextInputType.text}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: Colors.blueAccent),
          filled: true,
          fillColor: const Color(0xFFF8FAFC),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.black12),
          ),
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Este campo es obligatorio';
          }
          return null;
        },
      ),
    );
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _cedulaController.dispose();
    _conceptoController.dispose();
    _bancoController.dispose();
    _comprobanteController.dispose();
    _fechaController.dispose();
    _montoController.dispose();
    super.dispose();
  }
}
