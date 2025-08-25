import 'package:flutter/foundation.dart';
import '../../domain/entities/maintenance.dart';
import '../../domain/repositories/maintenance_repository.dart';

class MaintenanceListVM extends ChangeNotifier {
  final MaintenanceRepository repo;
  final String vehicleId;
  MaintenanceListVM(this.repo, this.vehicleId);

  List<Maintenance> items = [];
  bool loading = false;
  String? error;

  Future<void> fetch() async {
    try {
      loading = true;
      error = null;
      notifyListeners();
      items = await repo.listByVehicle(vehicleId);
    } catch (_) {
      error = 'Falha ao carregar manutenções';
    } finally {
      loading = false;
      notifyListeners();
    }
  }
}
