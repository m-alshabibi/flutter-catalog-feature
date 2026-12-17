import 'package:flutter/material.dart';
import 'package:flutter_catalog_feature/core/result/result.dart';
import 'package:flutter_catalog_feature/features/catalog/domain/entities/catalog_item_entity.dart';
import 'package:flutter_catalog_feature/features/catalog/domain/entities/favorite_entity.dart';
import 'package:flutter_catalog_feature/features/catalog/domain/entities/group_entity.dart';
import 'package:flutter_catalog_feature/features/catalog/domain/repositories/catalog_item_repository.dart';
import 'package:flutter_catalog_feature/features/catalog/domain/repositories/favorite_repository.dart';
import 'package:flutter_catalog_feature/features/catalog/domain/repositories/group_repository.dart';
import 'package:flutter_catalog_feature/features/catalog/domain/usecases/add_favorite_use_case.dart';
import 'package:flutter_catalog_feature/features/catalog/domain/usecases/get_catalog_items_use_case.dart';
import 'package:flutter_catalog_feature/features/catalog/domain/usecases/get_favorite_catalog_items_use_case.dart';
import 'package:flutter_catalog_feature/features/catalog/domain/usecases/get_groups_use_case.dart';
import 'package:flutter_catalog_feature/features/catalog/domain/usecases/refresh_catalog_items_by_group_use_case.dart';
import 'package:flutter_catalog_feature/features/catalog/domain/usecases/refresh_favorites_use_case.dart';
import 'package:flutter_catalog_feature/features/catalog/domain/usecases/refresh_groups_use_case.dart';
import 'package:flutter_catalog_feature/features/catalog/domain/usecases/remove_favorite_use_case.dart';
import 'package:flutter_catalog_feature/features/catalog/presentation/controllers/catalog/catalog_cubit.dart';
import 'package:flutter_catalog_feature/features/catalog/presentation/controllers/favorites/favorites_cubit.dart';
import 'package:flutter_catalog_feature_example/app.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

class _EmptyGroupRepository implements GroupRepository {
  @override
  Future<Result<List<GroupEntity>>> getGroups() async => const Success([]);

  @override
  Future<Result<void>> refreshGroups() async => const Success(null);
}

class _UnusedCatalogItemRepository implements CatalogItemRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _EmptyFavoriteRepository implements FavoriteRepository {
  @override
  Future<Result<List<FavoriteEntity>>> getFavorites(String userId) async =>
      const Success([]);

  @override
  Future<Result<void>> refreshFavorites(String userId) async =>
      const Success(null);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('DemoApp displays the main navigation', (tester) async {
    final getIt = GetIt.asNewInstance();
    final groups = _EmptyGroupRepository();
    final catalogItems = _UnusedCatalogItemRepository();
    final favorites = _EmptyFavoriteRepository();

    getIt.registerFactory<CatalogCubit>(
      () => CatalogCubit(
        getGroupsUseCase: GetGroupsUseCase(groups),
        refreshGroupsUseCase: RefreshGroupsUseCase(groups),
        getCatalogItemsUseCase: GetCatalogItemsUseCase(catalogItems),
        refreshCatalogItemsByGroupUseCase:
            RefreshCatalogItemsByGroupUseCase(catalogItems),
      ),
    );
    getIt.registerFactoryParam<FavoritesCubit, String, void>(
      (userId, _) => FavoritesCubit(
        userId: userId,
        getFavoriteCatalogItemsUseCase: GetFavoriteCatalogItemsUseCase(
          favoriteRepository: favorites,
          catalogItemRepository: catalogItems,
        ),
        addFavoriteUseCase: AddFavoriteUseCase(favorites),
        removeFavoriteUseCase: RemoveFavoriteUseCase(favorites),
        refreshFavoritesUseCase: RefreshFavoritesUseCase(favorites),
      ),
    );

    try {
      await tester.pumpWidget(DemoApp(getIt: getIt, userId: 'test-user'));
      await tester.pumpAndSettle();

      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.text('Catalog'), findsWidgets);
      expect(find.text('Favorites'), findsWidgets);

      await tester.tap(find.byType(NavigationDestination).last);
      await tester.pumpAndSettle();
      expect(
        tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
        1,
      );
    } finally {
      await tester.pumpWidget(const SizedBox.shrink());
      await getIt.reset();
    }
  });
}
