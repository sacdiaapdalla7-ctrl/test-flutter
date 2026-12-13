import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glowbeauty/main.dart';
import 'package:glowbeauty/models.dart';
import 'package:glowbeauty/services/authentication_service.dart';

class FakeAuthenticationRepository implements AuthenticationRepository {
  final Map<String, BeautyUser> _accounts = {
    'amara@glowbeauty.com': const BeautyUser(
      uid: 'customer-1',
      name: 'Amara Johnson',
      email: 'amara@glowbeauty.com',
      role: DashboardRole.customer,
    ),
    'staff@glowbeauty.com': const BeautyUser(
      uid: 'staff-1',
      name: 'Maya Rivera',
      email: 'staff@glowbeauty.com',
      role: DashboardRole.staff,
    ),
    'admin@glowbeauty.com': const BeautyUser(
      uid: 'admin-1',
      name: 'GlowBeauty Admin',
      email: 'admin@glowbeauty.com',
      role: DashboardRole.admin,
    ),
  };

  final Map<String, String> _passwords = {
    'amara@glowbeauty.com': 'glow123',
    'staff@glowbeauty.com': 'staff123',
    'admin@glowbeauty.com': 'admin123',
  };

  @override
  Future<BeautyUser> register({
    required String name,
    required String email,
    required String password,
  }) async {
    if (_accounts.containsKey(email)) {
      throw FirebaseAuthException(code: 'email-already-in-use');
    }
    final user = BeautyUser(
      uid: 'customer-${_accounts.length + 1}',
      name: name,
      email: email,
      role: DashboardRole.customer,
    );
    _accounts[email] = user;
    _passwords[email] = password;
    return user;
  }

  @override
  Future<BeautyUser> signIn({
    required String email,
    required String password,
  }) async {
    final user = _accounts[email];
    if (user == null || _passwords[email] != password) {
      throw FirebaseAuthException(code: 'wrong-password');
    }
    return user;
  }

  @override
  Future<void> signOut() async {}

  @override
  Future<BeautyUser?> restoreSession() async => null;
}

Future<void> openDashboard(
  WidgetTester tester,
  FakeAuthenticationRepository repository,
) async {
  await tester.pumpWidget(GlowBeautyApp(authenticationRepository: repository));
  await tester.tap(find.text('Explore GlowBeauty'));
  await tester.pumpAndSettle();
}

Future<void> logIn(
  WidgetTester tester, {
  required String email,
  required String password,
}) async {
  await tester.tap(find.byTooltip('Account options'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Login'));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(const Key('auth-email')), email);
  await tester.enterText(find.byKey(const Key('auth-password')), password);
  await tester.tap(find.text('Login'));
  await tester.pumpAndSettle();
}

Future<void> signOut(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Account options'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Sign out'));
  await tester.pumpAndSettle();
}

Future<void> register(
  WidgetTester tester, {
  required String name,
  required String email,
  required String password,
}) async {
  await tester.tap(find.byTooltip('Account options'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Register'));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(const Key('auth-name')), name);
  await tester.enterText(find.byKey(const Key('auth-email')), email);
  await tester.enterText(find.byKey(const Key('auth-password')), password);
  await tester.tap(find.text('Register'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('customer books entered appointment and staff updates it', (
    tester,
  ) async {
    final repository = FakeAuthenticationRepository();
    await openDashboard(tester, repository);

    await tester.ensureVisible(find.text('Book').first);
    await tester.tap(find.text('Book').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm booking'));
    await tester.pumpAndSettle();
    expect(find.text('Enter an appointment date.'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('booking-date')),
      'Dec 18, 2026',
    );
    await tester.enterText(find.byKey(const Key('booking-time')), '3:30 PM');
    await tester.tap(find.text('Confirm booking'));
    await tester.pumpAndSettle();
    expect(
      find.text('Radiance facial booked for Dec 18, 2026 at 3:30 PM.'),
      findsOneWidget,
    );

    await tester.tap(find.text('My bookings').last);
    await tester.pumpAndSettle();
    expect(find.text('Dec 18, 2026  ·  3:30 PM'), findsOneWidget);

    await logIn(tester, email: 'staff@glowbeauty.com', password: 'staff123');
    await tester.tap(find.byTooltip('Update appointment status').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Completed'));
    await tester.pumpAndSettle();
    expect(
      find.text('Radiance facial status updated to Completed.'),
      findsOneWidget,
    );
  });

  testWidgets('customer can register and log in', (tester) async {
    final repository = FakeAuthenticationRepository();
    await openDashboard(tester, repository);

    await register(
      tester,
      name: 'Lina Test',
      email: 'lina@example.com',
      password: 'secret123',
    );
    expect(find.text('Account created. Welcome, Lina Test!'), findsOneWidget);
    expect(find.text('WELCOME BACK, LINA TEST'), findsOneWidget);

    await signOut(tester);
    await logIn(tester, email: 'lina@example.com', password: 'secret123');
    expect(find.text('Welcome back, Lina Test!'), findsOneWidget);
  });

  testWidgets('staff and admin accounts open their dashboards', (tester) async {
    final repository = FakeAuthenticationRepository();
    await openDashboard(tester, repository);

    await logIn(tester, email: 'staff@glowbeauty.com', password: 'wrongpass');
    expect(find.text('Email or password is incorrect.'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('auth-password')), 'staff123');
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();
    expect(find.text('Appointments'), findsNWidgets(2));

    await signOut(tester);
    await logIn(tester, email: 'admin@glowbeauty.com', password: 'admin123');
    expect(find.text('Total bookings'), findsOneWidget);
  });

  testWidgets('admin adds, edits, and deletes shared services', (tester) async {
    final repository = FakeAuthenticationRepository();
    await openDashboard(tester, repository);
    await logIn(tester, email: 'admin@glowbeauty.com', password: 'admin123');
    await tester.tap(find.text('Services').last);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Add service'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('service-name')),
      'Glow Ritual',
    );
    await tester.enterText(find.byKey(const Key('service-price')), '120');
    await tester.tap(find.text('Add service'));
    await tester.pumpAndSettle();
    expect(find.text('Glow Ritual'), findsOneWidget);
    expect(find.text('Glow Ritual added to services.'), findsOneWidget);

    await tester.ensureVisible(find.byTooltip('Manage Glow Ritual'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Manage Glow Ritual'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit service'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('service-name')),
      'Glow Ritual Deluxe',
    );
    await tester.enterText(find.byKey(const Key('service-price')), '150');
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();
    expect(find.text('Glow Ritual Deluxe'), findsOneWidget);
    expect(find.text('Glow Ritual Deluxe updated.'), findsOneWidget);

    await signOut(tester);
    await logIn(tester, email: 'amara@glowbeauty.com', password: 'glow123');
    expect(find.text('Glow Ritual Deluxe'), findsOneWidget);

    await signOut(tester);
    await logIn(tester, email: 'admin@glowbeauty.com', password: 'admin123');
    await tester.tap(find.text('Services').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byTooltip('Manage Glow Ritual Deluxe'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Manage Glow Ritual Deluxe'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete service'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Glow Ritual Deluxe'), findsNothing);
    expect(
      find.text('Glow Ritual Deluxe removed from services.'),
      findsOneWidget,
    );
  });
}
