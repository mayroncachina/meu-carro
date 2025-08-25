import 'dart:async';
import '../../domain/entities/document.dart';
import '../../domain/repositories/document_repository.dart';

class DocumentRepositoryImpl implements DocumentRepository {
  final List<Doc> _db = [];

  @override
  Future<void> add(Doc d) async {
    await Future.delayed(const Duration(milliseconds: 120));
    _db.add(d);
  }

  @override
  Future<List<Doc>> listByVehicle(String vehicleId) async {
    await Future.delayed(const Duration(milliseconds: 120));
    return _db.where((d) => d.vehicleId == vehicleId).toList()
      ..sort((a, b) => a.validity.compareTo(b.validity)); // próximos primeiro
  }
}
