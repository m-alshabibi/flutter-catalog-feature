import 'package:flutter/material.dart';
import 'package:flutter_catalog_feature/core/result/result.dart';
import 'package:flutter_catalog_feature/features/catalog/domain/entities/group_entity.dart';
import 'package:flutter_catalog_feature/features/catalog/presentation/catalog_feature.dart';
import 'package:flutter_catalog_feature/features/catalog/presentation/controllers/catalog/catalog_cubit.dart';
import 'package:flutter_catalog_feature/features/catalog/presentation/controllers/favorites/favorites_cubit.dart';
import 'package:flutter_catalog_feature/features/catalog/presentation/pages/catalog_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

import 'support/cubit_factories.dart';
import 'support/fake_repositories.dart';

void main() {
  late GetIt getIt;
  late FakeGroupRepository groups;
  late FakeCatalogItemRepository items;
  late FakeFavoriteRepository favorites;

  setUp(() {
    getIt = GetIt.asNewInstance();
    groups = FakeGroupRepository();
    items = FakeCatalogItemRepository();
    favorites = FakeFavoriteRepository();

    getIt.registerFactory<CatalogCubit>(
      () => createCatalogCubit(groups: groups, items: items),
    );
    getIt.registerFactoryParam<FavoritesCubit, String, void>(
      (userId, _) => createFavoritesCubit(
        userId: userId,
        favorites: favorites,
        items: items,
      ),
    );
  });

  tearDown(() async {
    await getIt.reset();
  });

  testWidgets(
    'renders cached groups and delegates group selection',
    (tester) async {
      final group = GroupEntity(id: 'group-1', name: 'Books');
      groups.groupsResult = Success([group]);
      GroupEntity? selectedGroup;

      await tester.pumpWidget(
        CatalogFeature(
          getIt: getIt,
          userId: 'user-42',
          child: MaterialApp(
            home: CatalogPage(
              onGroupTap: (group) => selectedGroup = group,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Catalog'), findsOneWidget);
      expect(find.text('Books'), findsOneWidget);
      expect(favorites.lastUserId, 'user-42');

      await tester.tap(find.text('Books'));
      await tester.pump();

      expect(selectedGroup, group);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
