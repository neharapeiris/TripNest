import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tripnest/app/app.dart';

void main() {
  testWidgets('TripNest dashboard renders successfully', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: TripNestApp()));

    expect(find.text('TripNest'), findsOneWidget);
    expect(find.text('YOUR NEXT ADVENTURE STARTS HERE'), findsOneWidget);
    expect(find.text('Ready for your next trip?'), findsOneWidget);
  });
}
