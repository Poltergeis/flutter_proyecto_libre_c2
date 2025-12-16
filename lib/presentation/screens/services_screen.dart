import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../domain/entities/transaction.dart';
import '../providers/finance_provider.dart';
import '../widgets/service_button.dart';

class ServicesScreen extends StatelessWidget {
  const ServicesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final services = [
      {'name': 'Electricidad', 'icon': Icons.bolt, 'amount': 150.0},
      {'name': 'Agua', 'icon': Icons.water_drop, 'amount': 80.0},
      {'name': 'Internet', 'icon': Icons.wifi, 'amount': 200.0},
      {'name': 'Teléfono', 'icon': Icons.phone, 'amount': 120.0},
      {'name': 'Gas', 'icon': Icons.local_fire_department, 'amount': 100.0},
      {'name': 'Cable', 'icon': Icons.tv, 'amount': 180.0},
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pago de Servicios'),
      ),
      body: Consumer<FinanceProvider>(
        builder: (context, provider, child) {
          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 1.2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: services.length,
            itemBuilder: (context, index) {
              final service = services[index];
              return ServiceButton(
                name: service['name'] as String,
                icon: service['icon'] as IconData,
                amount: service['amount'] as double,
                onPressed: provider.isLoading
                    ? () {}
                    : () => _handleServicePayment(
                          context,
                          service['name'] as String,
                          service['amount'] as double,
                        ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _handleServicePayment(
    BuildContext context,
    String serviceName,
    double amount,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Pagar $serviceName'),
        content: Text('¿Desea pagar \$${amount.toStringAsFixed(2)}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Pagar'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      final provider = context.read<FinanceProvider>();
      final success = await provider.processTransaction(
        serviceName,
        amount,
        TransactionType.service,
      );

      if (context.mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Pago de $serviceName realizado')),
          );
          context.pop();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Saldo insuficiente')),
          );
        }
      }
    }
  }
}