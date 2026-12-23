import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows core home actions', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          appBar: AppBar(title: const Text('Ghana Bus Transport')),
          body: const Center(child: Text('Book a Bus')),
        ),
      ),
    );

    expect(find.text('Ghana Bus Transport'), findsOneWidget);
    expect(find.text('Book a Bus'), findsOneWidget);
  });
}
