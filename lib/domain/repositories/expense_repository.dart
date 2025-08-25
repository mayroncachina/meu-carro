import '../entities/expense.dart';

abstract class ExpenseRepository {
  Future<List<Expense>> listByVehicle(String vehicleId);
  Future<void> add(Expense e);
}
