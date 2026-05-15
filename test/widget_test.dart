import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow_mobile/shared/widgets/loading_view.dart';

void main() {
  testWidgets('LoadingView renders message', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: LoadingView(message: 'Memuat sesi...')),
      ),
    );

    expect(find.text('Memuat sesi...'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
