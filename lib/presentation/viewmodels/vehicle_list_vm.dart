import 'package:flutter/foundation.dart';
import '../../domain/entities/vehicle.dart';
import '../../domain/repositories/vehicle_repository.dart';

class VehicleListVM extends ChangeNotifier {
  final VehicleRepository repo;
  VehicleListVM(this.repo);

  List<Vehicle> items = [];
  bool loading = false;
  String? error;

  Future<void> fetch() async {
    try {
      loading = true;
      error = null;
      notifyListeners();
      items = await repo.list();
    } catch (e) {
      error = 'Falha ao carregar veículos';
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> remove(String id) async {
    await repo.delete(id);
    await fetch();
  }
}
