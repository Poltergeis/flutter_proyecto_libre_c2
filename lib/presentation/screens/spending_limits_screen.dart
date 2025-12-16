import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/finance_provider.dart';
import '../widgets/spending_limit_card.dart';

class SpendingLimitsScreen extends StatelessWidget {
  const SpendingLimitsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Límites de Gasto'),
      ),
      body: Consumer<FinanceProvider>(
        builder: (context, provider, child) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (provider.spendingLimits.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: Text('No hay límites configurados'),
                  ),
                )
              else
                ...provider.spendingLimits.map(
                  (limit) => SpendingLimitCard(limit: limit),
                ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddLimitDialog(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showAddLimitDialog(BuildContext context) {
    final categoryController = TextEditingController();
    final limitController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nuevo Límite'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: categoryController,
              decoration: const InputDecoration(
                labelText: 'Categoría',
                hintText: 'Ej: Entretenimiento',
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: limitController,
              decoration: const InputDecoration(
                labelText: 'Límite',
                prefixText: '\$ ',
              ),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () async {
              final category = categoryController.text.trim();
              final limit = double.tryParse(limitController.text);

              if (category.isEmpty || limit == null || limit <= 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Datos inválidos')),
                );
                return;
              }

              final provider = context.read<FinanceProvider>();
              await provider.addSpendingLimit(category, limit);

              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Límite agregado')),
                );
              }
            },
            child: const Text('Agregar'),
          ),
        ],
      ),
    );
  }
}