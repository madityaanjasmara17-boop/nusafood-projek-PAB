import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nusa_food/data/datasources/local_favorite_source.dart';
import 'package:nusa_food/data/models/food_model.dart';
import 'package:nusa_food/logic/favorite_provider.dart';

void main() {
  group('Per-User Favorites Isolation & FavoriteProvider Unit Tests (QA-05)', () {
    late LocalFavoriteSource favoriteSource;

    // Standard mock culinary dishes matching 35 dataset specification
    const foodRendang = FoodModel(
      id: '2',
      name: 'Rendang Daging',
      originCity: 'Padang',
      originProvince: 'Sumatera Barat',
      islandRegion: 'Sumatera',
      category: 'Makanan Berat',
      imagePath: 'assets/images/rendang.jpg',
      rating: 5.0,
      description: 'Daging sapi yang dimasak perlahan dalam santan dan aneka rempah.',
      history: 'Kuliner Minangkabau warisan dunia.',
      tasteCharacteristics: ['Gurih', 'Kaya Rempah', 'Pedas'],
      ingredients: ['Daging Sapi', 'Santan', 'Lengkuas', 'Cabai Merah'],
      recipeSteps: ['Tumis bumbu halus', 'Masukkan santan dan daging', 'Masak perlahan hingga mengering'],
    );

    const foodPempek = FoodModel(
      id: '3',
      name: 'Pempek Palembang',
      originCity: 'Palembang',
      originProvince: 'Sumatera Selatan',
      islandRegion: 'Sumatera',
      category: 'Jajanan Khas',
      imagePath: 'assets/images/pempek.jpg',
      rating: 4.8,
      description: 'Olahan ikan tenggiri kenyal disajikan dengan kuah cuko manis asam pedas.',
      history: 'Kuliner tradisional Palembang sejak abad ke-16.',
      tasteCharacteristics: ['Asam', 'Manis', 'Pedas', 'Gurih'],
      ingredients: ['Ikan Tenggiri', 'Tepung Sagu', 'Gula Merah', 'Asam Jawa'],
      recipeSteps: ['Campur ikan giling dan sagu', 'Bentuk dan rebus adonan', 'Goreng dan sajikan bersama cuko'],
    );

    const foodRawon = FoodModel(
      id: '12',
      name: 'Rawon Surabaya',
      originCity: 'Surabaya',
      originProvince: 'Jawa Timur',
      islandRegion: 'Jawa',
      category: 'Makanan Berat',
      imagePath: 'assets/images/rawon.jpg',
      rating: 4.9,
      description: 'Sup daging sapi dengan kuah hitam pekat khas kluwek.',
      history: 'Sup tertua di Jawa tercatat dalam Prasasti Taji tahun 901 M.',
      tasteCharacteristics: ['Gurih', 'Legit', 'Kaya Rempah'],
      ingredients: ['Daging Sapi', 'Kluwek', 'Bawang Merah', 'Bawang Putih'],
      recipeSteps: ['Tumis bumbu kluwek', 'Rebus bersama daging hingga empuk', 'Sajikan hangat bersama tauge pendek'],
    );

    setUp(() {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      favoriteSource = LocalFavoriteSource();
    });

    group('1. LocalFavoriteSource Storage Key Scoping', () {
      test('favorites are strictly partitioned by user_favorites_<userId> keys', () async {
        const userA = 'user_001_budi';
        const userB = 'user_002_siti';

        await favoriteSource.addFavorite(userId: userA, foodId: '2'); // User A: Rendang
        await favoriteSource.addFavorite(userId: userB, foodId: '3'); // User B: Pempek

        final favoritesA = await favoriteSource.getFavoriteIds(userA);
        final favoritesB = await favoriteSource.getFavoriteIds(userB);

        expect(favoritesA, equals({'2'}));
        expect(favoritesB, equals({'3'}));

        // Verify underlying SharedPreferences keys
        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getStringList('user_favorites_user_001_budi'), equals(['2']));
        expect(prefs.getStringList('user_favorites_user_002_siti'), equals(['3']));
        expect(prefs.containsKey('user_favorites_'), isFalse);
      });

      test('empty or whitespace user ID throws ArgumentError', () async {
        expect(
          () => favoriteSource.getFavoriteIds(''),
          throwsA(isA<ArgumentError>()),
        );
        expect(
          () => favoriteSource.addFavorite(userId: '   ', foodId: '1'),
          throwsA(isA<ArgumentError>()),
        );
      });

      test('isFavorite accurately reports status per user', () async {
        await favoriteSource.addFavorite(userId: 'userA', foodId: '10');

        expect(await favoriteSource.isFavorite(userId: 'userA', foodId: '10'), isTrue);
        expect(await favoriteSource.isFavorite(userId: 'userB', foodId: '10'), isFalse);
        expect(await favoriteSource.isFavorite(userId: 'userA', foodId: '99'), isFalse);
      });

      test('toggleFavorite toggles bookmark and returns accurate boolean status', () async {
        const userId = 'user_test';
        const foodId = '5';

        final isFavAfterAdd = await favoriteSource.toggleFavorite(userId: userId, foodId: foodId);
        expect(isFavAfterAdd, isTrue);
        expect(await favoriteSource.isFavorite(userId: userId, foodId: foodId), isTrue);

        final isFavAfterRemove = await favoriteSource.toggleFavorite(userId: userId, foodId: foodId);
        expect(isFavAfterRemove, isFalse);
        expect(await favoriteSource.isFavorite(userId: userId, foodId: foodId), isFalse);
      });

      test('clearFavorites purges single user storage without affecting other users', () async {
        await favoriteSource.addFavorite(userId: 'userA', foodId: '1');
        await favoriteSource.addFavorite(userId: 'userB', foodId: '2');

        await favoriteSource.clearFavorites('userA');

        expect(await favoriteSource.getFavoriteIds('userA'), isEmpty);
        expect(await favoriteSource.getFavoriteIds('userB'), equals({'2'}));
      });
    });

    group('2. Multi-User Switching Invariant (Strict QA-05)', () {
      test('User A Rendang -> User B empty -> User B Pempek -> User A only Rendang', () async {
        const userA = 'user_alpha';
        const userB = 'user_beta';

        final provider = FavoriteProvider(favoriteSource: favoriteSource);
        provider.updateAvailableFoods([foodRendang, foodPempek, foodRawon]);

        // Step 1: User A logs in and favorites Rendang ('2')
        await provider.loadFavorites(userA);
        expect(provider.currentUserId, equals(userA));
        expect(provider.favoriteFoodIds, isEmpty);

        await provider.toggleFavorite(foodRendang);
        expect(provider.favoriteFoodIds, equals({'2'}));
        expect(provider.isFavorite('2'), isTrue);
        expect(provider.favoriteFoods.map((f) => f.name), equals(['Rendang Daging']));

        // Step 2: User A logs out (clear provider)
        provider.clear();
        expect(provider.currentUserId, isNull);
        expect(provider.favoriteFoodIds, isEmpty);
        expect(provider.favoriteFoods, isEmpty);

        // Step 3: User B logs in -> Favorites MUST be empty
        await provider.loadFavorites(userB);
        expect(provider.currentUserId, equals(userB));
        expect(provider.favoriteFoodIds, isEmpty, reason: 'User B must start with zero favorites');
        expect(provider.isFavorite('2'), isFalse, reason: 'User B must not inherit User A favorites');

        // Step 4: User B favorites Pempek ('3')
        await provider.toggleFavorite(foodPempek);
        expect(provider.favoriteFoodIds, equals({'3'}));
        expect(provider.isFavorite('3'), isTrue);
        expect(provider.isFavorite('2'), isFalse);
        expect(provider.favoriteFoods.map((f) => f.name), equals(['Pempek Palembang']));

        // Step 5: User B logs out
        provider.clear();

        // Step 6: User A logs back in -> User A MUST only see Rendang ('2'), NOT Pempek ('3')
        await provider.loadFavorites(userA);
        expect(provider.currentUserId, equals(userA));
        expect(provider.favoriteFoodIds, equals({'2'}), reason: 'User A must preserve Rendang only');
        expect(provider.isFavorite('2'), isTrue);
        expect(provider.isFavorite('3'), isFalse, reason: 'User A must never see User B Pempek');
        expect(provider.favoriteFoods.map((f) => f.name), equals(['Rendang Daging']));
      });
    });

    group('3. FavoriteProvider Optimistic UI & SnackBar Undo Action', () {
      test('toggleFavorite executes optimistic update and notifies listeners immediately', () async {
        final provider = FavoriteProvider(favoriteSource: favoriteSource);
        provider.updateAvailableFoods([foodRawon]);
        await provider.loadFavorites('user_01');

        var notifications = 0;
        provider.addListener(() => notifications++);

        await provider.toggleFavorite(foodRawon);

        expect(provider.isFavorite(foodRawon.id), isTrue);
        expect(provider.favoriteCount, equals(1));
        expect(notifications, greaterThanOrEqualTo(1));
      });

      test('undoRemoveFavorite restores last unfavorited dish', () async {
        final provider = FavoriteProvider(favoriteSource: favoriteSource);
        provider.updateAvailableFoods([foodRendang]);
        await provider.loadFavorites('user_01');

        // Add Rendang
        await provider.toggleFavorite(foodRendang);
        expect(provider.isFavorite(foodRendang.id), isTrue);

        // Remove Rendang
        await provider.toggleFavorite(foodRendang);
        expect(provider.isFavorite(foodRendang.id), isFalse);
        expect(provider.lastRemovedFood?.id, equals(foodRendang.id));

        // Trigger undo
        final restored = await provider.undoRemoveFavorite();
        expect(restored, isTrue);
        expect(provider.isFavorite(foodRendang.id), isTrue);
        expect(provider.lastRemovedFood, isNull);
      });

      test('toggleFavorite without active user sets error message', () async {
        final provider = FavoriteProvider(favoriteSource: favoriteSource);
        // Not loaded / logged in

        await provider.toggleFavorite(foodRendang);
        expect(provider.errorMessage, equals('Pengguna belum login'));
        expect(provider.favoriteFoodIds, isEmpty);
      });
    });
  });
}
