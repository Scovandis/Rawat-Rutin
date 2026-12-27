import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rawat/core/l10n/l10n_extensions.dart';
import 'package:rawat/features/maintenance/domain/entities/asset_identity.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_item.dart';
import 'package:rawat/features/maintenance/presentation/providers/asset_providers.dart';
import 'package:rawat/features/maintenance/presentation/providers/maintenance_providers.dart';
import 'package:rawat/features/maintenance/presentation/screens/add_item_screen.dart';
import 'package:rawat/features/maintenance/presentation/screens/asset_detail_screen.dart';
import 'package:rawat/features/maintenance/presentation/screens/asset_form_screen.dart';
import 'package:rawat/features/maintenance/presentation/screens/asset_list_screen.dart';
import 'package:rawat/features/maintenance/presentation/screens/dashboard_screen.dart';
import 'package:rawat/features/maintenance/presentation/screens/item_detail_screen.dart';
import 'package:rawat/features/maintenance/presentation/screens/template_pack_screen.dart';
import 'package:rawat/features/settings/presentation/screens/backup_screen.dart';
import 'package:rawat/features/shopping/presentation/screens/shopping_screen.dart';
import 'package:rawat/features/statistics/presentation/screens/statistics_screen.dart';

abstract final class AppRoutes {
  static const String dashboard = 'dashboard';
  static const String shopping = 'shopping';
  static const String statistics = 'statistics';
  static const String backup = 'backup';
  static const String addItem = 'add-item';
  static const String templatePacks = 'template-packs';
  static const String itemDetail = 'item-detail';
  static const String editItem = 'edit-item';
  static const String assets = 'assets';
  static const String addAsset = 'add-asset';
  static const String assetDetail = 'asset-detail';
  static const String editAsset = 'edit-asset';
}

final GlobalKey<NavigatorState> _rootNavigatorKey =
    GlobalKey<NavigatorState>(debugLabel: 'rootNav');

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/beranda',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return _MainNavigationShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/beranda',
                name: AppRoutes.dashboard,
                builder: (context, state) => DashboardScreen(
                  onOpenDetail: (id) => context.pushNamed(
                    AppRoutes.itemDetail,
                    pathParameters: <String, String>{'id': id},
                  ),
                  onOpenAddItem: () => context.pushNamed(AppRoutes.addItem),
                  onOpenAssets: () => context.pushNamed(AppRoutes.assets),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/belanja',
                name: AppRoutes.shopping,
                builder: (context, state) => ShoppingScreen(
                  onOpenItemDetail: (id) => context.pushNamed(
                    AppRoutes.itemDetail,
                    pathParameters: <String, String>{'id': id},
                  ),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/statistik',
                name: AppRoutes.statistics,
                builder: (context, state) => const StatisticsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/backup',
                name: AppRoutes.backup,
                builder: (context, state) => const BackupScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/barang/baru',
        name: AppRoutes.addItem,
        builder: (context, state) => AddItemScreen(
          onSaved: () => context.pop(),
          onOpenTemplatePacks: () => context.pushNamed(AppRoutes.templatePacks),
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/barang/template',
        name: AppRoutes.templatePacks,
        builder: (context, state) => TemplatePackScreen(
          onSaved: () => context.goNamed(AppRoutes.dashboard),
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/barang/:id',
        name: AppRoutes.itemDetail,
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return ItemDetailScreen(
            itemId: id,
            onEditItem: (item) => context.pushNamed(
              AppRoutes.editItem,
              pathParameters: <String, String>{'id': item.id},
              extra: item,
            ),
            onOpenAssetDetail: (assetId) => context.pushNamed(
              AppRoutes.assetDetail,
              pathParameters: <String, String>{'id': assetId},
            ),
            onDeleted: () => context.pop(),
          );
        },
        routes: [
          GoRoute(
            parentNavigatorKey: _rootNavigatorKey,
            path: 'edit',
            name: AppRoutes.editItem,
            builder: (context, state) {
              final extraItem = state.extra as MaintenanceItem?;
              if (extraItem != null) {
                return AddItemScreen(
                  existingItem: extraItem,
                  onSaved: () => context.pop(),
                );
              }
              final itemId = state.pathParameters['id'];
              return Consumer(
                builder: (context, ref, _) {
                  final items = ref.read(dashboardNotifierProvider).value?.allItems;
                  final resolved = items
                      ?.where((e) => e.id == itemId)
                      .firstOrNull;
                  return AddItemScreen(
                    existingItem: resolved,
                    onSaved: () => context.pop(),
                  );
                },
              );
            },
          ),
        ],
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/aset',
        name: AppRoutes.assets,
        builder: (context, state) => AssetListScreen(
          onOpenAsset: (id) => context.pushNamed(
            AppRoutes.assetDetail,
            pathParameters: <String, String>{'id': id},
          ),
          onAddAsset: () => context.pushNamed(AppRoutes.addAsset),
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/aset/baru',
        name: AppRoutes.addAsset,
        builder: (context, state) => AssetFormScreen(
          onSaved: () => context.pop(),
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/aset/:id',
        name: AppRoutes.assetDetail,
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return AssetDetailScreen(
            assetId: id,
            onEditAsset: (asset) => context.pushNamed(
              AppRoutes.editAsset,
              pathParameters: <String, String>{'id': asset.id},
              extra: asset,
            ),
            onOpenItem: (itemId) => context.pushNamed(
              AppRoutes.itemDetail,
              pathParameters: <String, String>{'id': itemId},
            ),
            onDeleted: () => context.pop(),
          );
        },
        routes: [
          GoRoute(
            parentNavigatorKey: _rootNavigatorKey,
            path: 'edit',
            name: AppRoutes.editAsset,
            builder: (context, state) {
              final extraAsset = state.extra as AssetIdentity?;
              if (extraAsset != null) {
                return AssetFormScreen(
                  existingAsset: extraAsset,
                  onSaved: () => context.pop(),
                );
              }
              final assetId = state.pathParameters['id']!;
              return Consumer(
                builder: (context, ref, _) {
                  final bundle = ref.read(assetDetailProvider(assetId)).value;
                  return AssetFormScreen(
                    existingAsset: bundle?.asset,
                    onSaved: () => context.pop(),
                  );
                },
              );
            },
          ),
        ],
      ),
    ],
  );
});

class _MainNavigationShell extends ConsumerWidget {
  const _MainNavigationShell({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final shoppingBadgeCount = ref.watch(
      dashboardNotifierProvider.select(
        (asyncState) => asyncState.value?.shoppingAlertCount ?? 0,
      ),
    );

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: MediaQuery.textScalerOf(context).clamp(
            maxScaleFactor: 1.15,
          ),
        ),
        child: NavigationBar(
          selectedIndex: navigationShell.currentIndex,
          onDestinationSelected: (index) {
            navigationShell.goBranch(
              index,
              initialLocation: index == navigationShell.currentIndex,
            );
          },
          destinations: [
          NavigationDestination(
            icon: const Icon(Icons.grid_view_outlined),
            selectedIcon: const Icon(Icons.grid_view_rounded),
            label: l10n.navHome,
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: shoppingBadgeCount > 0,
              label: Text('$shoppingBadgeCount'),
              child: const Icon(Icons.shopping_cart_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: shoppingBadgeCount > 0,
              label: Text('$shoppingBadgeCount'),
              child: const Icon(Icons.shopping_cart_rounded),
            ),
            label: l10n.navShopping,
          ),
          NavigationDestination(
            icon: const Icon(Icons.bar_chart_outlined),
            selectedIcon: const Icon(Icons.bar_chart_rounded),
            label: l10n.navStats,
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings_rounded),
            label: l10n.navBackup,
          ),
        ],
      ),
      ),
    );
  }
}
