import 'package:flutter/material.dart';
import 'package:sajilni/app/app.dart';
import 'package:sajilni/app/di/injection.dart';
import 'package:sajilni/core/network/supabase_client_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseClientProvider.initialize();
  final dependencies =
      AppDependencies.fromSupabase(SupabaseClientProvider.client);

  runApp(SajilniApp(dependencies: dependencies));
}
