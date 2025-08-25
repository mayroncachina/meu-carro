import 'package:flutter/foundation.dart';
import '../../domain/entities/expense.dart';
import '../../domain/repositories/expense_repository.dart';

class ExpenseListVM extends ChangeNotifier {
  final ExpenseRepository repo;
  final String vehicleId;
  ExpenseListVM(this.repo, this.vehicleId);

  List<Expense> items = [];
  bool loading = false;
  String? error;

  Future<void> fetch() async {
    try {
      loading = true;
      error = null;
      notifyListeners();
      items = await repo.listByVehicle(vehicleId);
    } catch (_) {
      error = 'Falha ao carregar despesas';
    } finally {
      loading = false;
      notifyListeners();
    }
  }
}
