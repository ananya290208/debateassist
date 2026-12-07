import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:msdl_debate_judge_assistant/data/sample_rounds.dart';
import 'package:msdl_debate_judge_assistant/main.dart';
import 'package:msdl_debate_judge_assistant/models/debate_models.dart';
import 'package:msdl_debate_judge_assistant/utils/scoring.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('renders MSDL Debate Judge Assistant and switches LD/PF formats',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const MsdlDebateJudgeApp());
    await tester.pumpAndSettle();

    // Header & Tabroom reminder
    expect(find.text('MSDL Debate Judge Assistant'), findsOneWidget);
    expect(find.textContaining('Tabroom.com'), findsWidgets);

    // Default LD clock (06:00 for 1. AC) and 04:00 prep
    expect(find.text('06:00'), findsWidgets);
    expect(find.text('04:00'), findsWidgets);

    // Switch to Public Forum (PF)
    await tester.tap(find.text('Public Forum (PF)'));
    await tester.pumpAndSettle();

    expect(find.text('1. Pro Constructive'), findsWidgets);
    expect(find.text('02:00'), findsWidgets);
    expect(find.text('0/11 Done'), findsOneWidget);
  });

  test('low-point win detection triggers when winner has fewer speaker points', () {
    final sample = buildSampleRound(DebateFormat.ld);
    // In LD sample: Maya Patel (side1) has 29.3, Ethan Brooks (side2) has 29.2.
    expect(isLowPointWin(sample), isFalse);
    final lowPointState = sample.copyWith(winner: SideKey.side2);
    expect(isLowPointWin(lowPointState), isTrue);
  });
}
