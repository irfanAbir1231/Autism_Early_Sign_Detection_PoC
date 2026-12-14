import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sanket_mobile/core/app_preferences.dart';
import 'package:sanket_mobile/core/session_repository.dart';
import 'package:sanket_mobile/main.dart';
import 'package:sanket_mobile/runtime/session_controller.dart';

import 'support/fakes.dart';

void main() {
  testWidgets('sensors are released in the background and reopened on return',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final hub = FakeSensorHub();
    await tester.pumpWidget(SanketApp(
        session: SessionController(
            repository: SessionRepository(MemoryStore()),
            sensorFactory: () => hub,
            permissions: FakePermissions()),
        preferences: AppPreferences(MemoryStore())));
    await tester.pumpAndSettle();

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    expect(hub.suspends, 0, reason: 'a dialog over the app keeps the camera');
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    expect(hub.suspends, 1);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    expect(hub.resumes, 1);
    await tester.pumpAndSettle();
  });
}
