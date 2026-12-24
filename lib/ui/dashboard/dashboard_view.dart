import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../app/colors.dart';
import '../add_visit/add_visit_view.dart';
import 'dashboard_view_model.dart';
import 'widgets/visit_tile.dart';

class Dashboard extends ConsumerWidget {
  const Dashboard({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        child: ref
            .watch(dashboardProvider)
            .when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => Center(
                child: TextButton(
                  onPressed: () => retryDashboard(ref),
                  child: const Text('Cannot open visit log. Retry'),
                ),
              ),
              data: (vm) => _content(context, ref, vm),
            ),
      ),
    );
  }

  Widget _content(BuildContext context, WidgetRef ref, DashboardViewModel vm) {
    final online = vm.online;
    final visits = vm.visits;
    final rows = visits.valueOrNull;
    final synced = vm.synced;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                itemCount: 1 + (rows?.length ?? 0),
                itemBuilder: (context, i) {
                  if (i > 0) return VisitTile(rows![i - 1]);
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.explore_rounded,
                            color: ink,
                            size: 27,
                          ),
                          const SizedBox(width: 8),
                          const Expanded(
                            child: Text(
                              'Field Visits',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 19,
                                color: ink,
                              ),
                            ),
                          ),
                          Icon(
                            online == true ? Icons.wifi : Icons.wifi_off,
                            size: 17,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            online == null
                                ? 'Checking'
                                : online
                                ? 'Online'
                                : 'Offline',
                          ),
                        ],
                      ),
                      const SizedBox(height: 26),
                      Text(
                        DateFormat('EEEE, MMMM d').format(DateTime.now()),
                        style: const TextStyle(
                          color: Color(0xff536862),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const Text(
                        "Today’s visits",
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          letterSpacing: -1,
                          color: ink,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 21),
                        decoration: BoxDecoration(
                          color: ink,
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: Row(
                          children: [
                            metric('Total', rows?.length, Colors.white),
                            metric('Synced', synced, mint),
                            metric(
                              'Pending',
                              vm.pending,
                              const Color(0xffffd296),
                            ),
                          ],
                        ),
                      ),
                      if (vm.demo)
                        const Padding(
                          padding: EdgeInsets.only(top: 10),
                          child: Text(
                            'Demo mode · Sync saves to this device only.',
                            style: TextStyle(fontSize: 13),
                          ),
                        ),
                      if (online == false)
                        const Text('Saved locally. Sync resumes when online.')
                      else if (vm.error)
                        const Text(
                          'Some visits could not vm. We’ll retry automatically.',
                          style: TextStyle(color: Colors.deepOrange),
                        ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Visit log',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 20,
                              ),
                            ),
                          ),
                          TextButton.icon(
                            onPressed: vm.busy
                                ? null
                                : () async {
                                    await vm.check();
                                    if (context.mounted &&
                                        ref
                                                .read(dashboardProvider)
                                                .valueOrNull
                                                ?.online ==
                                            false) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Offline. Visits will sync on reconnect.',
                                          ),
                                        ),
                                      );
                                    }
                                  },
                            icon: vm.busy
                                ? const SizedBox.square(
                                    dimension: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.sync),
                            label: Text(vm.busy ? 'Syncing' : 'Sync now'),
                          ),
                        ],
                      ),
                      if (visits.hasError)
                        TextButton(
                          onPressed: vm.retry,
                          child: const Text('Couldn’t read visits. Retry'),
                        )
                      else if (rows == null)
                        const LinearProgressIndicator()
                      else if (rows.isEmpty)
                        const Center(
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 48),
                            child: Column(
                              children: [
                                CircleAvatar(
                                  radius: 38,
                                  backgroundColor: Color(0xffdfefe6),
                                  child: Icon(
                                    Icons.storefront_outlined,
                                    size: 36,
                                    color: ink,
                                  ),
                                ),
                                SizedBox(height: 16),
                                Text(
                                  'No visits yet',
                                  style: TextStyle(
                                    fontSize: 19,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text('Add your first shop visit for today.'),
                              ],
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
              child: FilledButton.icon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(builder: (_) => const AddVisit()),
                ),
                icon: const Icon(Icons.add),
                label: const Text('Add visit'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget metric(String label, int? count, Color color) => Expanded(
    child: Column(
      children: [
        Text(
          count?.toString() ?? '–',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 32,
            color: color,
          ),
        ),
        Text(label, style: const TextStyle(color: Colors.white)),
      ],
    ),
  );
}
