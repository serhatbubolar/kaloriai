import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:kaloriai/features/auth/presentation/auth_gate.dart';

final goRouterProvider = Provider<GoRouter>(
  (ref) => GoRouter(
    debugLogDiagnostics: false,
    routes: [GoRoute(path: '/', builder: (context, state) => const AuthGate())],
  ),
);
