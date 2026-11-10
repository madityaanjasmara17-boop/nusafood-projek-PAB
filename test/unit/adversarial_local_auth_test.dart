import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nusa_food/core/utils/crypto_utils.dart';
import 'package:nusa_food/data/datasources/local_auth_source.dart';
import 'package:nusa_food/logic/auth_provider.dart';

void main() {
  group('Milestone 2 Local Auth Adversarial Challenge Harness', () {
    late LocalAuthSource authSource;
    late AuthProvider authProvider;

    setUp(() {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      authSource = LocalAuthSource();
      authProvider = AuthProvider(localAuthSource: authSource);
    });

    // =========================================================================
    // CHALLENGE 1: Duplicate Email Rejection & Exact Error String Verification
    // =========================================================================
    group('CHALLENGE 1: Duplicate Email Rejection & Exact Error Enforcement', () {
      test('LocalAuthSource strictly throws AuthException with exact message "Email ini telah terdaftar di perangkat ini"', () async {
        const primaryEmail = 'rendang.master@nusafood.id';
        const rawPassword = 'PasswordJuara123';

        // 1. Initial registration succeeds
        final registeredUser = await authSource.registerUser(
          name: 'Chef Minang',
          email: primaryEmail,
          password: rawPassword,
        );
        expect(registeredUser.email, equals(primaryEmail));

        // 2. Exact duplicate email
        expect(
          () => authSource.registerUser(
            name: 'Impostor Chef',
            email: primaryEmail,
            password: 'AnotherPassword456',
          ),
          throwsA(
            isA<AuthException>().having(
              (e) => e.message,
              'exact error message',
              equals('Email ini telah terdaftar di perangkat ini'),
            ),
          ),
          reason: 'Duplicate email must yield exact error: "Email ini telah terdaftar di perangkat ini"',
        );

        // 3. Case variation: uppercase, mixed-case
        final caseVariants = [
          'RENDANG.MASTER@NUSAFOOD.ID',
          'Rendang.Master@NusaFood.Id',
          'rEnDaNg.MaStEr@nUsAfOoD.iD',
        ];

        for (final variant in caseVariants) {
          expect(
            () => authSource.registerUser(
              name: 'Variant Impostor',
              email: variant,
              password: 'AnotherPassword456',
            ),
            throwsA(
              isA<AuthException>().having(
                (e) => e.message,
                'exact error message on case variation',
                equals('Email ini telah terdaftar di perangkat ini'),
              ),
            ),
            reason: 'Case variations must be caught and return exact duplicate error',
          );
        }

        // 4. Whitespace padding variation
        expect(
          () => authSource.registerUser(
            name: 'Whitespace Impostor',
            email: '   rendang.master@nusafood.id   ',
            password: 'AnotherPassword456',
          ),
          throwsA(
            isA<AuthException>().having(
              (e) => e.message,
              'exact error message on whitespace-padded email',
              equals('Email ini telah terdaftar di perangkat ini'),
            ),
          ),
          reason: 'Whitespace-padded email must be normalized and rejected with exact duplicate error',
        );

        // 5. Verify database integrity: only 1 user exists
        final allUsers = await authSource.getAllUsers();
        expect(allUsers.length, equals(1));
        expect(allUsers.first.id, equals(registeredUser.id));
      });

      test('AuthProvider.register returns false and sets errorMessage to exact string on duplicate email', () async {
        const email = 'sate.lilit@nusafood.id';

        // 1. First registration via AuthProvider succeeds
        final success1 = await authProvider.register(
          name: 'Wayan Bali',
          email: email,
          password: 'PasswordWayan123',
        );
        expect(success1, isTrue);
        expect(authProvider.isLoggedIn, isTrue);
        expect(authProvider.errorMessage, isNull);

        // 2. Second registration with uppercase duplicate email via AuthProvider
        final success2 = await authProvider.register(
          name: 'Made Impostor',
          email: 'SATE.LILIT@NUSAFOOD.ID',
          password: 'PasswordMade456',
        );

        expect(success2, isFalse);
        expect(authProvider.isLoggedIn, isFalse);
        expect(authProvider.currentUser, isNull);
        expect(
          authProvider.errorMessage,
          equals('Email ini telah terdaftar di perangkat ini'),
          reason: 'AuthProvider must expose exact error string "Email ini telah terdaftar di perangkat ini"',
        );
      });

      test('Stress duplicate check across a pool of 10 sequential users', () async {
        final registeredEmails = <String>[];

        for (var i = 0; i < 10; i++) {
          final email = 'user_$i@nusantara.id';
          registeredEmails.add(email);
          await authSource.registerUser(
            name: 'User $i',
            email: email,
            password: 'SecretPassword$i',
          );
        }

        final usersAfterInit = await authSource.getAllUsers();
        expect(usersAfterInit.length, equals(10));

        // Attempt duplicate registration against all 10 with scrambled case
        for (final registered in registeredEmails) {
          final scrambled = registered.toUpperCase();
          expect(
            () => authSource.registerUser(
              name: 'Duplicate $registered',
              email: scrambled,
              password: 'RandomPass12345',
            ),
            throwsA(
              isA<AuthException>().having(
                (e) => e.message,
                'message',
                equals('Email ini telah terdaftar di perangkat ini'),
              ),
            ),
          );
        }

        final usersAfterAttack = await authSource.getAllUsers();
        expect(usersAfterAttack.length, equals(10), reason: 'No duplicate users can leak into storage');
      });
    });

    // =========================================================================
    // CHALLENGE 2: SHA-256 Hashing Verification (64 Hex Chars, Non-Plaintext, Salted)
    // =========================================================================
    group('CHALLENGE 2: Password Hashing Verification (SHA-256, 64 Hex, Non-Plaintext)', () {
      const testPasswords = [
        'Short1',
        'StandardPassword123',
        'Rempah!Nusantara#2026\$Kunyit',
        'BumbuRawonSurabayaKluwekHitamManisGurih1234567890!@#%^&*()',
        'CotoMakassar123🌶️🍲',
      ];

      test('CryptoUtils.hashPassword produces exactly 64 lowercase hexadecimal characters for all inputs', () {
        final hexPattern = RegExp(r'^[a-f0-9]{64}$');

        for (final pass in testPasswords) {
          final hash = CryptoUtils.hashPassword(pass);
          expect(hash.length, equals(64), reason: 'SHA-256 digest must be exactly 64 characters long');
          expect(hexPattern.hasMatch(hash), isTrue, reason: 'Hash must contain only lowercase hexadecimal [a-f0-9]');
          expect(hash, isNot(equals(pass)), reason: 'Hash must never match raw password');
        }
      });

      test('Password hash incorporates defaultAppSalt and differs from unsalted raw SHA-256', () {
        for (final pass in testPasswords) {
          final saltedAppHash = CryptoUtils.hashPassword(pass);

          // Raw unsalted SHA-256
          final unsaltedBytes = utf8.encode(pass);
          final unsaltedDigest = sha256.convert(unsaltedBytes).toString();

          expect(
            saltedAppHash,
            isNot(equals(unsaltedDigest)),
            reason: 'Hash must incorporate salt token, not bare unsalted sha256',
          );

          // Explicit salted SHA-256 verification
          final expectedWithAppSalt = sha256
              .convert(utf8.encode('$pass${CryptoUtils.defaultAppSalt}'))
              .toString();
          expect(
            saltedAppHash,
            equals(expectedWithAppSalt),
            reason: 'Hash must match exact sha256(password + defaultAppSalt) algorithm',
          );
        }
      });

      test('Raw plaintext password is NEVER stored in SharedPreferences or exposed in UserModel.toSafeJson()', () async {
        const rawPassword = 'TopSecretPasswordRempah999!';
        const email = 'security.audit@nusafood.id';

        final user = await authSource.registerUser(
          name: 'Auditor Security',
          email: email,
          password: rawPassword,
        );

        // 1. Check user model fields
        expect(user.passwordHash, isNot(equals(rawPassword)));
        expect(user.passwordHash.length, equals(64));

        // 2. Inspect raw SharedPreferences JSON
        final prefs = await SharedPreferences.getInstance();
        final rawUsersJson = prefs.getString('nusa_food_local_users_store');
        expect(rawUsersJson, isNotNull);
        expect(
          rawUsersJson!.contains(rawPassword),
          isFalse,
          reason: 'Raw password must NEVER appear anywhere in stored JSON in SharedPreferences',
        );

        // 3. Inspect toSafeJson() sanitization
        final safeJson = user.toSafeJson();
        expect(safeJson.containsKey('passwordHash'), isFalse, reason: 'toSafeJson() must strictly omit passwordHash');
        expect(safeJson.containsKey('password'), isFalse, reason: 'toSafeJson() must strictly omit raw password');
      });

      test('CryptoUtils.hashPassword rejects empty password with ArgumentError', () {
        expect(
          () => CryptoUtils.hashPassword(''),
          throwsA(isA<ArgumentError>().having((e) => e.message, 'message', contains('Password cannot be empty'))),
        );
      });
    });

    // =========================================================================
    // CHALLENGE 3: Incorrect Password Login Fails Cleanly Without Exceptions
    // =========================================================================
    group('CHALLENGE 3: Login with Incorrect Password Fails Cleanly Without Exception', () {
      const email = 'rawon.setan@nusafood.id';
      const correctPassword = 'PasswordRawon123';

      setUp(() async {
        await authSource.registerUser(
          name: 'Cak Rawon',
          email: email,
          password: correctPassword,
        );
        await authSource.clearSession();
      });

      test('LocalAuthSource.loginUser with wrong password throws caught AuthException("Kata sandi salah")', () async {
        expect(
          () => authSource.loginUser(email: email, password: 'WrongPassword999'),
          throwsA(
            isA<AuthException>().having((e) => e.message, 'message', equals('Kata sandi salah')),
          ),
          reason: 'Incorrect password must throw descriptive AuthException("Kata sandi salah")',
        );

        // Ensure session remains unauthenticated
        final session = await authSource.getSession();
        expect(session.isLoggedIn, isFalse);
      });

      test('Case sensitivity in password check: uppercase/lowercase variation fails cleanly', () async {
        // Registered with 'PasswordRawon123'
        // Attempt login with 'passwordrawon123'
        expect(
          () => authSource.loginUser(email: email, password: correctPassword.toLowerCase()),
          throwsA(
            isA<AuthException>().having((e) => e.message, 'message', equals('Kata sandi salah')),
          ),
          reason: 'Passwords must be strictly case-sensitive',
        );

        // Attempt login with 'PASSWORDRAWON123'
        expect(
          () => authSource.loginUser(email: email, password: correctPassword.toUpperCase()),
          throwsA(
            isA<AuthException>().having((e) => e.message, 'message', equals('Kata sandi salah')),
          ),
        );
      });

      test('AuthProvider.login fails cleanly with false and sets errorMessage without crashing or unhandled exception', () async {
        // Attempting login with wrong password
        final loginResult = await authProvider.login(
          email: email,
          password: 'IncorrectPassword888',
        );

        expect(loginResult, isFalse, reason: 'Login must return boolean false, not throw unhandled error');
        expect(authProvider.isLoggedIn, isFalse);
        expect(authProvider.currentUser, isNull);
        expect(authProvider.isLoading, isFalse);
        expect(authProvider.session.isLoggedIn, isFalse);
        expect(authProvider.errorMessage, equals('Kata sandi salah'));
      });

      test('Brute force simulation: multiple consecutive failed logins do not corrupt state or crash', () async {
        final wrongPasswords = [
          'wrong1',
          'wrong2',
          'wrong3',
          'admin123',
          'PasswordRawon124',
        ];

        for (final badPass in wrongPasswords) {
          final res = await authProvider.login(email: email, password: badPass);
          expect(res, isFalse);
          expect(authProvider.isLoggedIn, isFalse);
          expect(authProvider.currentUser, isNull);
          expect(authProvider.isLoading, isFalse);
          expect(authProvider.errorMessage, equals('Kata sandi salah'));
        }

        // Now login with correct password succeeds immediately
        final success = await authProvider.login(email: email, password: correctPassword);
        expect(success, isTrue);
        expect(authProvider.isLoggedIn, isTrue);
        expect(authProvider.currentUser?.name, equals('Cak Rawon'));
        expect(authProvider.errorMessage, isNull);
      });

      test('AuthProvider.login with empty password fails gracefully with descriptive message', () async {
        final res = await authProvider.login(email: email, password: '');
        expect(res, isFalse);
        expect(authProvider.isLoggedIn, isFalse);
        expect(authProvider.errorMessage, equals('Kata sandi tidak boleh kosong'));
      });

      test('AuthProvider.login with non-existent email fails cleanly with "Email tidak terdaftar"', () async {
        final res = await authProvider.login(
          email: 'ghost.user@nusafood.id',
          password: 'PasswordAny123',
        );
        expect(res, isFalse);
        expect(authProvider.isLoggedIn, isFalse);
        expect(authProvider.errorMessage, equals('Email tidak terdaftar'));
      });
    });

    // =========================================================================
    // CHALLENGE 4: Session Persistence Across App Resumes & Complete Logout Clear
    // =========================================================================
    group('CHALLENGE 4: Session Persistence and Session Clear on Logout', () {
      test('Active session is persisted in SharedPreferences with all required keys', () async {
        final user = await authSource.registerUser(
          name: 'Ibu Fatimah',
          email: 'fatimah@nusafood.id',
          password: 'PasswordFatimah123',
        );

        // Check low-level SharedPreferences keys
        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getBool(LocalAuthSource.keyIsLoggedIn), isTrue);
        expect(prefs.getString(LocalAuthSource.keyCurrentUserId), equals(user.id));
        expect(prefs.getString(LocalAuthSource.keyUserName), equals('Ibu Fatimah'));
        expect(prefs.getString(LocalAuthSource.keyEmail), equals('fatimah@nusafood.id'));
        expect(prefs.getString(LocalAuthSource.keyLastActiveAt), isNotNull);

        final lastActive = DateTime.tryParse(prefs.getString(LocalAuthSource.keyLastActiveAt)!);
        expect(lastActive, isNotNull);
        expect(
          DateTime.now().difference(lastActive!).inSeconds.abs(),
          lessThan(5),
          reason: 'lastActiveAt must be fresh timestamp',
        );
      });

      test('Session re-hydration: fresh AuthProvider instance restores authenticated user via checkSession()', () async {
        final registered = await authSource.registerUser(
          name: 'Pak Joko',
          email: 'joko@nusafood.id',
          password: 'PasswordJoko123',
        );

        // Create a completely fresh AuthProvider simulating a cold app restart
        final coldAppProvider = AuthProvider(localAuthSource: authSource);
        expect(coldAppProvider.isLoggedIn, isFalse);
        expect(coldAppProvider.currentUser, isNull);

        // Trigger session hydration (as performed by SplashScreen)
        await coldAppProvider.checkSession();

        expect(coldAppProvider.isLoggedIn, isTrue);
        expect(coldAppProvider.currentUser, isNotNull);
        expect(coldAppProvider.currentUser!.id, equals(registered.id));
        expect(coldAppProvider.currentUser!.name, equals('Pak Joko'));
        expect(coldAppProvider.currentUser!.email, equals('joko@nusafood.id'));
        expect(coldAppProvider.session.isLoggedIn, isTrue);
        expect(coldAppProvider.session.userId, equals(registered.id));
      });

      test('Logout completely purges all session keys in SharedPreferences and resets provider state', () async {
        await authProvider.register(
          name: 'Rian D',
          email: 'rian@nusafood.id',
          password: 'PasswordRian123',
        );
        expect(authProvider.isLoggedIn, isTrue);

        // Execute logout
        await authProvider.logout();

        // 1. Check provider state
        expect(authProvider.isLoggedIn, isFalse);
        expect(authProvider.currentUser, isNull);
        expect(authProvider.session.isLoggedIn, isFalse);
        expect(authProvider.session.userId, isNull);
        expect(authProvider.errorMessage, isNull);

        // 2. Check low-level SharedPreferences
        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getBool(LocalAuthSource.keyIsLoggedIn), isFalse);
        expect(prefs.getString(LocalAuthSource.keyCurrentUserId), isNull);
        expect(prefs.getString(LocalAuthSource.keyUserName), isNull);
        expect(prefs.getString(LocalAuthSource.keyEmail), isNull);
        expect(prefs.getString(LocalAuthSource.keyLastActiveAt), isNull);

        // 3. User account remains intact in database for future logins
        final user = await authSource.getUserByEmail('rian@nusafood.id');
        expect(user, isNotNull);
        expect(user!.name, equals('Rian D'));
      });

      test('Stale/Corrupted session attack: checkSession recovers cleanly when stored userId no longer exists', () async {
        final prefs = await SharedPreferences.getInstance();
        // Manually inject a bogus session pointing to non-existent userId
        await prefs.setBool(LocalAuthSource.keyIsLoggedIn, true);
        await prefs.setString(LocalAuthSource.keyCurrentUserId, 'usr_bogus_ghost_id');
        await prefs.setString(LocalAuthSource.keyUserName, 'Ghost User');
        await prefs.setString(LocalAuthSource.keyEmail, 'ghost@nusafood.id');

        final provider = AuthProvider(localAuthSource: authSource);
        await provider.checkSession();

        // Must recover gracefully: purge stale session, set unauthenticated state
        expect(provider.isLoggedIn, isFalse);
        expect(provider.currentUser, isNull);
        expect(provider.session.isLoggedIn, isFalse);
        expect(prefs.getBool(LocalAuthSource.keyIsLoggedIn), isFalse);
        expect(prefs.getString(LocalAuthSource.keyCurrentUserId), isNull);
      });

      test('Multi-user sequential login-logout isolation: session never leaks previous user details', () async {
        // Register User A
        final userA = await authSource.registerUser(
          name: 'User A',
          email: 'user.a@nusafood.id',
          password: 'PasswordA123',
        );
        var session = await authSource.getSession();
        expect(session.userId, equals(userA.id));
        expect(session.userName, equals('User A'));

        // Logout User A
        await authSource.clearSession();
        session = await authSource.getSession();
        expect(session.isLoggedIn, isFalse);
        expect(session.userId, isNull);

        // Register User B
        final userB = await authSource.registerUser(
          name: 'User B',
          email: 'user.b@nusafood.id',
          password: 'PasswordB123',
        );
        session = await authSource.getSession();
        expect(session.userId, equals(userB.id));
        expect(session.userName, equals('User B'));
        expect(session.userId, isNot(equals(userA.id)));

        // Logout User B
        await authSource.clearSession();

        // Login as User A again
        await authSource.loginUser(email: 'user.a@nusafood.id', password: 'PasswordA123');
        session = await authSource.getSession();
        expect(session.userId, equals(userA.id));
        expect(session.userName, equals('User A'));
      });
    });
  });
}
