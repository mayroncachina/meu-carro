import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/vehicle_list_vm.dart';

class VehicleListPage extends StatelessWidget {
  const VehicleListPage({super.key});

  Future<void> _openNew(BuildContext context) async {
    final result = await context.push<bool>('/vehicle/new');
    if (result == true && context.mounted) {
      await context.read<VehicleListVM>().fetch();
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<VehicleListVM>();

    return Scaffold(
      appBar: AppBar(title: const Text('Veículos')),
      body: Builder(
        builder: (_) {
          if (vm.loading)
            return const Center(child: CircularProgressIndicator());
          if (vm.error != null) return Center(child: Text(vm.error!));
          if (vm.items.isEmpty) {
            return Center(
              child: FilledButton(
                onPressed: () => _openNew(context),
                child: const Text('Adicionar primeiro veículo'),
              ),
            );
          }
          return ListView.separated(
            itemCount: vm.items.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (_, i) {
              final v = vm.items[i];
              return Dismissible(
                key: ValueKey(v.id),
                background: Container(
                  color: Colors.red,
                  alignment: Alignment.centerLeft,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                onDismissed: (_) => vm.remove(v.id),
                child: ListTile(
                  title: Text(v.name),
                  subtitle: Text(
                    '${v.brand} ${v.model} • ${v.year} • ${v.plate} • ${v.currentKm} km',
                  ),

                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.go('/vehicle/${v.id}'),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openNew(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}
