import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/carrito_provider.dart';
import '../../services/compra_service.dart';
import '../compra/historial_compras_screen.dart';

class CarritoScreen extends StatefulWidget {
  const CarritoScreen({Key? key}) : super(key: key);

  @override
  State<CarritoScreen> createState() => _CarritoScreenState();
}

class _CarritoScreenState extends State<CarritoScreen> {
  final CompraService _compraService = CompraService();

  Future<void> _procesarCompra() async {
    final authProvider = context.read<AuthProvider>();
    final carritoProvider = context.read<CarritoProvider>();

    if (authProvider.userId == null) return;

     final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar Compra'),
        content: Text(
          '¿Deseas procesar la compra por un total de ₡${carritoProvider.total.toStringAsFixed(2)}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6F4E37),
              foregroundColor: Colors.white,
            ),
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );

    if (confirmar == true && mounted) {
      final result = await _compraService.procesarCompra(
        idUsuario: authProvider.userId!,
      );

      if (result['success'] && mounted) {
         carritoProvider.limpiarCarrito();

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('¡Compra realizada con éxito!'),
            backgroundColor: Colors.green,
          ),
        );

         Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const HistorialComprasScreen(),
          ),
        );
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Error al procesar compra'),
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
        title: const Text('Mi Carrito'),
        backgroundColor: const Color(0xFF6F4E37),
        foregroundColor: Colors.white,
      ),
      body: Consumer<CarritoProvider>(
        builder: (context, carritoProvider, child) {
          if (carritoProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!carritoProvider.tieneProductos) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.shopping_cart_outlined,
                    size: 100,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Tu carrito está vacío',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Agrega productos para continuar',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: carritoProvider.productos.length,
                  itemBuilder: (context, index) {
                    final item = carritoProvider.productos[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                             Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                color: Colors.grey[200],
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(
                                Icons.coffee,
                                size: 30,
                                color: Colors.grey[400],
                              ),
                            ),

                            const SizedBox(width: 12),

                             Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.nombre,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '₡${item.precio.toStringAsFixed(2)}',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  
                                  // Controles de cantidad
                                  Row(
                                    children: [
                                      // Botón disminuir
                                      Container(
                                        width: 32,
                                        height: 32,
                                        decoration: BoxDecoration(
                                          border: Border.all(color: Colors.grey),
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: IconButton(
                                          padding: EdgeInsets.zero,
                                          iconSize: 18,
                                          onPressed: item.cantidad > 1
                                              ? () async {
                                                  final authProvider = context.read<AuthProvider>();
                                                  if (authProvider.userId != null) {
                                                    await carritoProvider.actualizarCantidad(
                                                      idDetalle: item.idDetalle,
                                                      nuevaCantidad: item.cantidad - 1,
                                                      idUsuario: authProvider.userId!,
                                                    );
                                                  }
                                                }
                                              : null,
                                          icon: const Icon(Icons.remove),
                                        ),
                                      ),
                                      
                                      Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 12),
                                        child: Text(
                                          '${item.cantidad}',
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      
                                      // Botón aumentar
                                      Container(
                                        width: 32,
                                        height: 32,
                                        decoration: BoxDecoration(
                                          border: Border.all(color: Colors.grey),
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: IconButton(
                                          padding: EdgeInsets.zero,
                                          iconSize: 18,
                                          onPressed: () async {
                                            final authProvider = context.read<AuthProvider>();
                                            if (authProvider.userId != null) {
                                              await carritoProvider.actualizarCantidad(
                                                idDetalle: item.idDetalle,
                                                nuevaCantidad: item.cantidad + 1,
                                                idUsuario: authProvider.userId!,
                                              );
                                            }
                                          },
                                          icon: const Icon(Icons.add),
                                        ),
                                      ),
                                      
                                      const Spacer(),
                                      
                                      // Botón eliminar
                                      IconButton(
                                        onPressed: () async {
                                          // Confirmar eliminación
                                          final confirmar = await showDialog<bool>(
                                            context: context,
                                            builder: (context) => AlertDialog(
                                              title: const Text('Eliminar producto'),
                                              content: Text('¿Deseas eliminar "${item.nombre}" del carrito?'),
                                              actions: [
                                                TextButton(
                                                  onPressed: () => Navigator.pop(context, false),
                                                  child: const Text('Cancelar'),
                                                ),
                                                ElevatedButton(
                                                  onPressed: () => Navigator.pop(context, true),
                                                  style: ElevatedButton.styleFrom(
                                                    backgroundColor: Colors.red,
                                                    foregroundColor: Colors.white,
                                                  ),
                                                  child: const Text('Eliminar'),
                                                ),
                                              ],
                                            ),
                                          );

                                          if (confirmar == true && context.mounted) {
                                            final authProvider = context.read<AuthProvider>();
                                            if (authProvider.userId != null) {
                                              await carritoProvider.eliminarProducto(
                                                idDetalle: item.idDetalle,
                                                idUsuario: authProvider.userId!,
                                              );
                                            }
                                          }
                                        },
                                        icon: const Icon(Icons.delete_outline),
                                        color: Colors.red,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),

                            // Subtotal
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '₡${item.subtotal.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF6F4E37),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Resumen y botón de compra
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, -3),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // Campo de código promocional
                    _CodigoPromocionField(),
                    
                    const SizedBox(height: 16),
                    const Divider(),
                    const SizedBox(height: 16),

                    // Subtotal
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Subtotal:',
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                        Text(
                          '₡${carritoProvider.total.toStringAsFixed(2)}',
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),

                    // Descuento (si hay promoción)
                    if (carritoProvider.promocionAplicada != null) ...[
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.discount,
                                size: 18,
                                color: Colors.green,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Descuento (${carritoProvider.promocionAplicada!['descuento']}%):',
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: Colors.green,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            '-₡${carritoProvider.descuento.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 16,
                              color: Colors.green,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],

                    const SizedBox(height: 12),
                    const Divider(thickness: 2),
                    const SizedBox(height: 12),

                    // Total
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total:',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '₡${carritoProvider.totalConDescuento.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).primaryColor,
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 16),
                    
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _procesarCompra,
                        child: const Text(
                          'Procesar Compra',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

 class _CodigoPromocionField extends StatefulWidget {
  @override
  State<_CodigoPromocionField> createState() => _CodigoPromocionFieldState();
}

class _CodigoPromocionFieldState extends State<_CodigoPromocionField> {
  final _codigoController = TextEditingController();

  @override
  void dispose() {
    _codigoController.dispose();
    super.dispose();
  }

  Future<void> _aplicarCodigo() async {
    final carritoProvider = context.read<CarritoProvider>();
    final resultado = await carritoProvider.aplicarPromocion(_codigoController.text);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(resultado['message']),
          backgroundColor: resultado['success'] ? Colors.green : Colors.red,
        ),
      );

      if (resultado['success']) {
        _codigoController.clear();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CarritoProvider>(
      builder: (context, carritoProvider, child) {
         if (carritoProvider.promocionAplicada != null) {
          return Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Colors.green,
                width: 2,
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.check_circle,
                  color: Colors.green,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        carritoProvider.promocionAplicada!['nombre'],
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                      Text(
                        'Código: ${carritoProvider.promocionAplicada!['codigo']}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[700],
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.red),
                  onPressed: () {
                    carritoProvider.removerPromocion();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Promoción removida'),
                        backgroundColor: Colors.orange,
                      ),
                    );
                  },
                  tooltip: 'Remover promoción',
                ),
              ],
            ),
          );
        }

        // Campo para ingresar código
        return Row(
          children: [
            Expanded(
              child: TextField(
                controller: _codigoController,
                decoration: InputDecoration(
                  labelText: 'Código promocional',
                  hintText: 'Ej: BIENVENIDA10',
                  prefixIcon: const Icon(Icons.discount),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
                textCapitalization: TextCapitalization.characters,
                enabled: !carritoProvider.validandoCodigo,
              ),
            ),
            const SizedBox(width: 12),
            ElevatedButton(
              onPressed: carritoProvider.validandoCodigo
                  ? null
                  : _aplicarCodigo,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: carritoProvider.validandoCodigo
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Aplicar'),
            ),
          ],
        );
      },
    );
  }
}