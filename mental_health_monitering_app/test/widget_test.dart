import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Simple text widget renders', (WidgetTester tester) async {
    // Build a minimal widget tree that we can test without Firebase.
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: Text('Mental Health Monitoring'),
          ),
        ),
      ),
    );

    // Verify the text appears once.
    expect(find.text('Mental Health Monitoring'), findsOneWidget);
  });

  testWidgets('Button tap updates counter-like behavior (local)', (WidgetTester tester) async {
    // Create a tiny Counter widget to test interaction locally (no Firebase).
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: _LocalCounterTestWidget(),
        ),
      ),
    );

    // Initial state: shows 0
    expect(find.text('0'), findsOneWidget);
    expect(find.text('1'), findsNothing);

    // Tap the + button
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump(); // rebuild frame

    // After one tap it should show 1
    expect(find.text('0'), findsNothing);
    expect(find.text('1'), findsOneWidget);
  });
}

/// Small local counter widget used only by tests (keeps tests independent from the app).
class _LocalCounterTestWidget extends StatefulWidget {
  @override
  State<_LocalCounterTestWidget> createState() => _LocalCounterTestWidgetState();
}

class _LocalCounterTestWidgetState extends State<_LocalCounterTestWidget> {
  int _count = 0;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text('$_count', style: const TextStyle(fontSize: 24)),
        IconButton(
          icon: const Icon(Icons.add),
          onPressed: () {
            setState(() => _count += 1);
          },
        ),
      ],
    );
  }
}
