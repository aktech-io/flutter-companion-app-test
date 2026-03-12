import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:alpa_tennis_admin/app.dart';

void main() {
  testWidgets('App renders without error', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: AlpaTennisApp()),
    );
    // App should render (will show login or loading)
    expect(find.byType(AlpaTennisApp), findsOneWidget);
  });
}
