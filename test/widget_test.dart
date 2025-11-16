// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:apartment_mgmt/main.dart';
import 'package:apartment_mgmt/my_apartments_screen.dart';

void main() {
  testWidgets('Dashboard loads key sections', (WidgetTester tester) async {
    const repository = _FakeApartmentsRepository();

    await tester.pumpWidget(
      const ApartmentMgmtApp(apartmentsRepository: repository),
    );

    await tester.pumpAndSettle();

    expect(find.text('ZAM - Apps'), findsOneWidget);
    expect(find.text('My Apartments'), findsOneWidget);
    expect(find.text('My Guests'), findsOneWidget);
  });
}

class _FakeApartmentsRepository extends ApartmentsRepository {
  const _FakeApartmentsRepository() : super();

  @override
  Future<void> createApartment(Apartment apartment) async {}

  @override
  Future<void> deleteApartment(String id) async {}

  @override
  Future<List<Apartment>> fetchApartments() async {
    return const [
      Apartment(
        id: 'apt-test-001',
        name: 'Test Apartment',
        address: 'Test Address',
        bedrooms: 1,
        monthlyRent: 1000,
        status: ApartmentStatus.available,
      ),
    ];
  }

  @override
  Future<void> updateApartment(Apartment apartment) async {}
}
