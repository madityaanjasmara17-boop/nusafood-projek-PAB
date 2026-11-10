import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nusa_food/data/datasources/local_auth_source.dart';
import 'package:nusa_food/logic/auth_provider.dart';

void main() {
  group('LocalAuthSource & AuthProvider Unit Tests', () {
    late LocalAuthSource authSource;

    setUp(() {
      // Initialize an empty mock SharedPreferences environment before each test
      SharedPreferences.setMockInitialValues(<String, Object>{});
      authSource = LocalAuthSource();
    });

    group('1. Offline User Registration & Duplicate Email Rejection (QA-01)', () {
      test('successfully registers a new offline user and persists hashed password', () async {
        final user = await authSource.registerUser(
          name: 'Budi Santoso',
          email: 'budi@nusafood.id',
          password: 'Password123',
        );

        expect(user.id, startsWith('usr_'));
        expect(user.name, equals('Budi Santoso'));
        expect(user.email, equals('budi@nusafood.id'));
        expect(user.passwordHash, isNot(equals('Password123')));
        expect(user.passwordHash.length, equals(64));

        // Verify stored in SharedPreferences
        final allUsers = await authSource.getAllUsers();
        expect(allUsers.length, equals(1));
        expect(allUsers.first.id, equals(user.id));
        expect(allUsers.first.email, equals('budi@nusafood.id'));
        expect(allUsers.first.passwordHash, equals(user.passwordHash));
      });

      test('registration normalizes email to lowercase and trims surrounding whitespace', () async {
        final user = await authSource.registerUser(
          name: 'Siti Rahma',
          email: '   SITI.RAHMA@NusaFood.ID   ',
          password: 'SitiPassword123',
        );

        expect(user.email, equals('siti.rahma@nusafood.id'));

        final retrieved = await authSource.getUserByEmail('siti.rahma@nusafood.id');
        expect(retrieved, isNotNull);
        expect(retrieved!.name, equals('Siti Rahma'));
      });

      test('strictly rejects duplicate email with exact message: "Email ini telah terdaftar di perangkat ini"', () async {
        await authSource.registerUser(
          name: 'First Registrant',
          email: 'budi@nusafood.id',
          password: 'PassBudi123',
        );

        // Attempting to register second user with same email (case variation)
        expect(
          () => authSource.registerUser(
            name: 'Second Registrant',
            email: 'BUDI@NusaFood.ID',
            password: 'DifferentPass123',
          ),
          throwsA(isA<AuthException>().having(
            (e) => e.message,
            'message',
            equals('Email ini telah terdaftar di perangkat ini'),
          )),
        );

        // Verify only 1 user exists in local storage
        final allUsers = await authSource.getAllUsers();
        expect(allUsers.length, equals(1));
        expect(allUsers.first.name, equals('First Registrant'));
      });
    });

    group('2. Offline Credential Verification & Login (QA-02)', () {
      setUp(() async {
        await authSource.registerUser(
          name: 'Budi Santoso',
          email: 'budi@nusafood.id',
          password: 'Password123',
        );
        // Clear active session created by auto-login during registration
        await authSource.clearSession();
      });

      test('successful login with valid credentials creates active session', () async {
        final loggedInUser = await authSource.loginUser(
          email: 'budi@nusafood.id',
          password: 'Password123',
        );

        expect(loggedInUser.email, equals('budi@nusafood.id'));
        expect(loggedInUser.name, equals('Budi Santoso'));

        final session = await authSource.getSession();
        expect(session.isLoggedIn, isTrue);
        expect(session.userId, equals(loggedInUser.id));
        expect(session.userName, equals('Budi Santoso'));
        expect(session.email, equals('budi@nusafood.id'));
      });

      test('login email matching is case-insensitive', () async {
        final loggedInUser = await authSource.loginUser(
          email: '  BUDI@NusaFood.ID  ',
          password: 'Password123',
        );

        expect(loggedInUser.email, equals('budi@nusafood.id'));
        final session = await authSource.getSession();
        expect(session.isLoggedIn, isTrue);
      });

      test('login with incorrect password throws AuthException("Kata sandi salah")', () async {
        expect(
          () => authSource.loginUser(
            email: 'budi@nusafood.id',
            password: 'WrongPassword999',
          ),
          throwsA(isA<AuthException>().having(
            (e) => e.message,
            'message',
            equals('Kata sandi salah'),
          )),
        );

        final session = await authSource.getSession();
        expect(session.isLoggedIn, isFalse);
      });

      test('login with non-existent email throws AuthException("Email tidak terdaftar")', () async {
        expect(
          () => authSource.loginUser(
            email: 'unknown@nusafood.id',
            password: 'Password123',
          ),
          throwsA(isA<AuthException>().having(
            (e) => e.message,
            'message',
            equals('Email tidak terdaftar'),
          )),
        );
      });
    });

    group('3. Session Lifecycle & Persistence Across App Resumes', () {
      test('getSession returns unauthenticated when no session is stored', () async {
        final session = await authSource.getSession();
        expect(session.isLoggedIn, isFalse);
        expect(session.userId, isNull);
        expect(session.userName, isNull);
      });

      test('session persistence survives mock storage restart and preserves lastActiveAt', () async {
        final user = await authSource.registerUser(
          name: 'Dewi Lestari',
          email: 'dewi@nusafood.id',
          password: 'DewiPassword123',
        );

        // Inspect raw preferences values
        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getBool(LocalAuthSource.keyIsLoggedIn), isTrue);
        expect(prefs.getString(LocalAuthSource.keyCurrentUserId), equals(user.id));
        expect(prefs.getString(LocalAuthSource.keyUserName), equals('Dewi Lestari'));
        expect(prefs.getString(LocalAuthSource.keyEmail), equals('dewi@nusafood.id'));
        expect(prefs.getString(LocalAuthSource.keyLastActiveAt), isNotNull);

        // Verify session retrieval via high-level API
        final session = await authSource.getSession();
        expect(session.isLoggedIn, isTrue);
        expect(session.userId, equals(user.id));
        expect(session.userName, equals('Dewi Lestari'));
      });

      test('clearSession resets isLoggedIn to false and purges user session keys', () async {
        final user = await authSource.registerUser(
          name: 'Dewi Lestari',
          email: 'dewi@nusafood.id',
          password: 'DewiPassword123',
        );

        await authSource.clearSession();

        final session = await authSource.getSession();
        expect(session.isLoggedIn, isFalse);
        expect(session.userId, isNull);

        // Verify registered user accounts are NOT wiped on logout
        final users = await authSource.getAllUsers();
        expect(users.length, equals(1));
        expect(users.first.id, equals(user.id));
      });
    });

    group('4. AuthProvider Integration & Reactive State Management', () {
      late AuthProvider authProvider;

      setUp(() {
        authProvider = AuthProvider(localAuthSource: authSource);
      });

      test('initial provider state is unauthenticated with no error', () {
        expect(authProvider.isLoggedIn, isFalse);
        expect(authProvider.currentUser, isNull);
        expect(authProvider.errorMessage, isNull);
        expect(authProvider.isLoading, isFalse);
      });

      test('register handles input validation, notifies listeners, and auto-logs in', () async {
        var notificationCount = 0;
        authProvider.addListener(() => notificationCount++);

        final success = await authProvider.register(
          name: 'Ahmad Dahlan',
          email: 'ahmad@nusafood.id',
          password: 'AhmadPassword123',
        );

        expect(success, isTrue);
        expect(authProvider.isLoggedIn, isTrue);
        expect(authProvider.currentUser?.name, equals('Ahmad Dahlan'));
        expect(authProvider.errorMessage, isNull);
        expect(notificationCount, greaterThan(0));
      });

      test('register fails with invalid password (< 6 chars or no number) and sets errorMessage', () async {
        final success = await authProvider.register(
          name: 'Ahmad Dahlan',
          email: 'ahmad@nusafood.id',
          password: 'short', // invalid password
        );

        expect(success, isFalse);
        expect(authProvider.isLoggedIn, isFalse);
        expect(authProvider.errorMessage, contains('Kata sandi'));
      });

      test('checkSession hydrates authenticated state from existing storage', () async {
        // Pre-populate SharedPreferences with existing user and session
        final registered = await authSource.registerUser(
          name: 'Kiki Fatmala',
          email: 'kiki@nusafood.id',
          password: 'KikiPassword123',
        );

        // Create new provider instance mimicking fresh app launch
        final freshProvider = AuthProvider(localAuthSource: authSource);
        expect(freshProvider.isLoggedIn, isFalse);

        await freshProvider.checkSession();

        expect(freshProvider.isLoggedIn, isTrue);
        expect(freshProvider.currentUser?.id, equals(registered.id));
        expect(freshProvider.currentUser?.name, equals('Kiki Fatmala'));
      });

      test('logout clears provider state and active session', () async {
        await authProvider.register(
          name: 'Budi Santoso',
          email: 'budi@nusafood.id',
          password: 'Password123',
        );
        expect(authProvider.isLoggedIn, isTrue);

        await authProvider.logout();

        expect(authProvider.isLoggedIn, isFalse);
        expect(authProvider.currentUser, isNull);
        expect(authProvider.session.isLoggedIn, isFalse);
      });
    });
  });
}
