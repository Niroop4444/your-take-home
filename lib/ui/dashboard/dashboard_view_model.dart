import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/visit.dart';
import '../../app/providers.dart';

final _todayProvider = FutureProvider((ref) {
  ref.watch(repositoryProvider.select((repo) => repo.version));
  return ref.read(repositoryProvider).today();
});

final dashboardProvider = Provider((ref) {
  return ref.watch(databaseProvider).whenData((_) {
    final repo = ref.watch(repositoryProvider);
    return DashboardViewModel(
      visits: ref.watch(_todayProvider),
      online: repo.online,
      busy: repo.busy,
      error: repo.error,
      demo: repo.demo,
      check: repo.check,
      retry: () => ref.invalidate(_todayProvider),
    );
  });
});

void retryDashboard(WidgetRef ref) => ref.invalidate(databaseProvider);

class DashboardViewModel {
  const DashboardViewModel({
    required this.visits,
    required this.online,
    required this.busy,
    required this.error,
    required this.demo,
    required this.check,
    required this.retry,
  });
  final AsyncValue<List<Visit>> visits;
  final bool? online;
  final bool busy, error, demo;
  final Future<void> Function() check;
  final void Function() retry;
  int? get synced => _count(Status.synced);
  int? get pending => _count(Status.pending);
  int? _count(Status status) =>
      visits.valueOrNull?.where((v) => v.status == status).length;
}
