import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nusa_food/data/datasources/local_auth_source.dart';
import 'package:nusa_food/data/datasources/local_favorite_source.dart';
import 'package:nusa_food/data/datasources/local_food_source.dart';
import 'package:nusa_food/data/models/food_model.dart';
import 'package:nusa_food/logic/auth_provider.dart';
import 'package:nusa_food/logic/favorite_provider.dart';
import 'package:nusa_food/logic/food_provider.dart';

void main() {
  group('CHALLENGER-M2: Empirical Favorites Isolation & Filter Performance Stress Harness', () {
    late LocalAuthSource authSource;
    late LocalFavoriteSource favoriteSource;
    late LocalFoodSource foodSource;
    late AuthProvider authProvider;
    late FavoriteProvider favoriteProvider;

    // Standard culinary entities loaded from dataset or canonical specs
    late FoodModel foodRendang;
    late FoodModel foodRawon;
    late FoodModel foodPempek;
    late FoodModel foodGudeg;

    setUp(() async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      authSource = LocalAuthSource();
      favoriteSource = LocalFavoriteSource();
      foodSource = LocalFoodSource();
      authProvider = AuthProvider(localAuthSource: authSource);
      favoriteProvider = FavoriteProvider(
        favoriteSource: favoriteSource,
        foodSource: foodSource,
      );

      // Load foods to ensure canonical definitions
      final foods = await foodSource.loadFoods();
      favoriteProvider.updateAvailableFoods(foods);

      foodRendang = foods.firstWhere((f) => f.name.contains('Rendang'));
      foodRawon = foods.firstWhere((f) => f.name.contains('Rawon'));
      foodPempek = foods.firstWhere((f) => f.name.contains('Pempek Palembang'));
      foodGudeg = foods.firstWhere((f) => f.name.contains('Gudeg'));
    });

    group('1. QA-05 Exact Multi-User Workflow: User A -> Logout -> User B -> Logout -> User A', () {
      test('User A (Rendang, Rawon) -> Logout -> User B (0 items, adds Pempek) -> Logout -> User A (only Rendang, Rawon)', () async {
        const emailA = 'user_a@nusafood.id';
        const passA = 'PasswordA123';
        const emailB = 'user_b@nusafood.id';
        const passB = 'PasswordB123';

        // -----------------------------------------------------------------
        // Step 1: User A registers & logs in
        // -----------------------------------------------------------------
        final regA = await authProvider.register(
          name: 'User Alpha',
          email: emailA,
          password: passA,
        );
        expect(regA, isTrue, reason: 'User A registration must succeed');
        expect(authProvider.isLoggedIn, isTrue);
        final userA = authProvider.currentUser!;
        expect(userA.id, isNotEmpty);

        // Hydrate FavoriteProvider for User A
        await favoriteProvider.loadFavorites(userA.id);
        expect(favoriteProvider.currentUserId, equals(userA.id));
        expect(favoriteProvider.favoriteFoodIds, isEmpty);

        // User A favorites Rendang and Rawon
        await favoriteProvider.toggleFavorite(foodRendang);
        await favoriteProvider.toggleFavorite(foodRawon);

        // Assert User A favorites
        expect(favoriteProvider.favoriteFoodIds.length, equals(2));
        expect(favoriteProvider.favoriteFoodIds, containsAll([foodRendang.id, foodRawon.id]));
        expect(favoriteProvider.isFavorite(foodRendang.id), isTrue);
        expect(favoriteProvider.isFavorite(foodRawon.id), isTrue);
        expect(favoriteProvider.isFavorite(foodPempek.id), isFalse);
        expect(favoriteProvider.favoriteCount, equals(2));

        // -----------------------------------------------------------------
        // Step 2: User A logs out
        // -----------------------------------------------------------------
        await authProvider.logout();
        favoriteProvider.clear();

        // Assert User A session and in-memory cache are fully purged
        expect(authProvider.isLoggedIn, isFalse);
        expect(authProvider.currentUser, isNull);
        expect(favoriteProvider.currentUserId, isNull);
        expect(favoriteProvider.favoriteFoodIds, isEmpty);
        expect(favoriteProvider.favoriteFoods, isEmpty);
        expect(favoriteProvider.favoriteCount, equals(0));
        expect(favoriteProvider.lastRemovedFood, isNull);

        // -----------------------------------------------------------------
        // Step 3: User B registers & logs in
        // -----------------------------------------------------------------
        final regB = await authProvider.register(
          name: 'User Beta',
          email: emailB,
          password: passB,
        );
        expect(regB, isTrue, reason: 'User B registration must succeed');
        expect(authProvider.isLoggedIn, isTrue);
        final userB = authProvider.currentUser!;
        expect(userB.id, isNot(equals(userA.id)));

        // Hydrate FavoriteProvider for User B
        await favoriteProvider.loadFavorites(userB.id);
        expect(favoriteProvider.currentUserId, equals(userB.id));

        // ASSERT: User B favorites are completely empty (0 items)
        expect(favoriteProvider.favoriteFoodIds, isEmpty,
            reason: 'User B favorites must be completely empty (0 items) upon initial login');
        expect(favoriteProvider.favoriteCount, equals(0));
        expect(favoriteProvider.isFavorite(foodRendang.id), isFalse,
            reason: 'User B must NOT inherit Rendang from User A');
        expect(favoriteProvider.isFavorite(foodRawon.id), isFalse,
            reason: 'User B must NOT inherit Rawon from User A');

        // -----------------------------------------------------------------
        // Step 4: User B favorites Pempek -> logs out
        // -----------------------------------------------------------------
        await favoriteProvider.toggleFavorite(foodPempek);

        expect(favoriteProvider.favoriteFoodIds.length, equals(1));
        expect(favoriteProvider.favoriteFoodIds, contains(foodPempek.id));
        expect(favoriteProvider.isFavorite(foodPempek.id), isTrue);
        expect(favoriteProvider.isFavorite(foodRendang.id), isFalse);
        expect(favoriteProvider.isFavorite(foodRawon.id), isFalse);

        await authProvider.logout();
        favoriteProvider.clear();

        expect(favoriteProvider.currentUserId, isNull);
        expect(favoriteProvider.favoriteFoodIds, isEmpty);

        // -----------------------------------------------------------------
        // Step 5: User A logs back in
        // -----------------------------------------------------------------
        final loginA = await authProvider.login(email: emailA, password: passA);
        expect(loginA, isTrue, reason: 'User A login must succeed');
        expect(authProvider.currentUser!.id, equals(userA.id));

        await favoriteProvider.loadFavorites(userA.id);

        // ASSERT: User A sees ONLY Rendang and Rawon, NEVER Pempek
        expect(favoriteProvider.favoriteFoodIds.length, equals(2),
            reason: 'User A must see exactly 2 favorites');
        expect(favoriteProvider.favoriteFoodIds, containsAll([foodRendang.id, foodRawon.id]));
        expect(favoriteProvider.favoriteFoodIds, isNot(contains(foodPempek.id)),
            reason: 'User A must NEVER see User B\'s Pempek');
        expect(favoriteProvider.isFavorite(foodRendang.id), isTrue);
        expect(favoriteProvider.isFavorite(foodRawon.id), isTrue);
        expect(favoriteProvider.isFavorite(foodPempek.id), isFalse);

        // -----------------------------------------------------------------
        // Step 6: Direct SharedPreferences Inspection
        // -----------------------------------------------------------------
        final prefs = await SharedPreferences.getInstance();
        final rawListA = prefs.getStringList('user_favorites_${userA.id}');
        final rawListB = prefs.getStringList('user_favorites_${userB.id}');

        expect(rawListA, isNotNull);
        expect(rawListB, isNotNull);
        expect(Set<String>.from(rawListA!), equals({foodRendang.id, foodRawon.id}));
        expect(Set<String>.from(rawListB!), equals({foodPempek.id}));

        // Verify sets are strictly disjoint
        final intersection = Set<String>.from(rawListA).intersection(Set<String>.from(rawListB));
        expect(intersection, isEmpty, reason: 'Storage sets between users must have zero overlap');

        // Verify no unscoped key exists
        expect(prefs.containsKey('user_favorites_'), isFalse);
        expect(prefs.containsKey('favorites'), isFalse);
      });
    });

    group('2. Multi-User 3-Item Variant (DISPATCH.md item 1)', () {
      test('User Alpha marks 3 items -> logs out -> User Beta has 0 -> adds 1 -> Alpha sees original 3 unchanged', () async {
        final regAlpha = await authProvider.register(
          name: 'Alpha Tester',
          email: 'alpha@nusafood.id',
          password: 'Password123',
        );
        expect(regAlpha, isTrue);
        final idAlpha = authProvider.currentUser!.id;

        await favoriteProvider.loadFavorites(idAlpha);

        // Alpha adds 3 items: Rendang, Rawon, Gudeg
        await favoriteProvider.toggleFavorite(foodRendang);
        await favoriteProvider.toggleFavorite(foodRawon);
        await favoriteProvider.toggleFavorite(foodGudeg);

        expect(favoriteProvider.favoriteFoodIds.length, equals(3));
        expect(favoriteProvider.favoriteFoodIds, equals({foodRendang.id, foodRawon.id, foodGudeg.id}));

        // Alpha logs out
        await authProvider.logout();
        favoriteProvider.clear();

        // Beta registers and logs in
        final regBeta = await authProvider.register(
          name: 'Beta Tester',
          email: 'beta@nusafood.id',
          password: 'Password456',
        );
        expect(regBeta, isTrue);
        final idBeta = authProvider.currentUser!.id;

        await favoriteProvider.loadFavorites(idBeta);

        // Verify Beta has exactly 0 favorites
        expect(favoriteProvider.favoriteFoodIds.isEmpty, isTrue,
            reason: 'User Beta must have exactly 0 favorites');
        expect(favoriteProvider.favoriteCount, equals(0));

        // Beta adds 1 item: Pempek
        await favoriteProvider.toggleFavorite(foodPempek);
        expect(favoriteProvider.favoriteFoodIds, equals({foodPempek.id}));

        // Beta logs out
        await authProvider.logout();
        favoriteProvider.clear();

        // Alpha logs back in
        final loginAlpha = await authProvider.login(email: 'alpha@nusafood.id', password: 'Password123');
        expect(loginAlpha, isTrue);
        await favoriteProvider.loadFavorites(idAlpha);

        // Verify Alpha has original 3 favorites, unchanged, without Beta's favorite
        expect(favoriteProvider.favoriteFoodIds.length, equals(3));
        expect(favoriteProvider.favoriteFoodIds, equals({foodRendang.id, foodRawon.id, foodGudeg.id}));
        expect(favoriteProvider.favoriteFoodIds.contains(foodPempek.id), isFalse);
      });
    });

    group('3. Adversarial Edge Cases & Key Partitioning Stress', () {
      test('Key collision and prefix spoofing resistance (e.g. usr_1 vs usr_10 vs usr_1_extra)', () async {
        const id1 = 'usr_1';
        const id10 = 'usr_10';
        const id1Extra = 'usr_1_extra';

        await favoriteSource.addFavorite(userId: id1, foodId: foodRendang.id);
        await favoriteSource.addFavorite(userId: id10, foodId: foodRawon.id);
        await favoriteSource.addFavorite(userId: id1Extra, foodId: foodPempek.id);

        final favs1 = await favoriteSource.getFavoriteIds(id1);
        final favs10 = await favoriteSource.getFavoriteIds(id10);
        final favs1Extra = await favoriteSource.getFavoriteIds(id1Extra);

        expect(favs1, equals({foodRendang.id}));
        expect(favs10, equals({foodRawon.id}));
        expect(favs1Extra, equals({foodPempek.id}));

        // Clear one user and ensure others are completely unaffected
        await favoriteSource.clearFavorites(id1);
        expect(await favoriteSource.getFavoriteIds(id1), isEmpty);
        expect(await favoriteSource.getFavoriteIds(id10), equals({foodRawon.id}));
        expect(await favoriteSource.getFavoriteIds(id1Extra), equals({foodPempek.id}));
      });

      test('Whitespace in userId and foodId is safely normalized without data leakage', () async {
        const rawUserId = '  usr_padded_id  ';
        const rawFoodId = '  ${3}  '; // Rendang id padded

        await favoriteSource.addFavorite(userId: rawUserId, foodId: rawFoodId);

        // Reading with trimmed or untrimmed returns the same
        expect(await favoriteSource.isFavorite(userId: 'usr_padded_id', foodId: '3'), isTrue);
        expect(await favoriteSource.isFavorite(userId: rawUserId, foodId: rawFoodId), isTrue);

        final favs = await favoriteSource.getFavoriteIds('usr_padded_id');
        expect(favs, equals({'3'}));
      });

      test('Calling toggleFavorite when unauthenticated triggers error and does not mutate state', () async {
        final unauthProvider = FavoriteProvider(favoriteSource: favoriteSource);
        expect(unauthProvider.currentUserId, isNull);

        await unauthProvider.toggleFavorite(foodRendang);

        expect(unauthProvider.errorMessage, equals('Pengguna belum login'));
        expect(unauthProvider.favoriteFoodIds, isEmpty);
        expect(unauthProvider.favoriteCount, equals(0));
      });
    });

    group('4. Optimistic Toggle & SnackBar Undo Action Stress', () {
      setUp(() async {
        await authProvider.register(
          name: 'Undo Tester',
          email: 'undo@nusafood.id',
          password: 'Password123',
        );
        await favoriteProvider.loadFavorites(authProvider.currentUser!.id);
      });

      test('Optimistic UI update occurs before async persistence finishes', () async {
        var notifiedBeforeComplete = false;
        favoriteProvider.addListener(() {
          if (favoriteProvider.isFavorite(foodRendang.id)) {
            notifiedBeforeComplete = true;
          }
        });

        await favoriteProvider.toggleFavorite(foodRendang);
        expect(notifiedBeforeComplete, isTrue);
        expect(favoriteProvider.isFavorite(foodRendang.id), isTrue);
      });

      test('Rapid sequential toggle (add -> remove -> add -> remove) maintains data integrity', () async {
        for (var i = 0; i < 4; i++) {
          await favoriteProvider.toggleFavorite(foodRawon);
          final expectedFavorite = (i % 2 == 0); // i=0: true, i=1: false, i=2: true, i=3: false
          expect(favoriteProvider.isFavorite(foodRawon.id), equals(expectedFavorite));
        }

        expect(favoriteProvider.isFavorite(foodRawon.id), isFalse);
        final persistedFavs = await favoriteSource.getFavoriteIds(authProvider.currentUser!.id);
        expect(persistedFavs.contains(foodRawon.id), isFalse);
      });

      test('SnackBar undo restoration restores last removed food to both memory and storage', () async {
        // Step 1: Add Rendang
        await favoriteProvider.toggleFavorite(foodRendang);
        expect(favoriteProvider.isFavorite(foodRendang.id), isTrue);
        expect(favoriteProvider.lastRemovedFood, isNull);

        // Step 2: Remove Rendang
        await favoriteProvider.toggleFavorite(foodRendang);
        expect(favoriteProvider.isFavorite(foodRendang.id), isFalse);
        expect(favoriteProvider.lastRemovedFood, equals(foodRendang));

        // Step 3: Trigger undo (mimicking SnackBar "Batalkan" tap)
        final undoSuccess = await favoriteProvider.undoRemoveFavorite();
        expect(undoSuccess, isTrue, reason: 'undoRemoveFavorite must return true on restoration');

        // Verify restored in-memory
        expect(favoriteProvider.isFavorite(foodRendang.id), isTrue);
        expect(favoriteProvider.lastRemovedFood, isNull, reason: 'lastRemovedFood must be reset after undo');

        // Verify restored in persistent SharedPreferences storage
        final persisted = await favoriteSource.isFavorite(
          userId: authProvider.currentUser!.id,
          foodId: foodRendang.id,
        );
        expect(persisted, isTrue, reason: 'Restoration must persist to local storage');

        // Step 4: Second consecutive undo must fail (already consumed)
        final secondUndo = await favoriteProvider.undoRemoveFavorite();
        expect(secondUndo, isFalse, reason: 'Consecutive undo must return false');
      });

      test('Multiple sequential removals correctly track the latest item for SnackBar undo', () async {
        await favoriteProvider.toggleFavorite(foodRendang);
        await favoriteProvider.toggleFavorite(foodRawon);

        // Unfavorite Rendang first, then Rawon
        await favoriteProvider.toggleFavorite(foodRendang);
        expect(favoriteProvider.lastRemovedFood, equals(foodRendang));

        await favoriteProvider.toggleFavorite(foodRawon);
        expect(favoriteProvider.lastRemovedFood, equals(foodRawon));

        // Trigger undo -> should restore Rawon (the most recent)
        final undoRestored = await favoriteProvider.undoRemoveFavorite();
        expect(undoRestored, isTrue);
        expect(favoriteProvider.isFavorite(foodRawon.id), isTrue);
        expect(favoriteProvider.isFavorite(foodRendang.id), isFalse);
      });
    });

    group('5. Logout In-Memory Cache Clearing Invariant', () {
      test('clear() wipes all in-memory favorite caches and prevents cross-session leakage', () async {
        await authProvider.register(
          name: 'Cache User',
          email: 'cache@nusafood.id',
          password: 'Password123',
        );
        final userId = authProvider.currentUser!.id;
        await favoriteProvider.loadFavorites(userId);

        await favoriteProvider.toggleFavorite(foodRendang);
        await favoriteProvider.toggleFavorite(foodPempek);
        expect(favoriteProvider.favoriteCount, equals(2));

        // Execute logout and clear
        await authProvider.logout();
        favoriteProvider.clear();

        // Strict assertions on memory state
        expect(favoriteProvider.currentUserId, isNull);
        expect(favoriteProvider.favoriteFoodIds, isEmpty);
        expect(favoriteProvider.favoriteFoods, isEmpty);
        expect(favoriteProvider.favoriteCount, equals(0));
        expect(favoriteProvider.lastRemovedFood, isNull);
        expect(favoriteProvider.errorMessage, isNull);
        expect(favoriteProvider.isLoading, isFalse);

        // Attempting to query or mutate must not leak prior data
        expect(favoriteProvider.isFavorite(foodRendang.id), isFalse);
        expect(favoriteProvider.isFavorite(foodPempek.id), isFalse);

        // Calling toggleFavorite now fails safely
        await favoriteProvider.toggleFavorite(foodRendang);
        expect(favoriteProvider.errorMessage, equals('Pengguna belum login'));
        expect(favoriteProvider.favoriteFoodIds, isEmpty);
      });
    });

    group('6. Island Category Filter Latency Benchmark (<50ms SLA across 35 dishes)', () {
      late FoodProvider foodProvider;

      setUp(() async {
        foodProvider = FoodProvider(foodSource: foodSource);
        await foodProvider.loadFoods();
        expect(foodProvider.allFoods.length, equals(35));
      });

      test('All 7 island filter selections execute and evaluate filteredFoods strictly under 50ms', () {
        const filters = [
          'Semua',
          'Sumatera',
          'Jawa',
          'Kalimantan',
          'Sulawesi',
          'Bali & Nusa Tenggara',
          'Maluku & Papua',
        ];

        final executionTimes = <String, int>{};

        for (final filter in filters) {
          final stopwatch = Stopwatch()..start();
          foodProvider.selectIsland(filter);
          final results = foodProvider.filteredFoods;
          stopwatch.stop();

          final elapsedMs = stopwatch.elapsedMilliseconds;
          final elapsedMicros = stopwatch.elapsedMicroseconds;
          executionTimes[filter] = elapsedMicros;

          expect(elapsedMs, lessThan(50),
              reason: 'Filter "$filter" evaluation must take < 50ms (took ${elapsedMs}ms / $elapsedMicros μs)');
          expect(results, isNotEmpty,
              reason: 'Filter "$filter" must return matching items from the 35 dishes');
        }

        // Also test the alias 'Bali & NT'
        final aliasStopwatch = Stopwatch()..start();
        foodProvider.selectIsland('Bali & NT');
        final aliasResults = foodProvider.filteredFoods;
        aliasStopwatch.stop();

        expect(aliasStopwatch.elapsedMilliseconds, lessThan(50));
        expect(aliasResults.isNotEmpty, isTrue);
      });

      test('100-cycle rapid switching stress test maintains sub-50ms max latency and <5ms average', () {
        const chips = FoodProvider.islandFilterChips;
        final stopwatch = Stopwatch()..start();
        var maxCycleMicroseconds = 0;

        for (var i = 0; i < 100; i++) {
          final targetChip = chips[i % chips.length];
          final cycleWatch = Stopwatch()..start();
          foodProvider.selectIsland(targetChip);
          final items = foodProvider.filteredFoods;
          cycleWatch.stop();

          expect(items, isNotEmpty);
          if (cycleWatch.elapsedMicroseconds > maxCycleMicroseconds) {
            maxCycleMicroseconds = cycleWatch.elapsedMicroseconds;
          }
        }
        stopwatch.stop();

        final avgMicroseconds = stopwatch.elapsedMicroseconds / 100;
        final maxMs = maxCycleMicroseconds / 1000.0;
        final avgMs = avgMicroseconds / 1000.0;

        // Verify performance criteria
        expect(maxMs, lessThan(50.0),
            reason: 'Worst case filter switch latency must remain under 50ms (observed: ${maxMs}ms)');
        expect(avgMs, lessThan(5.0),
            reason: 'Average filter switch latency across 100 cycles must be under 5ms (observed: ${avgMs}ms)');
      });
    });
  });
}
