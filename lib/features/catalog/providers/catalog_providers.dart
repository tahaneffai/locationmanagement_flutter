import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/app_providers.dart';
import '../data/car.dart';
import '../data/catalog_api.dart';
import '../data/catalog_page_result.dart';
import 'catalog_state.dart';

final catalogApiProvider = Provider<CatalogApi>((ref) {
  final tokenStorage = ref.watch(tokenStorageProvider);
  return CatalogApi(tokenStorage: tokenStorage);
});

final carsProvider = FutureProvider<List<Car>>((ref) {
  return ref.read(catalogApiProvider).getCars();
});

final carsPagedProvider = FutureProvider<CatalogPageResult>((ref) {
  final filter = ref.watch(catalogFilterProvider);
  return ref.read(catalogApiProvider).getCarsPaged(
        page: filter.page,
        size: filter.size,
        sort: filter.sort,
        brand: filter.brand?.trim().isEmpty == true ? null : filter.brand,
        year: filter.year,
        availableSale: filter.availableSale,
      );
});

final allCarsProvider = FutureProvider<List<Car>>((ref) {
  return ref.read(catalogApiProvider).getAllCars();
});

final carByIdProvider = FutureProvider.family<Car, String>((ref, id) {
  return ref.read(catalogApiProvider).getCarById(id);
});

/// First page of cars with no filters for Home "Featured Cars".
final featuredCarsProvider = FutureProvider<CatalogPageResult>((ref) {
  return ref.read(catalogApiProvider).getCarsPaged(page: 0, size: 5);
});

/// First 3 cars for Home "Recommended for you".
final recommendedCarsProvider = FutureProvider<CatalogPageResult>((ref) {
  return ref.read(catalogApiProvider).getCarsPaged(page: 0, size: 3);
});
