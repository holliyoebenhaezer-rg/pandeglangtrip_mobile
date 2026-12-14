import 'package:flutter_test/flutter_test.dart';
import 'package:pandeglangtrip_mobile/main.dart';
import 'package:pandeglangtrip_mobile/services/api_service.dart';

void main() {
  testWidgets('PandeglangTripApp renders login screen when unauthenticated', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      PandeglangTripApp(apiService: ApiService(enableSecureStorage: false)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Petualangan menanti.'), findsOneWidget);
    expect(find.text('Daftar wisatawan'), findsOneWidget);
  });
}
