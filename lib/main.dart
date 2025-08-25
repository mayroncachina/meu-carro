import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app/app_router.dart';

import 'domain/repositories/vehicle_repository_impl.dart';
import 'domain/repositories/vehicle_repository.dart';

import 'domain/repositories/maintenance_repository_impl.dart';
import 'domain/repositories/refuel_repository_impl.dart';
import 'domain/repositories/expense_repository_impl.dart';
import 'domain/repositories/document_repository_impl.dart';

import 'domain/repositories/maintenance_repository.dart';
import 'domain/repositories/refuel_repository.dart';
import 'domain/repositories/expense_repository.dart';
import 'domain/repositories/document_repository.dart';

import 'presentation/viewmodels/vehicle_list_vm.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const App());
}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Repositórios
        Provider<VehicleRepository>(create: (_) => VehicleRepositoryImpl()),
        Provider<MaintenanceRepository>(
          create: (_) => MaintenanceRepositoryImpl(),
        ),
        Provider<RefuelRepository>(create: (_) => RefuelRepositoryImpl()),
        Provider<ExpenseRepository>(create: (_) => ExpenseRepositoryImpl()),
        Provider<DocumentRepository>(create: (_) => DocumentRepositoryImpl()),

        // VMs raiz
        ChangeNotifierProvider(
          create:
              (ctx) => VehicleListVM(ctx.read<VehicleRepository>())..fetch(),
        ),
      ],
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        title: 'Meus Carros',
        theme: ThemeData(
          useMaterial3: true,
          colorSchemeSeed: Colors.teal,
          brightness: Brightness.light,
        ),
        routerConfig: appRouter,
      ),
    );
  }
}
