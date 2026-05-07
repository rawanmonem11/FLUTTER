// Basic smoke test for the camera app shell.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:my_camera_app/main.dart';

void main() {
  testWidgets('Camera app builds MaterialApp', (WidgetTester tester) async {
    await tester.pumpWidget(const CameraApp());
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
