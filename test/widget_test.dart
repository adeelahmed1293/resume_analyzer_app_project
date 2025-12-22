import 'package:flutter_test/flutter_test.dart';
import 'package:resume_analyzer/main.dart';
import 'package:resume_analyzer/screens/splash_screen.dart'; // 👈 ADD THIS

void main() {
  testWidgets('App loads SplashScreen', (WidgetTester tester) async {
    await tester.pumpWidget(const ResumeAnalyzerApp());

    expect(find.byType(SplashScreen), findsOneWidget);
  });
}
