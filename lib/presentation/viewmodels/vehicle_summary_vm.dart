import 'package:flutter/foundation.dart';
import '../../domain/repositories/maintenance_repository.dart';
import '../../domain/repositories/refuel_repository.dart';
import '../../domain/repositories/expense_repository.dart';
import '../../domain/repositories/document_repository.dart';
import '../../domain/entities/refuel.dart';

class VehicleSummaryVM extends ChangeNotifier {
  final String vehicleId;
  final MaintenanceRepository maintRepo;
  final RefuelRepository refuelRepo;
  final ExpenseRepository expenseRepo;
  final DocumentRepository docRepo;

  VehicleSummaryVM({
    required this.vehicleId,
    required this.maintRepo,
    required this.refuelRepo,
    required this.expenseRepo,
    required this.docRepo,
  });

  bool loading = false;
  String? error;

  int maintCount = 0;
  int refuelCount = 0;
  int docToExpire = 0;
  double monthSpend = 0; // R$ no mês (manut + abastec + despesas)
  double avgKmPerL =
      0; // consumo médio (últimos ~5 abastecimentos, se possível)
  int avgSamples = 0; // pares usados no cálculo

  Future<void> fetch() async {
    try {
      loading = true;
      error = null;
      notifyListeners();

      final now = DateTime.now();
      final startMonth = DateTime(now.year, now.month, 1);

      final maint = await maintRepo.listByVehicle(vehicleId);
      final refuelsDesc = await refuelRepo.listByVehicle(vehicleId);
      final expenses = await expenseRepo.listByVehicle(vehicleId);
      final docs = await docRepo.listByVehicle(vehicleId);

      // Contagens e vencimentos
      maintCount = maint.length;
      refuelCount = refuelsDesc.length;
      docToExpire =
          docs
              .where(
                (d) => d.validity.isBefore(now.add(const Duration(days: 30))),
              )
              .length;

      // R$ do mês
      final maintMonth = maint
          .where((m) => !m.date.isBefore(startMonth))
          .fold<double>(0, (s, m) => s + m.cost);
      final refuelMonth = refuelsDesc
          .where((r) => !r.date.isBefore(startMonth))
          .fold<double>(0, (s, r) => s + r.total);
      final expMonth = expenses
          .where((e) => !e.date.isBefore(startMonth))
          .fold<double>(0, (s, e) => s + e.value);
      monthSpend = maintMonth + refuelMonth + expMonth;

      // Consumo médio (km/L): pares consecutivos de abastecimentos
      avgKmPerL = 0;
      avgSamples = 0;
      if (refuelsDesc.length >= 2) {
        // ordenar por KM crescente (ou data) para calcular deltas
        final refuels = List<Refuel>.from(refuelsDesc)
          ..sort((a, b) => a.km.compareTo(b.km));

        // usar até os últimos 6 abastecimentos (5 intervalos) para um rolling avg
        final startIndex = refuels.length > 6 ? refuels.length - 6 : 0;

        double sumRatios = 0;
        int pairs = 0;
        for (int i = startIndex + 1; i < refuels.length; i++) {
          final prev = refuels[i - 1];
          final curr = refuels[i];
          final deltaKm = curr.km - prev.km;
          if (deltaKm > 0 && curr.liters > 0) {
            sumRatios +=
                deltaKm /
                curr.liters; // km rodados desde o anterior / litros do atual
            pairs++;
          }
        }
        if (pairs > 0) {
          avgKmPerL = sumRatios / pairs;
          avgSamples = pairs;
        }
      }
    } catch (_) {
      error = 'Falha ao carregar resumo';
    } finally {
      loading = false;
      notifyListeners();
    }
  }
}
