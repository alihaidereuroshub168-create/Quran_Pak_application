import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:aqaid_e_ahle_sunnat/core/theme/app_theme.dart';
import 'package:aqaid_e_ahle_sunnat/features/ai/ai_chat_screen.dart';

Future<void> _pumpAiChat(WidgetTester tester) async {
  tester.view.physicalSize = const Size(800, 1400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.lightTheme,
      home: const AiChatScreen(),
    ),
  );
}

void main() {
  testWidgets('AI chat shows welcome, policy and suggestions', (tester) async {
    await _pumpAiChat(tester);

    expect(find.textContaining('Assalam-o-Alaikum'), findsOneWidget);
    expect(find.textContaining('Fatwa kabhi khud se nahi'), findsOneWidget);
    expect(find.text('DEMO MODE'), findsOneWidget);
    expect(find.text('Milad manana kya hai?'), findsOneWidget);
    expect(find.text('Tawassul kya hota hai?'), findsOneWidget);
    expect(find.text('Ilm-e-Ghaib kya hai?'), findsOneWidget);
  });

  testWidgets('Empty input does not send a message', (tester) async {
    await _pumpAiChat(tester);

    await tester.tap(find.byKey(const Key('ai_send')));
    await tester.pump(const Duration(milliseconds: 800));

    expect(find.byType(ListView), findsOneWidget);
    expect(find.textContaining('Jawab taiyar'), findsNothing);
    expect(find.byKey(const Key('ai_clear')), findsNothing);
  });

  testWidgets('Sending a question shows user bubble, typing and demo reply',
      (tester) async {
    await _pumpAiChat(tester);

    await tester.enterText(
      find.byKey(const Key('ai_input')),
      'Milad manana kya hai?',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('ai_send')));
    await tester.pump();

    expect(find.text('Milad manana kya hai?'), findsOneWidget);
    expect(find.textContaining('Jawab taiyar ho raha hai'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.textContaining('Milad-un-Nabi'), findsOneWidget);
    expect(find.textContaining('Demo jawab hai'), findsOneWidget);
    expect(find.textContaining('Jawab taiyar ho raha hai'), findsNothing);

    final field = tester.widget<TextField>(find.byKey(const Key('ai_input')));
    expect(field.controller?.text, isEmpty);
  });

  testWidgets('Suggestion chip sends a question and clear resets the chat',
      (tester) async {
    await _pumpAiChat(tester);

    await tester.tap(find.text('Tawassul kya hota hai?'));
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.textContaining('Tawassul ka matlab'), findsOneWidget);
    expect(find.byKey(const Key('ai_clear')), findsOneWidget);
    expect(find.text('Pooch kar dekhein'), findsNothing);

    await tester.tap(find.byKey(const Key('ai_clear')));
    await tester.pump();

    expect(find.text('Pooch kar dekhein'), findsOneWidget);
    expect(find.byKey(const Key('ai_clear')), findsNothing);
    expect(find.textContaining('Tawassul ka matlab'), findsNothing);
  });

  testWidgets('Unknown question gets a fallback demo reply', (tester) async {
    await _pumpAiChat(tester);

    await tester.enterText(find.byKey(const Key('ai_input')), 'Namaz ka waqt');
    await tester.pump();
    await tester.tap(find.byKey(const Key('ai_send')));
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.textContaining('mukammal jawab abhi mojood nahi'), findsOneWidget);
  });
}
