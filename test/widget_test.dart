import 'package:flutter_test/flutter_test.dart';
import 'package:yosser/app.dart';

void main() {
  testWidgets('shows login screen first', (tester) async {
    await tester.pumpWidget(const YosserApp());

    expect(find.text('WELCOME TO\nOUR APPLICATION'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
  });
}
