import 'package:flutter_test/flutter_test.dart';
import 'package:nusa_food/data/datasources/local_food_source.dart';
import 'package:nusa_food/logic/search_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SearchProvider Unit Tests (Debounce & Multi-Parameter Filter)', () {
    late LocalFoodSource foodSource;
    late SearchProvider searchProvider;

    setUp(() {
      foodSource = LocalFoodSource();
      searchProvider = SearchProvider(foodSource: foodSource);
    });

    test('1. searchImmediate filters dishes by dish name', () async {
      await searchProvider.searchImmediate('Rendang');

      expect(searchProvider.searchResults, isNotEmpty);
      expect(
        searchProvider.searchResults.any((f) => f.name.toLowerCase().contains('rendang')),
        isTrue,
      );
    });

    test('2. searchImmediate filters dishes by city and province', () async {
      await searchProvider.searchImmediate('Padang');
      expect(searchProvider.searchResults, isNotEmpty);
      expect(
        searchProvider.searchResults.any((f) => f.originCity.toLowerCase().contains('padang')),
        isTrue,
      );

      await searchProvider.searchImmediate('Sumatera Barat');
      expect(searchProvider.searchResults, isNotEmpty);
    });

    test('3. searchImmediate filters dishes by ingredients', () async {
      await searchProvider.searchImmediate('kluwek');
      expect(searchProvider.searchResults, isNotEmpty);
      expect(
        searchProvider.searchResults.any((f) => f.name.toLowerCase().contains('rawon')),
        isTrue,
      );
    });

    test('4. clearQuery resets query, results, and state flags', () async {
      await searchProvider.searchImmediate('Gudeg');
      expect(searchProvider.searchResults, isNotEmpty);

      searchProvider.clearQuery();
      expect(searchProvider.query, isEmpty);
      expect(searchProvider.searchResults, isEmpty);
      expect(searchProvider.hasSearched, isFalse);
    });

    test('5. Popular search suggestions contains standard dishes', () {
      expect(SearchProvider.popularSuggestions, contains('Rendang'));
      expect(SearchProvider.popularSuggestions, contains('Rawon'));
      expect(SearchProvider.popularSuggestions, contains('Gudeg'));
      expect(SearchProvider.popularSuggestions, contains('Pempek'));
    });
  });
}
