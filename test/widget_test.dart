import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_home_app/ui/routes/app_routes.dart';

import 'helpers/test_app.dart';

// Розміри екранів: iPhone SE, iPhone 8, iPad (портрет і альбом).
const List<Size> _screenSizes = [
  Size(320, 568),
  Size(375, 667),
  Size(768, 1024),
  Size(1366, 1024),
];

void main() {
  group('Login', () {
    testWidgets('invalid email is blocked by validation', (tester) async {
      await pumpApp(tester);
      await tester.enterText(find.byKey(const Key('loginEmail')), 'demo');
      await tapText(tester, 'Увійти');
      expect(find.text('Email має містити @ та домен'), findsOneWidget);
      expect(find.text('Пристрої'), findsNothing);
    });

    testWidgets('wrong password shows error, correct one opens main', (
      tester,
    ) async {
      await pumpApp(tester);
      await tester.enterText(
        find.byKey(const Key('loginEmail')),
        'demo@home.ua',
      );
      await tester.enterText(find.byKey(const Key('loginPassword')), 'nope');
      await tapText(tester, 'Увійти');
      expect(find.text('Невірний email або пароль'), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('loginPassword')),
        'password1',
      );
      await tapText(tester, 'Увійти');
      expect(find.text('Привіт, Demo!'), findsOneWidget);
    });
  });

  testWidgets('registration validates fields and signs up', (tester) async {
    final app = await pumpApp(tester, route: AppRoutes.registration);
    await tester.enterText(find.byKey(const Key('regName')), 'Bob1');
    await tester.enterText(find.byKey(const Key('regEmail')), 'bob@mail.com');
    await tester.enterText(find.byKey(const Key('regPassword')), 'short');
    await tapText(tester, 'Зареєструватися');
    expect(find.text('Імʼя не може містити цифри'), findsOneWidget);
    expect(find.text('Пароль — мінімум 8 символів'), findsOneWidget);
    expect(app.auth.current, isNull);

    await tester.enterText(find.byKey(const Key('regName')), 'Bob Smith');
    await tester.enterText(find.byKey(const Key('regPassword')), 'secret123');
    await tester.enterText(find.byKey(const Key('regConfirm')), 'secret123');
    await tapText(tester, 'Зареєструватися');
    expect(app.auth.current?.email, 'bob@mail.com');
    expect(find.text('Привіт, Bob!'), findsOneWidget);
  });

  testWidgets('devices CRUD on main screen', (tester) async {
    // Планшетний розмір, щоб усі картки вміщались без прокрутки.
    final app = await pumpApp(
      tester,
      route: AppRoutes.main,
      user: demoUser,
      size: const Size(1024, 1366),
    );
    expect(find.text('Нічник'), findsOneWidget);

    // Create
    await tapText(tester, 'Додати');
    await tester.enterText(find.byKey(const Key('deviceNameField')), 'Лампа');
    await tapText(tester, 'Зберегти');
    expect(find.text('Лампа'), findsOneWidget);
    expect(app.devices.devices.any((d) => d.name == 'Лампа'), isTrue);

    // Update
    await tapText(tester, 'Лампа');
    await tester.enterText(find.byKey(const Key('deviceNameField')), 'Торшер');
    await tapText(tester, 'Зберегти');
    expect(find.text('Торшер'), findsOneWidget);
    expect(find.text('Лампа'), findsNothing);

    // Toggle
    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();
    expect(app.devices.devices.first.isOn, isTrue);

    // Delete
    await tapText(tester, 'Торшер');
    await tapText(tester, 'Видалити пристрій');
    await tapText(tester, 'Видалити');
    expect(find.text('Торшер'), findsNothing);
    expect(app.devices.devices.any((d) => d.name == 'Торшер'), isFalse);
  });

  testWidgets('profile shows user, edits profile and logs out', (tester) async {
    final app = await pumpApp(tester, route: AppRoutes.main, user: demoUser);
    await tester.tap(find.byTooltip('Профіль'));
    await tester.pumpAndSettle();
    expect(find.text('demo@home.ua'), findsWidgets);

    expect(find.text('Не вказано'), findsNWidgets(2));

    await tapText(tester, 'Редагувати профіль');
    await tester.enterText(find.byKey(const Key('profilePhone')), '067123');
    await tapText(tester, 'Зберегти');
    expect(find.text('Телефон у форматі +380XXXXXXXXX'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('profileName')), 'New Name');
    await tester.enterText(
      find.byKey(const Key('profilePhone')),
      '+380 67 123 45 67',
    );
    await tester.enterText(
      find.byKey(const Key('profileAddress')),
      'Львів, вул. Наукова, 7',
    );
    await tapText(tester, 'Зберегти');
    expect(find.text('New Name'), findsWidgets);
    expect(find.text('Львів, вул. Наукова, 7'), findsOneWidget);
    expect(app.auth.current?.phone, '+380 67 123 45 67');

    // Чекаємо, поки SnackBar «Профіль оновлено» зникне з-над кнопки.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await tapText(tester, 'Вийти');
    // Підтвердження в діалозі.
    await tapText(tester, 'Вийти');
    expect(app.auth.current, isNull);
    expect(find.text('Увійдіть, щоб керувати своїм домом'), findsOneWidget);
  });

  for (final size in _screenSizes) {
    for (final route in AppRoutes.all) {
      testWidgets('$route renders without overflow at $size', (tester) async {
        await pumpApp(tester, route: route, user: demoUser, size: size);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
