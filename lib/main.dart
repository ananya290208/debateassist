import 'package:material_ui/material_ui.dart';
import 'screens/judge_assistant_screen.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MsdlDebateJudgeApp());
}

class MsdlDebateJudgeApp extends StatelessWidget {
  const MsdlDebateJudgeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MSDL Debate Judge Assistant',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: const JudgeAssistantScreen(),
    );
  }
}
