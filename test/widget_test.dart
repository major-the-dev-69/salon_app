import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:go_service/core/localization/app_translations.dart';
import 'package:go_service/core/style/theme/app_theme.dart';

void main() {
  testWidgets('AppTheme and AppTranslations smoke test', (tester) async {
    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        translations: AppTranslations(),
        locale: const Locale('en', 'US'),
        home: Builder(
          builder: (_) => Scaffold(body: Text('book_now'.tr)),
        ),
      ),
    );

    expect(find.text('Book Now'), findsOneWidget);
  });
}
