import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:immo_togo/main.dart';
import 'package:immo_togo/features/listings/data/listing_repository.dart';

void main() {
  testWidgets('affiche la page d’accueil', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [listingsProvider.overrideWith((ref) async => [])],
        child: const ImmoTogoApp(),
      ),
    );
    await tester.pump();
    expect(find.text('Immo Togo'), findsOneWidget);
    expect(find.text('Trouvez sans intermédiaire'), findsOneWidget);
  });
}
