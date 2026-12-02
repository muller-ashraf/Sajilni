import 'package:sajilni/core/constants/app_constants.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Initializes and exposes the shared [SupabaseClient] instance.
abstract final class SupabaseClientProvider {
  static Future<void> initialize() async {
    await Supabase.initialize(
      url: AppConstants.supabaseUrl,
      publishableKey: AppConstants.supabasePublishableKey,
    );
  }

  static SupabaseClient get client => Supabase.instance.client;
}
