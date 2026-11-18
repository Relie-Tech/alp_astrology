import 'package:alp_admin_app/app.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('admin app loads login screen', (tester) async {
    await tester.pumpWidget(const AlpAdminApp(isAuthenticated: false));
    expect(find.text('ALP ADMIN SUITE'), findsOneWidget);
    expect(find.text('SUPER ADMIN VAULT'), findsOneWidget);
  });
}
