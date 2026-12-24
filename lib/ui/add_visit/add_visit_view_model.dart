import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/visit.dart';
import '../../app/providers.dart';

final addVisitProvider =
    NotifierProvider.autoDispose<AddVisitViewModel, AsyncValue<void>>(
      AddVisitViewModel.new,
    );

class AddVisitViewModel extends AutoDisposeNotifier<AsyncValue<void>> {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  String? validateShop(String? value) =>
      value == null || value.trim().isEmpty ? 'Enter a shop name' : null;
  String? validateOutcome(Outcome? value) =>
      value == null ? 'Choose an outcome' : null;

  Future<bool> submit(String shop, Outcome? outcome, String notes) async {
    if (state.isLoading || validateShop(shop) != null || outcome == null) {
      return false;
    }
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref
          .read(repositoryProvider)
          .save(Visit(shop.trim(), outcome, notes.trim())),
    );
    return !state.hasError;
  }
}
