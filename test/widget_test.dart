
import 'package:flutter_test/flutter_test.dart';
import 'package:fittrack_cw2/main.dart';

void main() {
  testWidgets('FitTrack app loads successfully', (WidgetTester tester) async {
    await tester.pumpWidget(const FitTrackApp());

    expect(find.text('FitTrack'), findsOneWidget);
  });
}
