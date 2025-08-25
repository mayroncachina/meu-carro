import 'package:go_router/go_router.dart';
import '../presentation/pages/home/home_page.dart';
import '../presentation/pages/vehicle_list/vehicle_list_page.dart';
import '../presentation/pages/vehicle_detail/vehicle_detail_page.dart';
import '../presentation/pages/forms/vehicle_form_page.dart';
import '../presentation/pages/forms/maintenance_form_page.dart';
import '../presentation/pages/forms/refuel_form_page.dart';
import '../presentation/pages/forms/expense_form_page.dart';
import '../presentation/pages/forms/document_form_page.dart';

final appRouter = GoRouter(
  initialLocation: '/home',
  routes: [
    GoRoute(path: '/home', builder: (_, __) => const HomePage()),
    GoRoute(path: '/vehicles', builder: (_, __) => const VehicleListPage()),
    GoRoute(
      path: '/vehicle/:id',
      builder: (ctx, st) => VehicleDetailPage(id: st.pathParameters['id']!),
    ),
    GoRoute(path: '/vehicle/new', builder: (_, __) => const VehicleFormPage()),

    // ===== novas rotas de formulários =====
    GoRoute(
      path: '/vehicle/:id/maintenance/new',
      builder:
          (ctx, st) => MaintenanceFormPage(vehicleId: st.pathParameters['id']!),
    ),
    GoRoute(
      path: '/vehicle/:id/refuel/new',
      builder: (ctx, st) => RefuelFormPage(vehicleId: st.pathParameters['id']!),
    ),
    GoRoute(
      path: '/vehicle/:id/expense/new',
      builder:
          (ctx, st) => ExpenseFormPage(vehicleId: st.pathParameters['id']!),
    ),
    GoRoute(
      path: '/vehicle/:id/document/new',
      builder:
          (ctx, st) => DocumentFormPage(vehicleId: st.pathParameters['id']!),
    ),
  ],
);
