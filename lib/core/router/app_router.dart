import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rawat/core/l10n/l10n_extensions.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_item.dart';
import 'package:rawat/features/maintenance/presentation/providers/maintenance_providers.dart';
import 'package:rawat/features/maintenance/presentation/screens/add_item_screen.dart';
import 'package:rawat/features/maintenance/presentation/screens/dashboard_screen.dart';
import 'package:rawat/features/maintenance/presentation/screens/item_detail_screen.dart';
import 'package:rawat/features/maintenance/presentation/screens/template_pack_screen.dart';
import 'package:rawat/features/settings/presentation/screens/backup_screen.dart';
import 'package:rawat/features/shopping/presentation/screens/shopping_screen.dart';

abstract final class AppRoutes {
  static const String dashboard = 'dashboard';
  static const String shopping = 'shopping';
  static const String backup = 'backup';
  static const String addItem = 'add-item';
  static const String templatePacks = 'template-packs';
  static const String itemDetail = 'item-detail';
  static const String editItem = 'edit-item';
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
      bottomNavigationBar: NavigationBar(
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
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings_rounded),
            label: l10n.navBackup,
          ),
        ],
      ),
    );
  }
}
