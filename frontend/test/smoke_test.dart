import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:frontend/main.dart';
import 'package:frontend/providers/pipeline_provider.dart';

void main() {
  testWidgets('Smoke test - App builds and displays splash screen', (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => PipelineProvider()),
        ],
        child: const OpsMindApp(),
      ),
    );

    // Initial frame
    await tester.pump();

    // Splash screen should be visible
    expect(find.text('OPSMIND AI'), findsOneWidget);
    expect(find.text('ENTER MISSION CONTROL'), findsOneWidget);

    // Transition to landing screen
    await tester.tap(find.text('ENTER MISSION CONTROL'));
    await tester.pumpAndSettle();

    expect(find.text('START ANALYSIS'), findsOneWidget);
  });
}
