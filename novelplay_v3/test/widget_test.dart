import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:novelplay_app/main.dart';

void main() {
  testWidgets('renders the captured error screen', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: NovelPlayDiagnosticScreen(report: 'Falha de teste'),
      ),
    );

    expect(find.byType(NovelPlayDiagnosticScreen), findsOneWidget);
    expect(find.text('Diagnóstico do NovelPlay'), findsOneWidget);
    expect(find.textContaining('Falha de teste'), findsOneWidget);
  });
}
