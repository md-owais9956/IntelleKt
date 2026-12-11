import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intellekt/core/errors/app_exception.dart';
import 'package:intellekt/data/models/assistant_models.dart';
import 'package:intellekt/features/ai_assistant/widgets/structured_solution_view.dart';
import 'package:intellekt/shared/widgets/math_text.dart';
import 'package:intellekt/shared/widgets/pills.dart';
import 'package:intellekt/shared/widgets/state_views.dart';

/// Widget tests use the default Material theme (not AppTheme) so they don't
/// depend on google_fonts downloading fonts during the test run.
Widget _wrap(Widget child) => MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: child,
        ),
      ),
    );

void main() {
  testWidgets('MathText renders plain text without maths widgets',
      (tester) async {
    await tester.pumpWidget(_wrap(const MathText('What does P(A|B) represent?')));
    expect(find.text('What does P(A|B) represent?'), findsOneWidget);
  });

  testWidgets('MathText renders mixed text and LaTeX without errors',
      (tester) async {
    await tester.pumpWidget(_wrap(const MathText(
        r'By the first shifting theorem, $\mathcal{L}\{t e^{2t}\} = \frac{1}{(s-2)^2}$.')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(MathView), findsOneWidget);
  });

  testWidgets('Invalid LaTeX falls back to the raw source', (tester) async {
    await tester.pumpWidget(_wrap(const MathBlock(r'\frac{1}{')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text(r'\frac{1}{'), findsOneWidget);
  });

  testWidgets('DifficultyPill is safe inside an unbounded Row', (tester) async {
    await tester.pumpWidget(_wrap(const Row(
      children: [
        Expanded(child: Text('Topic')),
        DifficultyPill('Intermediate'),
      ],
    )));
    expect(tester.takeException(), isNull);
    expect(find.text('Intermediate'), findsOneWidget);
  });

  testWidgets('ErrorStateView shows title, message and retry', (tester) async {
    var retried = false;
    await tester.pumpWidget(_wrap(ErrorStateView(
      error: const NetworkException(),
      onRetry: () => retried = true,
    )));
    expect(find.text('Connection problem'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    expect(retried, isTrue);
  });

  testWidgets('Hint mode reveals steps one at a time and locks the answer',
      (tester) async {
    // Test fixture for the renderer only; the app never shows sample answers.
    const solution = StructuredSolution(
      problemStatement: r'Find $\mathcal{L}\{t e^{2t}\}$',
      steps: [
        SolutionStep(
          title: 'Transform of t',
          rule: r'$\mathcal{L}\{t\} = \frac{1}{s^2}$',
          explanation: 'Start from the known transform.',
        ),
        SolutionStep(
          title: 'Apply the first shifting theorem',
          rule: r'$\mathcal{L}\{e^{at}f(t)\} = F(s-a)$',
          expression: r'\frac{1}{(s-2)^2}',
          explanation: r'Replace $s$ by $s-2$.',
        ),
      ],
      finalAnswer: r'\frac{1}{(s-2)^2}',
    );

    await tester.pumpWidget(_wrap(const StructuredSolutionView(
      solution: solution,
      mode: AssistantMode.hint,
    )));
    await tester.pumpAndSettle();

    expect(find.text('Transform of t'), findsOneWidget);
    expect(find.text('Apply the first shifting theorem'), findsNothing);
    expect(find.text('Final answer unlocks after all steps'), findsOneWidget);

    await tester.tap(find.text('Try it, then reveal step 2'));
    await tester.pumpAndSettle();
    expect(find.text('Apply the first shifting theorem'), findsOneWidget);
    expect(find.text('Check your answer'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
