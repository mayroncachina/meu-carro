import 'package:flutter/foundation.dart';
import '../../domain/repositories/maintenance_repository.dart';
import '../../domain/repositories/refuel_repository.dart';
import '../../domain/repositories/expense_repository.dart';
import '../../domain/repositories/document_repository.dart';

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
  double monthSpend =
      0; // gastos do mês (despesas + manutenções + abastecimentos)

  Future<void> fetch() async {
    try {
      loading = true;
      error = null;
      notifyListeners();
      final now = DateTime.now();
      final startMonth = DateTime(now.year, now.month, 1);

      final maint = await maintRepo.listByVehicle(vehicleId);
      final refuels = await refuelRepo.listByVehicle(vehicleId);
      final expenses = await expenseRepo.listByVehicle(vehicleId);
      final docs = await docRepo.listByVehicle(vehicleId);

      maintCount = maint.length;
      refuelCount = refuels.length;
      docToExpire =
          docs
              .where(
                (d) => d.validity.isBefore(now.add(const Duration(days: 30))),
              )
              .length;

      final maintMonth = maint
          .where((m) => !m.date.isBefore(startMonth))
          .fold<double>(0, (s, m) => s + m.cost);
      final refuelMonth = refuels
          .where((r) => !r.date.isBefore(startMonth))
          .fold<double>(0, (s, r) => s + r.total);
      final expMonth = expenses
          .where((e) => !e.date.isBefore(startMonth))
          .fold<double>(0, (s, e) => s + e.value);
      monthSpend = maintMonth + refuelMonth + expMonth;
    } catch (_) {
      error = 'Falha ao carregar resumo';
    } finally {
      loading = false;
      notifyListeners();
    }
  }
}
