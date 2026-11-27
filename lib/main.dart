import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pocket_flow/app/app.dart';
import 'package:pocket_flow/app/di.dart';
import 'package:pocket_flow/data/seed.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final container = ProviderContainer();
  final db = container.read(databaseProvider);
  if (kDebugMode) {
    // Debug builds start with the design's sample figures.
    await seedSampleData(db, today: container.read(clockProvider).now());
  } else {
    await seedDefaultCategories(db);
  }
  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const PocketFlowApp(),
    ),
  );
}
