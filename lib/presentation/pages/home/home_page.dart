import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Meus Carros')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FilledButton(
              onPressed: () => context.go('/vehicles'),
              child: const Text('Ir para Lista de Veículos'),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () => context.go('/vehicle/1'),
              child: const Text('Abrir Detalhes (exemplo id=1)'),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Speed-dial/ações rápidas virão no próximo passo'),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
