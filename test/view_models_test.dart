import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:your_take_home/domain/models/visit.dart';
import 'package:your_take_home/ui/add_visit/add_visit_view_model.dart';
import 'package:your_take_home/ui/dashboard/dashboard_view_model.dart';

void main() {
  test('dashboard counts failed visits separately from pending', () {
    final vm = DashboardViewModel(
      visits: AsyncData([
        for (final status in Status.values)
          Visit('Shop', Outcome.closed, '', status: status),
      ]),
      online: false,
      busy: false,
      error: true,
      demo: true,
      check: () async {},
      retry: () {},
    );
    expect(vm.visits.requireValue, hasLength(3));
    expect(vm.pending, 1);
    expect(vm.synced, 1);
  });
  test('invalid submissions stay idle without opening storage', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final subscription = container.listen(addVisitProvider, (_, _) {});
    final vm = container.read(addVisitProvider.notifier);
    expect(await vm.submit('   ', Outcome.closed, ''), isFalse);
    expect(await vm.submit('Shop', null, ''), isFalse);
    expect(subscription.read(), isA<AsyncData<void>>());
  });
}
