import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_campus/models/user_model.dart';
import 'package:smart_campus/providers/auth_provider.dart';
import 'package:smart_campus/providers/event_provider.dart';
import 'package:smart_campus/providers/exam_provider.dart';
import 'package:smart_campus/providers/schedule_provider.dart';
import 'package:smart_campus/providers/task_provider.dart';
import 'package:smart_campus/screens/main_shell.dart';
import 'package:smart_campus/services/auth_service.dart';
import 'package:smart_campus/services/external_actions.dart';
import 'package:smart_campus/services/storage_service.dart';
import 'package:smart_campus/theme/app_theme.dart';

import '../fakes/fake_external_actions.dart';
import '../fakes/in_memory_repository.dart';

/// Monte le shell (tableau de bord) avec un étudiant connecté et le
/// repository en mémoire.
Future<void> pumpShell(
  WidgetTester tester, {
  ExternalActions? actions,
}) async {
  // Taille d'un téléphone courant (411 × 914 points logiques).
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.625;
  addTearDown(tester.view.reset);

  SharedPreferences.setMockInitialValues({});
  final AuthService auth = AuthService(await StorageService.init());
  await auth.register(
    firstName: 'Malek',
    lastName: 'Chouat',
    email: 'malek@escs.tn',
    password: 'campus2026',
    program: 'Informatique de Gestion',
    level: StudyLevel.l3,
  );
  await auth.login(
    email: 'malek@escs.tn',
    password: 'campus2026',
    rememberMe: true,
  );
  final AuthProvider authProvider = AuthProvider(auth)..tryRestoreSession();
  final InMemoryCampusRepository repo = InMemoryCampusRepository();

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: authProvider),
        ChangeNotifierProvider(create: (_) => ScheduleProvider(repo)),
        ChangeNotifierProvider(create: (_) => TaskProvider(repo)),
        ChangeNotifierProvider(create: (_) => ExamProvider(repo)),
        ChangeNotifierProvider(create: (_) => EventProvider(repo)),
        Provider<ExternalActions>.value(value: actions ?? FakeExternalActions()),
      ],
      child: MaterialApp(theme: AppTheme.light, home: const MainShell()),
    ),
  );
  await tester.pumpAndSettle();
}
