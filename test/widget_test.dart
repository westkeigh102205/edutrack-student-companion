import 'package:flutter_test/flutter_test.dart';
import 'package:edutrack_student_companion/main.dart';

void main() {
  testWidgets('App loads smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const EduTrackApp());
  });
}