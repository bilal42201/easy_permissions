import 'dart:async';

import 'package:easy_permissions_manager/easy_permissions_manager.dart';
import 'package:example/main.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show SizedBox;
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('dashboard shows enabled permissions and their status', (
    tester,
  ) async {
    EasyPermissions.init({
      'camera': {'required': true},
      'location': {'required': false},
      'microphone': {'required': true},
    });
    addTearDown(() => EasyPermissions.init({}));

    const channel = MethodChannel('flutter.baseflow.com/permissions/methods');
    final messenger = tester.binding.defaultBinaryMessenger;
    final calls = <MethodCall>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return call.arguments == Permission.camera.value
          ? PermissionStatus.granted.index
          : PermissionStatus.denied.index;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle(
      const Duration(milliseconds: 100),
      EnginePhase.sendSemanticsUpdate,
      const Duration(seconds: 5),
    );

    expect(calls.map((call) => call.method), [
      'checkPermissionStatus',
      'checkPermissionStatus',
    ]);
    expect(
      calls.map((call) => call.arguments),
      unorderedEquals([Permission.camera.value, Permission.microphone.value]),
    );
    expect(find.text('Camera'), findsOneWidget);
    expect(find.text('Microphone'), findsOneWidget);
    expect(find.text('Location'), findsNothing);
    expect(find.text('Granted'), findsOneWidget);
    expect(find.text('Not Granted'), findsOneWidget);
    expect(find.text('Ask'), findsOneWidget);
    expect(find.text('Request All'), findsOneWidget);
  });

  testWidgets('leaving the dashboard during a status check is safe', (
    tester,
  ) async {
    EasyPermissions.init({
      'camera': {'required': true},
    });
    addTearDown(() => EasyPermissions.init({}));
    const channel = MethodChannel('flutter.baseflow.com/permissions/methods');
    final messenger = tester.binding.defaultBinaryMessenger;
    final result = Completer<int>();
    final methods = <String>[];
    messenger.setMockMethodCallHandler(channel, (call) {
      methods.add(call.method);
      return result.future;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

    await tester.pumpWidget(const MyApp());
    expect(methods, ['checkPermissionStatus']);
    await tester.pumpWidget(const SizedBox.shrink());
    result.complete(PermissionStatus.denied.index);
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
