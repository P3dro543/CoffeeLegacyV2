import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/auth_provider.dart';
import '../../services/compra_service.dart';
import '../../models/compra.dart';
import 'detalle_compra_screen.dart';

class HistorialComprasScreen extends StatefulWidget {
  const HistorialComprasScreen({Key? key}) : super(key: key);

  @override
  State<HistorialComprasScreen> createState() => _HistorialComprasScreenState();
}

class _HistorialComprasScreenState extends State<HistorialComprasScreen> {
  final CompraService _compraService = CompraService();
  List<Compra> _compras = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _cargarCompras();
  }

  Future<void> _cargarCompras() async {
    final authProvider = context.read<AuthProvider>();
    
    if (authProvider.userId == null) return;

    setState(() => _isLoading = true);
    
    final compras = await _compraService.obtenerComprasUsuario(
      authProvider.userId!,
    );
    
    setState(() {
      _compras = _compraService.ordenarPorFecha(compras);
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Historial de Compras'),
        backgroundColor: const Color(0xFF6F4E37),
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _compras.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.receipt_long,
                        size: 100,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No tienes compras',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _compras.length,
                  itemBuilder: (context, index) {
                    final compra = _compras[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: const Color(0xFF6F4E37),
                          child: const Icon(
                            Icons.shopping_bag,
                            color: Colors.white,
                          ),
                        ),
                        title: Text(
                          'Compra #${compra.idCompra}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Text(
                          DateFormat('dd/MM/yyyy HH:mm')
                              .format(compra.fechaCompra),
                        ),
                        trailing: Text(
                          '₡${compra.total.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF6F4E37),
                          ),
                        ),
                        onTap: () {
                           Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => DetalleCompraScreen(compra: compra),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
    );
  }
}