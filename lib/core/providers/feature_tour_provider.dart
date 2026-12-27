import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rawat/core/providers/domain_providers.dart';

class FeatureTourKeys {
  FeatureTourKeys()
      : scope = 'rawat_feature_tour_${_nextScopeId++}';

  static int _nextScopeId = 0;

  final String scope;
  final GlobalKey assetsButtonKey = GlobalKey(debugLabel: 'tour_assets_btn');
  final GlobalKey addTemplateFabKey = GlobalKey(debugLabel: 'tour_add_fab');
  final GlobalKey statsTabKey = GlobalKey(debugLabel: 'tour_stats_tab');
  final GlobalKey backupTabKey = GlobalKey(debugLabel: 'tour_backup_tab');

  List<GlobalKey> get orderedKeys => <GlobalKey>[
        assetsButtonKey,
        addTemplateFabKey,
        statsTabKey,
        backupTabKey,
      ];
}

final featureTourKeysProvider = Provider<FeatureTourKeys>(
  (ref) => FeatureTourKeys(),
);

class FeatureTourState extends Equatable {
  const FeatureTourState({
    this.pendingRequestToken = 0,
    this.hasSeenTour = false,
  });

  final int pendingRequestToken;
  final bool hasSeenTour;

  bool get shouldShowTour => pendingRequestToken > 0;

  FeatureTourState copyWith({
    int? pendingRequestToken,
    bool? hasSeenTour,
  }) {
    return FeatureTourState(
      pendingRequestToken: pendingRequestToken ?? this.pendingRequestToken,
      hasSeenTour: hasSeenTour ?? this.hasSeenTour,
    );
  }

  @override
  List<Object?> get props => <Object?>[pendingRequestToken, hasSeenTour];
}

class FeatureTourNotifier extends Notifier<FeatureTourState> {
  static const String _seenPrefKey = 'feature_tour_v1_1_seen';

  int _nextToken = 1;
  bool _initialChecked = false;
  bool _disposed = false;

  @override
  FeatureTourState build() {
    _disposed = false;
    _initialChecked = false;
    ref.onDispose(() {
      _disposed = true;
    });
    final enabled = ref.watch(featureTourEnabledProvider);
    if (enabled) {
      unawaited(_checkInitialVisibility());
    }
    return const FeatureTourState();
  }

  Future<void> _checkInitialVisibility() async {
    if (_initialChecked) {
      return;
    }
    _initialChecked = true;
    final repo = ref.read(settingsRepositoryProvider);
    final saved = await repo.getValue(_seenPrefKey);
    if (_disposed) {
      return;
    }
    final seen = saved == 'true';
    if (seen) {
      state = state.copyWith(hasSeenTour: true);
    } else if (!state.shouldShowTour) {
      state = state.copyWith(
        hasSeenTour: false,
        pendingRequestToken: _nextToken++,
      );
    }
  }

  void consumePendingRequest() {
    if (state.pendingRequestToken == 0) {
      return;
    }
    state = state.copyWith(pendingRequestToken: 0);
  }

  Future<void> markTourCompleted() async {
    state = state.copyWith(
      pendingRequestToken: 0,
      hasSeenTour: true,
    );
    await ref.read(settingsRepositoryProvider).saveValue(_seenPrefKey, 'true');
  }

  void requestReplay() {
    state = state.copyWith(pendingRequestToken: _nextToken++);
  }
}

final featureTourProvider =
    NotifierProvider<FeatureTourNotifier, FeatureTourState>(
  FeatureTourNotifier.new,
);
