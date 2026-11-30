import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:staybuddy/admin/screens/forgot_password.dart';
import 'package:staybuddy/admin/screens/login.dart';
import 'package:staybuddy/resources/validators.dart';
import 'package:staybuddy/user/screens/forgot_password.dart';
import 'package:staybuddy/user/screens/login.dart';
import 'package:staybuddy/user/screens/register.dart';

void main() {
  group('AuthValidators', () {
    test('validates full name', () {
      expect(AuthValidators.validateFullName(''), isNotNull);
      expect(AuthValidators.validateFullName('A'), isNotNull);
      expect(AuthValidators.validateFullName('Priya Patel'), isNull);
    });

    test('validates email', () {
      expect(AuthValidators.validateEmail(''), isNotNull);
      expect(AuthValidators.validateEmail('invalid-email'), isNotNull);
      expect(AuthValidators.validateEmail('user@example.com'), isNull);
    });

    test('validates 10-digit mobile number', () {
      expect(AuthValidators.validateMobile(''), isNotNull);
      expect(AuthValidators.validateMobile('12345'), isNotNull);
      expect(AuthValidators.validateMobile('12345abcde'), isNotNull);
      expect(AuthValidators.validateMobile('9876543210'), isNull);
    });

    test('validates password and confirm password', () {
      expect(AuthValidators.validatePassword(''), isNotNull);
      expect(AuthValidators.validatePassword('12345'), isNotNull);
      expect(AuthValidators.validatePassword('123456'), isNull);

      expect(AuthValidators.validateConfirmPassword('', '123456'), isNotNull);
      expect(
        AuthValidators.validateConfirmPassword('654321', '123456'),
        isNotNull,
      );
      expect(AuthValidators.validateConfirmPassword('123456', '123456'), isNull);
    });

    test('validates new password differs from current password', () {
      expect(AuthValidators.validateNewPassword('', '123456'), isNotNull);
      expect(AuthValidators.validateNewPassword('12345', '123456'), isNotNull);
      expect(
        AuthValidators.validateNewPassword('123456', '123456'),
        isNotNull,
      );
      expect(AuthValidators.validateNewPassword('654321', '123456'), isNull);
    });
  });

  group('Auth screens validation and overflow', () {
    testWidgets('UserRegisterScreen does not overflow on small screen and validates',
        (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const MaterialApp(home: UserRegisterScreen()));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);

      await tester.ensureVisible(find.text('Register'));
      await tester.tap(find.text('Register'));
      await tester.pump();

      expect(find.text('Please enter your full name'), findsOneWidget);
      expect(find.text('Please enter your email'), findsOneWidget);
      expect(find.text('Please enter your mobile number'), findsOneWidget);
      expect(find.text('Please enter your password'), findsOneWidget);
      expect(find.text('Please confirm your password'), findsOneWidget);
    });

    testWidgets('UserLoginScreen validates empty fields', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: UserLoginScreen()));
      await tester.tap(find.text('Login'));
      await tester.pump();

      expect(find.text('Please enter your email'), findsOneWidget);
      expect(find.text('Please enter your password'), findsOneWidget);
    });

    testWidgets('UserForgotPasswordScreen validates empty fields',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: UserForgotPasswordScreen()),
      );
      await tester.tap(find.text('Reset Password'));
      await tester.pump();

      expect(find.text('Please enter your email'), findsOneWidget);
      expect(find.text('Please enter your new password'), findsOneWidget);
    });

    testWidgets('AdminLoginScreen validates empty fields', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: AdminLoginScreen()));
      await tester.tap(find.text('Login'));
      await tester.pump();

      expect(find.text('Please enter your email'), findsOneWidget);
      expect(find.text('Please enter your password'), findsOneWidget);
    });

    testWidgets('AdminForgotPasswordScreen validates empty fields',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: AdminForgotPasswordScreen()),
      );
      await tester.tap(find.text('Reset Password'));
      await tester.pump();

      expect(find.text('Please enter your email'), findsOneWidget);
      expect(find.text('Please enter your new password'), findsOneWidget);
    });
  });
}
