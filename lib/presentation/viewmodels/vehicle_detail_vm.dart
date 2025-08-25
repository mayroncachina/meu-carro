import 'package:flutter/foundation.dart';
import '../../domain/entities/vehicle.dart';
import '../../domain/repositories/vehicle_repository.dart';

class VehicleDetailVM extends ChangeNotifier {
  final VehicleRepository repo;
  VehicleDetailVM(this.repo);

  Vehicle? vehicle;
  bool loading = false;
  String? error;

  Future<void> load(String id) async {
    try {
      loading = true;
      error = null;
      notifyListeners();
      vehicle = await repo.getById(id);
      if (vehicle == null) error = 'Veículo não encontrado';
    } catch (e) {
      error = 'Erro ao carregar veículo';
    } finally {
      loading = false;
      notifyListeners();
    }
  }
}
