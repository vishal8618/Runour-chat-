import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rumour_app/src/app.dart';
import 'package:rumour_app/src/data/local_chat_repository.dart';
import 'package:rumour_app/src/theme/theme_controller.dart';

void main() {
  testWidgets('shows room entry flow', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final repository = await LocalChatRepository.create();

    await tester.pumpWidget(
      RumourApp(
        repository: repository,
        firebaseReady: false,
        themeController: await ThemeController.create(),
        fcmToken: null,
      ),
    );

    expect(find.text('Join A Room'), findsOneWidget);
    expect(
      find.text('Enter the code to join the anon chat\nroom'),
      findsOneWidget,
    );
  });
}
