import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/producto.dart';
import '../../providers/auth_provider.dart';
import '../../providers/carrito_provider.dart';
import '../../widgets/producto_image_widget.dart';

class DetalleProductoScreen extends StatefulWidget {
  final Producto producto;

  const DetalleProductoScreen({
    Key? key,
    required this.producto,
  }) : super(key: key);

  @override
  State<DetalleProductoScreen> createState() => _DetalleProductoScreenState();
}

class _DetalleProductoScreenState extends State<DetalleProductoScreen> {
  int _cantidad = 1;

  void _agregarAlCarrito() async {
    final authProvider = context.read<AuthProvider>();
    final carritoProvider = context.read<CarritoProvider>();

    if (authProvider.userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Debes iniciar sesión'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final success = await carritoProvider.agregarProducto(
      idUsuario: authProvider.userId!,
      idProducto: widget.producto.idProducto,
      cantidad: _cantidad,
    );

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Producto agregado al carrito'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle del Producto'),
        backgroundColor: const Color(0xFF6F4E37),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
             ProductoImageWidget(
              imagenUrl: widget.producto.imagen,
              height: 300,
              width: double.infinity,
              fit: BoxFit.cover,
            ),

            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   Text(
                    widget.producto.nombre,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Precio
                  Text(
                    '₡${widget.producto.precio.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF6F4E37),
                    ),
                  ),

                  const SizedBox(height: 16),

                   Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: widget.producto.disponibilidad
                          ? Colors.green[100]
                          : Colors.red[100],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      widget.producto.disponibilidad
                          ? '✓ Disponible'
                          : '✗ Agotado',
                      style: TextStyle(
                        color: widget.producto.disponibilidad
                            ? Colors.green[900]
                            : Colors.red[900],
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),
                  const Divider(),
                  const SizedBox(height: 16),

                   const Text(
                    'Origen del Café',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  if (widget.producto.region != null) ...[
                    _InfoRow(
                      icon: Icons.location_on,
                      label: 'Región',
                      value: widget.producto.region!,
                    ),
                    const SizedBox(height: 8),
                  ],

                  if (widget.producto.proceso != null) ...[
                    _InfoRow(
                      icon: Icons.settings,
                      label: 'Proceso',
                      value: widget.producto.proceso!,
                    ),
                    const SizedBox(height: 8),
                  ],

                  if (widget.producto.tipoGrano != null) ...[
                    _InfoRow(
                      icon: Icons.grain,
                      label: 'Tipo de Grano',
                      value: widget.producto.tipoGrano!,
                    ),
                  ],

                  const SizedBox(height: 32),

                   Row(
                    children: [
                      const Text(
                        'Cantidad:',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 16),
                      IconButton(
                        onPressed: _cantidad > 1
                            ? () => setState(() => _cantidad--)
                            : null,
                        icon: const Icon(Icons.remove_circle_outline),
                        color: const Color(0xFF6F4E37),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '$_cantidad',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => setState(() => _cantidad++),
                        icon: const Icon(Icons.add_circle_outline),
                        color: const Color(0xFF6F4E37),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                   SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: widget.producto.disponibilidad
                          ? _agregarAlCarrito
                          : null,
                      icon: const Icon(Icons.shopping_cart),
                      label: const Text(
                        'Agregar al Carrito',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6F4E37),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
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
        Icon(icon, color: const Color(0xFF6F4E37), size: 20),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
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