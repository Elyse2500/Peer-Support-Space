import 'package:flutter_test/flutter_test.dart';
import 'package:peer_support_space/main.dart';
import 'package:peer_support_space/repositories/firebase_repository.dart';

void main() {
  testWidgets('Peer Support App smoke test', (WidgetTester tester) async {
    final repository = FirebaseRepository();
    repository.initStreams();

    // Build our app and trigger a frame.
    await tester.pumpWidget(PeerSupportApp(repository: repository));

    // Verify that onboarding disclaimer screen is loaded.
    expect(find.text('Peer Support Space'), findsOneWidget);
    expect(find.text('100% Anonymous Identity'), findsOneWidget);
  });
}
