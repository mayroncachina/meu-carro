import 'package:flutter/material.dart';
import 'package:meus_carros/domain/repositories/vehicle_repository.dart';
import 'package:meus_carros/presentation/viewmodels/vehicle_detail_vm.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/maintenance_list_vm.dart';
import '../../viewmodels/refuel_list_vm.dart';
import '../../viewmodels/expense_list_vm.dart';
import '../../viewmodels/document_list_vm.dart';
import '../../viewmodels/vehicle_summary_vm.dart';
import '../../../domain/repositories/maintenance_repository.dart';
import '../../../domain/repositories/refuel_repository.dart';
import '../../../domain/repositories/expense_repository.dart';
import '../../../domain/repositories/document_repository.dart';
import 'package:go_router/go_router.dart';

class VehicleDetailPage extends StatefulWidget {
  final String id;
  const VehicleDetailPage({super.key, required this.id});

  @override
  State<VehicleDetailPage> createState() => _VehicleDetailPageState();
}

class _VehicleDetailPageState extends State<VehicleDetailPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tab;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 5, vsync: this);
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  void _openActionsSheet(BuildContext context) {
    final int idx = _tab.index;
    final actions = _actionsForTab(context, idx, widget.id);

    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (_) {
        return SafeArea(
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: actions.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (_, i) {
              final a = actions[i];
              return ListTile(
                leading: Icon(a.icon),
                title: Text(a.label),
                subtitle: a.subtitle != null ? Text(a.subtitle!) : null,
                onTap: () async {
                  Navigator.pop(context);
                  if (a.onTap != null) {
                    final res = await a.onTap!.call();
                    if (!mounted) return;
                    if (res == true) {
                      // tenta atualizar os VMs das abas e do resumo (se presentes)
                      try {
                        context.read<VehicleSummaryVM>().fetch();
                      } catch (_) {}
                      try {
                        context.read<MaintenanceListVM>().fetch();
                      } catch (_) {}
                      try {
                        context.read<RefuelListVM>().fetch();
                      } catch (_) {}
                      try {
                        context.read<ExpenseListVM>().fetch();
                      } catch (_) {}
                      try {
                        context.read<DocumentListVM>().fetch();
                      } catch (_) {}

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('${a.label} concluído')),
                      );
                    }
                  }
                },
              );
            },
          ),
        );
      },
    );
  }

  List<_ActionItem> _actionsForTab(
    BuildContext ctx,
    int idx,
    String vehicleId,
  ) {
    Future<bool?> go(String route) => ctx.push<bool>(route);

    switch (idx) {
      case 0: // Resumo
        return [
          _ActionItem(
            Icons.local_gas_station,
            'Registrar abastecimento',
            onTap: () => go('/vehicle/$vehicleId/refuel/new'),
          ),
          _ActionItem(
            Icons.build,
            'Registrar manutenção',
            onTap: () => go('/vehicle/$vehicleId/maintenance/new'),
          ),
          _ActionItem(
            Icons.receipt_long,
            'Adicionar despesa',
            onTap: () => go('/vehicle/$vehicleId/expense/new'),
          ),
          _ActionItem(
            Icons.description,
            'Anexar documento',
            onTap: () => go('/vehicle/$vehicleId/document/new'),
          ),
          _ActionItem(
            Icons.speed,
            'Atualizar km atual',
            onTap: () async {
              final repo = ctx.read<VehicleRepository>();
              final detail = ctx.read<VehicleDetailVM>();
              final current = detail.vehicle?.currentKm ?? 0;

              final controller = TextEditingController(
                text: current > 0 ? '$current' : '',
              );
              final ok = await showDialog<bool>(
                context: ctx,
                builder:
                    (_) => AlertDialog(
                      title: const Text('Atualizar km atual'),
                      content: TextField(
                        controller: controller,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'KM'),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, false),
                          child: const Text('Cancelar'),
                        ),
                        FilledButton(
                          onPressed: () => Navigator.pop(ctx, true),
                          child: const Text('Salvar'),
                        ),
                      ],
                    ),
              );
              if (ok != true) return false;

              final newKm = int.tryParse(controller.text) ?? current;
              if (newKm <= current) {
                ScaffoldMessenger.of(ctx).showSnackBar(
                  const SnackBar(
                    content: Text('Informe um KM maior que o atual'),
                  ),
                );
                return false;
              }

              await repo.updateKm(widget.id, newKm);

              // refresh detalhe + resumo
              await detail.load(widget.id);
              try {
                await ctx.read<VehicleSummaryVM>().fetch();
              } catch (_) {}

              return true;
            },
          ),
        ];
      case 1: // Manutenções
        return [
          _ActionItem(
            Icons.build,
            'Registrar manutenção',
            subtitle: 'Tipo, data, km, custo',
            onTap: () => go('/vehicle/$vehicleId/maintenance/new'),
          ),
        ];
      case 2: // Abastecimentos
        return [
          _ActionItem(
            Icons.local_gas_station,
            'Registrar abastecimento',
            subtitle: 'Data, km, litros, valor',
            onTap: () => go('/vehicle/$vehicleId/refuel/new'),
          ),
        ];
      case 3: // Despesas
        return [
          _ActionItem(
            Icons.receipt_long,
            'Adicionar despesa',
            subtitle: 'IPVA, seguro, multas, outros',
            onTap: () => go('/vehicle/$vehicleId/expense/new'),
          ),
        ];
      case 4: // Documentos
        return [
          _ActionItem(
            Icons.description,
            'Anexar documento',
            subtitle: 'CRLV, apólice, notas',
            onTap: () => go('/vehicle/$vehicleId/document/new'),
          ),
        ];
      default:
        return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create:
          (ctx) =>
              VehicleDetailVM(ctx.read<VehicleRepository>())..load(widget.id),
      child: Consumer<VehicleDetailVM>(
        builder: (context, vm, _) {
          return Scaffold(
            appBar: AppBar(
              title: Text('Veículo #${widget.id}'),
              bottom: TabBar(
                controller: _tab,
                isScrollable: true,
                tabs: const [
                  Tab(text: 'Resumo', icon: Icon(Icons.directions_car)),
                  Tab(text: 'Manutenções', icon: Icon(Icons.build)),
                  Tab(
                    text: 'Abastecimentos',
                    icon: Icon(Icons.local_gas_station),
                  ),
                  Tab(text: 'Despesas', icon: Icon(Icons.receipt_long)),
                  Tab(text: 'Documentos', icon: Icon(Icons.description)),
                ],
              ),
            ),
            body: Builder(
              builder: (_) {
                if (vm.loading)
                  return const Center(child: CircularProgressIndicator());
                if (vm.error != null) return Center(child: Text(vm.error!));
                final v = vm.vehicle;
                if (v == null)
                  return const Center(child: Text('Veículo não encontrado'));

                return TabBarView(
                  controller: _tab,
                  children: [
                    // Resumo
                    ChangeNotifierProvider(
                      create:
                          (ctx) => VehicleSummaryVM(
                            vehicleId: widget.id,
                            maintRepo: ctx.read<MaintenanceRepository>(),
                            refuelRepo: ctx.read<RefuelRepository>(),
                            expenseRepo: ctx.read<ExpenseRepository>(),
                            docRepo: ctx.read<DocumentRepository>(),
                          )..fetch(),
                      child: _ResumoTab(vId: widget.id),
                    ),

                    // Manutenções
                    ChangeNotifierProvider(
                      create:
                          (ctx) => MaintenanceListVM(
                            ctx.read<MaintenanceRepository>(),
                            widget.id,
                          )..fetch(),
                      child: const _ManutencoesTabReal(),
                    ),

                    // Abastecimentos
                    ChangeNotifierProvider(
                      create:
                          (ctx) => RefuelListVM(
                            ctx.read<RefuelRepository>(),
                            widget.id,
                          )..fetch(),
                      child: const _AbastecimentosTabReal(),
                    ),

                    // Despesas
                    ChangeNotifierProvider(
                      create:
                          (ctx) => ExpenseListVM(
                            ctx.read<ExpenseRepository>(),
                            widget.id,
                          )..fetch(),
                      child: const _DespesasTabReal(),
                    ),

                    // Documentos
                    ChangeNotifierProvider(
                      create:
                          (ctx) => DocumentListVM(
                            ctx.read<DocumentRepository>(),
                            widget.id,
                          )..fetch(),
                      child: const _DocumentosTabReal(),
                    ),
                  ],
                );
              },
            ),
            floatingActionButton: FloatingActionButton.extended(
              onPressed: () => _openActionsSheet(context),
              icon: const Icon(Icons.add),
              label: const Text('Ações'),
            ),
          );
        },
      ),
    );
  }
}

class _ActionItem {
  final IconData icon;
  final String label;
  final String? subtitle;
  final Future<bool?> Function()? onTap;
  _ActionItem(this.icon, this.label, {this.subtitle, this.onTap});
}

/// ====== CONTEÚDO DAS ABAS (placeholders elegantes) ======

class _ResumoTab extends StatelessWidget {
  final String vId;

  const _ResumoTab({required this.vId});

  @override
  Widget build(BuildContext context) {
    final sum = context.watch<VehicleSummaryVM>();
    final detail = context.watch<VehicleDetailVM>();
    final v = detail.vehicle;
    final text = Theme.of(context).textTheme;

    if (sum.loading || detail.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (sum.error != null) return Center(child: Text(sum.error!));
    if (detail.error != null) return Center(child: Text(detail.error!));

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Resumo do veículo #$vId', style: text.titleLarge),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _KpiCard(
              title: 'KM atual',
              value: v != null ? '${v.currentKm} km' : '—',
            ),
            _KpiCard(title: 'Manutenções', value: '${sum.maintCount}'),
            _KpiCard(title: 'Abastecimentos', value: '${sum.refuelCount}'),
            _KpiCard(title: 'Docs a vencer (30d)', value: '${sum.docToExpire}'),
            _KpiCard(
              title: 'Gasto no mês',
              value: 'R\$ ${sum.monthSpend.toStringAsFixed(2)}',
            ),
            _KpiCard(
              title: 'Consumo médio',
              value:
                  sum.avgKmPerL > 0
                      ? '${sum.avgKmPerL.toStringAsFixed(2)} km/L'
                      : '—',
            ),
          ],
        ),
      ],
    );
  }
}

class _ManutencoesTabReal extends StatelessWidget {
  const _ManutencoesTabReal();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MaintenanceListVM>();
    if (vm.loading) return const Center(child: CircularProgressIndicator());
    if (vm.error != null) return Center(child: Text(vm.error!));
    if (vm.items.isEmpty) {
      return const _EmptyStateList(
        icon: Icons.build,
        title: 'Sem manutenções',
        cta: 'Registrar manutenção',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(8),
      itemCount: vm.items.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (_, i) {
        final m = vm.items[i];
        return ListTile(
          leading: const Icon(Icons.build),
          title: Text(m.type),
          subtitle: Text(
            '${m.date.toIso8601String().split("T").first} • ${m.km} km',
          ),
          trailing: Text('R\$ ${m.cost.toStringAsFixed(2)}'),
        );
      },
    );
  }
}

class _AbastecimentosTabReal extends StatelessWidget {
  const _AbastecimentosTabReal();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<RefuelListVM>();
    if (vm.loading) return const Center(child: CircularProgressIndicator());
    if (vm.error != null) return Center(child: Text(vm.error!));
    if (vm.items.isEmpty) {
      return const _EmptyStateList(
        icon: Icons.local_gas_station,
        title: 'Sem abastecimentos',
        cta: 'Registrar abastecimento',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(8),
      itemCount: vm.items.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (_, i) {
        final r = vm.items[i];
        return ListTile(
          leading: const Icon(Icons.local_gas_station),
          title: Text(
            '${r.liters.toStringAsFixed(2)} L • R\$ ${r.total.toStringAsFixed(2)}',
          ),
          subtitle: Text(
            '${r.date.toIso8601String().split("T").first} • ${r.km} km',
          ),
          trailing: Text('R\$ ${r.pricePerLiter.toStringAsFixed(2)}/L'),
        );
      },
    );
  }
}

class _DespesasTabReal extends StatelessWidget {
  const _DespesasTabReal();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ExpenseListVM>();
    if (vm.loading) return const Center(child: CircularProgressIndicator());
    if (vm.error != null) return Center(child: Text(vm.error!));
    if (vm.items.isEmpty) {
      return const _EmptyStateList(
        icon: Icons.receipt_long,
        title: 'Sem despesas',
        cta: 'Adicionar despesa',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(8),
      itemCount: vm.items.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (_, i) {
        final e = vm.items[i];
        return ListTile(
          leading: const Icon(Icons.receipt_long),
          title: Text('${e.category} • R\$ ${e.value.toStringAsFixed(2)}'),
          subtitle: Text(
            '${e.date.toIso8601String().split("T").first} • ${e.status}',
          ),
        );
      },
    );
  }
}

class _DocumentosTabReal extends StatelessWidget {
  const _DocumentosTabReal();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<DocumentListVM>();
    if (vm.loading) return const Center(child: CircularProgressIndicator());
    if (vm.error != null) return Center(child: Text(vm.error!));
    if (vm.items.isEmpty) {
      return const _EmptyStateList(
        icon: Icons.description,
        title: 'Sem documentos',
        cta: 'Anexar documento',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(8),
      itemCount: vm.items.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (_, i) {
        final d = vm.items[i];
        final valid = d.validity.toIso8601String().split("T").first;
        return ListTile(
          leading: Icon(d.isExpired ? Icons.warning_amber : Icons.description),
          title: Text('${d.type} • ${d.number}'),
          subtitle: Text('Validade: $valid'),
          trailing: Text(d.isExpired ? 'Vencido' : 'OK'),
        );
      },
    );
  }
}

/// ====== Widgets de apoio ======

class _KpiCard extends StatelessWidget {
  final String title;
  final String value;
  const _KpiCard({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0.5,
      child: Container(
        width: 160,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.labelMedium),
            const SizedBox(height: 8),
            Text(value, style: Theme.of(context).textTheme.titleLarge),
          ],
        ),
      ),
    );
  }
}

class _EmptyStateList extends StatelessWidget {
  final IconData icon;
  final String title;
  final String cta;
  const _EmptyStateList({
    required this.icon,
    required this.title,
    required this.cta,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56),
            const SizedBox(height: 12),
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed:
                  () => ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text('$cta (em breve)'))),
              icon: const Icon(Icons.add),
              label: Text(cta),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyTile extends StatelessWidget {
  final String hint;
  const _EmptyTile({required this.hint});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.info_outline),
      title: Text(hint),
      shape: RoundedRectangleBorder(
        side: BorderSide(color: Theme.of(context).dividerColor),
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }
}
