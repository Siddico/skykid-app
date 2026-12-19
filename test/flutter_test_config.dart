import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// `sensors_plus` has no implementation under `flutter test`, so the real
/// plugin channels would throw `MissingPluginException` as soon as the
/// simulator screen starts listening.
///
/// Every test gets silent channels instead: the sensor streams open, deliver
/// nothing, and never raise. A test that needs readings installs its own
/// handler on top of these, as `pointing_card_test.dart` does.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  final TestDefaultBinaryMessenger messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(
    const MethodChannel('dev.fluttercommunity.plus/sensors/method'),
    (MethodCall call) async => null,
  );
  // The event channels only need to answer "listen" successfully; they never
  // send an event, so the card stays on its waiting line unless a test drives
  // the sensors itself.
  const StandardMethodCodec codec = StandardMethodCodec();
  for (final String sensor in <String>[
    'accelerometer',
    'magnetometer',
    'gyroscope',
  ]) {
    messenger.setMockMessageHandler(
      'dev.fluttercommunity.plus/sensors/$sensor',
      (ByteData? message) async => codec.encodeSuccessEnvelope(null),
    );
  }
  await testMain();
}
