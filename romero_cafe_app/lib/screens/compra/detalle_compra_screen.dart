import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../../config/api_config.dart';
import '../../models/compra.dart';

class DetalleCompraScreen extends StatefulWidget {
  final Compra compra;

  const DetalleCompraScreen({
    Key? key,
    required this.compra,
  }) : super(key: key);

  @override
  State<DetalleCompraScreen> createState() => _DetalleCompraScreenState();
}

class _DetalleCompraScreenState extends State<DetalleCompraScreen> {
  bool _isLoading = true;
  List<DetalleCompraItem> _productos = [];

  @override
  void initState() {
    super.initState();
    _cargarDetalle();
  }

  Future<void> _cargarDetalle() async {
    setState(() => _isLoading = true);

    try {
      print('🔵 Cargando detalle de compra ${widget.compra.idCompra}');
      
      final response = await http.get(
        Uri.parse('${ApiConfig.compras}/${widget.compra.idCompra}'),
        headers: ApiConfig.headers,
      );

      print('   Status Code: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<dynamic> productosJson = data['productos'];
        
        setState(() {
          _productos = productosJson
              .map((json) => DetalleCompraItem.fromJson(json))
              .toList();
          _isLoading = false;
        });

        print('✅ ${_productos.length} productos cargados');
      } else {
        setState(() => _isLoading = false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Error al cargar detalle de compra'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      print('❌ Error: $e');
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error de conexión: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle de Compra'),
        backgroundColor: const Color(0xFF6F4E37),
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Column(
                children: [
                  // Encabezado tipo factura
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: const Color(0xFF6F4E37),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.3),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.receipt_long,
                          size: 60,
                          color: Colors.white,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Romero Café Legacy',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Santa María de Dota, Costa Rica',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'Factura #${widget.compra.idCompra.toString().padLeft(6, '0')}',
                            style: const TextStyle(
                              color: Color(0xFF6F4E37),
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Información de la compra
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _InfoRow(
                          icon: Icons.calendar_today,
                          label: 'Fecha',
                          value: DateFormat('dd/MM/yyyy HH:mm')
                              .format(widget.compra.fechaCompra),
                        ),
                        const SizedBox(height: 8),
                        _InfoRow(
                          icon: Icons.person,
                          label: 'Cliente ID',
                          value: '#${widget.compra.idUsuario}',
                        ),
                        
                        const SizedBox(height: 24),
                        const Divider(thickness: 2),
                        const SizedBox(height: 16),

                        // Título de productos
                        const Text(
                          'Productos',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Lista de productos
                        ..._productos.map((producto) => _ProductoRow(
                          producto: producto,
                        )).toList(),

                        const SizedBox(height: 16),
                        const Divider(thickness: 2),
                        const SizedBox(height: 16),

                        // Subtotal y Total
                        _TotalRow(
                          label: 'Subtotal',
                          value: widget.compra.total,
                          isBold: false,
                        ),
                        const SizedBox(height: 8),
                        _TotalRow(
                          label: 'IVA (13%)',
                          value: widget.compra.total * 0.13,
                          isBold: false,
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFF6F4E37).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: _TotalRow(
                            label: 'TOTAL',
                            value: widget.compra.total * 1.13,
                            isBold: true,
                            isLarge: true,
                          ),
                        ),

                        const SizedBox(height: 32),

                        // Nota de agradecimiento
                        Center(
                          child: Column(
                            children: [
                              const Text(
                                '¡Gracias por su compra!',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF6F4E37),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Café de especialidad desde 1890',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[600],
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
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.grey[600]),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          value,
          style: const TextStyle(fontSize: 14),
        ),
      ],
    );
  }
}

class _ProductoRow extends StatelessWidget {
  final DetalleCompraItem producto;

  const _ProductoRow({required this.producto});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          // Icono
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              Icons.coffee,
              size: 24,
              color: Colors.grey[400],
            ),
          ),
          const SizedBox(width: 12),
          
           Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  producto.nombre,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '₡${producto.precioUnitario.toStringAsFixed(2)} x ${producto.cantidad}',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          
          // Subtotal
          Text(
            '₡${producto.subtotal.toStringAsFixed(2)}',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF6F4E37),
            ),
          ),
        ],
      ),
    );
  }
}

class _TotalRow extends StatelessWidget {
  final String label;
  final double value;
  final bool isBold;
  final bool isLarge;

  const _TotalRow({
    required this.label,
    required this.value,
    this.isBold = true,
    this.isLarge = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isLarge ? 20 : 16,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          '₡${value.toStringAsFixed(2)}',
          style: TextStyle(
            fontSize: isLarge ? 24 : 16,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            color: isLarge ? const Color(0xFF6F4E37) : Colors.black,
          ),
        ),
      ],
    );
  }
}

// Modelo para DetalleCompra
class DetalleCompraItem {
  final int idDetalleCompra;
  final int idProducto;
  final String nombre;
  final int cantidad;
  final double precioUnitario;
  final double subtotal;

  DetalleCompraItem({
    required this.idDetalleCompra,
    required this.idProducto,
    required this.nombre,
    required this.cantidad,
    required this.precioUnitario,
    required this.subtotal,
  });

  factory DetalleCompraItem.fromJson(Map<String, dynamic> json) {
    double parseNumero(dynamic valor) {
      if (valor is num) return valor.toDouble();
      if (valor is String) return double.parse(valor);
      return 0.0;
    }

    return DetalleCompraItem(
      idDetalleCompra: json['idDetalleCompra'] as int,
      idProducto: json['idProducto'] as int,
      nombre: json['nombre'] as String,
      cantidad: json['cantidad'] as int,
      precioUnitario: parseNumero(json['precioUnitario']),
      subtotal: parseNumero(json['subtotal']),
    );
  }
}