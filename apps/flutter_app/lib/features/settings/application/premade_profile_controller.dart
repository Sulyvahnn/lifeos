import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:meta/meta.dart';

import '../../../app/providers.dart';
import '../../../core/demo/premade_profile_manifest.dart';
import '../../../core/demo/premade_profile_seeder.dart';
import '../../atlas/application/atlas_providers.dart';

final premadeProfileSeederProvider = Provider<PremadeProfileSeeder>((ref) {
  final clockFn = ref.watch(atlasClockProvider);
  return PremadeProfileSeeder(
    db: ref.watch(appDatabaseProvider),
    clock: ref.watch(hlcClockProvider),
    nowMs: () => clockFn().millisecondsSinceEpoch,
    rolloverHour: () => ref.read(dayRolloverHourProvider),
  );
});

@immutable
class PremadeProfileUiState {
  const PremadeProfileUiState({
    required this.status,
    this.isBusy = false,
    this.hasInitialized = false,
    this.errorMessage,
  });

  final PremadeProfileStatus status;
  final bool isBusy;
  final bool hasInitialized;
  final String? errorMessage;

  PremadeProfileUiState copyWith({
    PremadeProfileStatus? status,
    bool? isBusy,
    bool? hasInitialized,
    String? errorMessage,
    bool clearError = false,
  }) {
    return PremadeProfileUiState(
      status: status ?? this.status,
      isBusy: isBusy ?? this.isBusy,
      hasInitialized: hasInitialized ?? this.hasInitialized,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class PremadeProfileController extends Notifier<PremadeProfileUiState> {
  @override
  PremadeProfileUiState build() {
    unawaited(_loadStatus());
    return const PremadeProfileUiState(
      status: PremadeProfileStatus(isLoaded: false),
    );
  }

  Future<void> _loadStatus() async {
    try {
      final status = await ref.read(premadeProfileSeederProvider).getStatus();
      if (!ref.mounted) {
        return;
      }
      state = state.copyWith(
        status: status,
        hasInitialized: true,
        clearError: true,
      );
    } on Object catch (error) {
      if (!ref.mounted) {
        return;
      }
      state = state.copyWith(
        hasInitialized: true,
        errorMessage: error.toString(),
      );
    }
  }

  Future<PremadeProfileStatus?> fillOrUpdate() async {
    if (state.isBusy) {
      return null;
    }
    state = state.copyWith(isBusy: true, clearError: true);
    try {
      final status = await ref.read(premadeProfileSeederProvider).fillOrUpdate();
      await ref.read(profileNameProvider.notifier).reload();
      await ref.read(profileBirthdateProvider.notifier).reload();
      if (!ref.mounted) {
        return status;
      }
      state = state.copyWith(
        status: status,
        isBusy: false,
        hasInitialized: true,
        clearError: true,
      );
      return status;
    } on Object catch (error) {
      if (ref.mounted) {
        state = state.copyWith(
          isBusy: false,
          errorMessage: error.toString(),
        );
      }
      return null;
    }
  }

  Future<ClearPremadeResult?> clear() async {
    if (state.isBusy) {
      return null;
    }
    state = state.copyWith(isBusy: true, clearError: true);
    try {
      final result = await ref.read(premadeProfileSeederProvider).clear();
      await ref.read(profileNameProvider.notifier).reload();
      await ref.read(profileBirthdateProvider.notifier).reload();
      if (!ref.mounted) {
        return result;
      }
      state = state.copyWith(
        status: const PremadeProfileStatus(isLoaded: false),
        isBusy: false,
        hasInitialized: true,
        clearError: true,
      );
      return result;
    } on Object catch (error) {
      if (ref.mounted) {
        state = state.copyWith(
          isBusy: false,
          errorMessage: error.toString(),
        );
      }
      return null;
    }
  }
}

final premadeProfileControllerProvider =
    NotifierProvider<PremadeProfileController, PremadeProfileUiState>(
  PremadeProfileController.new,
);
