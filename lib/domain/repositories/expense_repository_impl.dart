import 'dart:async';
import '../../domain/entities/expense.dart';
import '../../domain/repositories/expense_repository.dart';

class ExpenseRepositoryImpl implements ExpenseRepository {
  final List<Expense> _db = [];

  @override
  Future<void> add(Expense e) async {
    await Future.delayed(const Duration(milliseconds: 120));
    _db.add(e);
  }

  @override
  Future<List<Expense>> listByVehicle(String vehicleId) async {
    await Future.delayed(const Duration(milliseconds: 120));
    return _db.where((e) => e.vehicleId == vehicleId).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }
}
