import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../log_nodes/presentation/pages/schema_studio_page.dart';
import '../application/data_centre_providers.dart';
import '../domain/saved_view_models.dart';
import 'views/data_charts_view.dart';
import 'views/data_tables_view.dart';

/// Unified Data workspace hosting Logs (tables), Charts (visual analytics),
/// and Types (custom Log Type definitions).
class DataTab extends ConsumerWidget {
  const DataTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subView = ref.watch(dataTabSubViewProvider);

    return switch (subView) {
      DataTabSubView.logs => const DataTablesView(),
      DataTabSubView.charts => const DataChartsView(),
      DataTabSubView.types => const LogTypesView(),
    };
  }
}
