import 'package:sajilni/model/teacher_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Handles Supabase authentication and teacher profile retrieval.
class AuthRepository {
  final SupabaseClient _supabase;

  AuthRepository([SupabaseClient? client])
      : _supabase = client ?? Supabase.instance.client;

  User? get currentUser => _supabase.auth.currentUser;

  Session? get currentSession => _supabase.auth.currentSession;

  Stream<AuthState> get onAuthStateChange => _supabase.auth.onAuthStateChange;

  /// Signs in an existing teacher with email and password.
  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) {
    return _supabase.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
  }

  /// Registers a new teacher account; the `on_auth_user_created` DB trigger
  /// automatically creates the corresponding `public.teachers` record.
  Future<AuthResponse> signUp({
    required String fullName,
    required String email,
    required String password,
  }) {
    return _supabase.auth.signUp(
      email: email.trim(),
      password: password,
      data: {'full_name': fullName.trim()},
    );
  }

  /// Signs out the current teacher.
  Future<void> signOut() {
    return _supabase.auth.signOut();
  }

  /// Loads the authenticated teacher's profile from `public.teachers`.
  /// Falls back to Auth user metadata if the profile row is temporarily absent.
  Future<TeacherModel> getTeacherProfile() async {
    final user = _supabase.auth.currentUser;
    if (user == null) {
      throw const AuthException('لا توجد جلسة مستخدم نشطة');
    }

    final response = await _supabase
        .from('teachers')
        .select()
        .eq('id', user.id)
        .maybeSingle();

    if (response != null) {
      return TeacherModel.fromJson(response);
    }

    final fallbackName =
        (user.userMetadata?['full_name']?.toString().trim().isNotEmpty ?? false)
            ? user.userMetadata!['full_name'].toString().trim()
            : (user.email?.split('@').first ?? 'معلم');

    return TeacherModel(
      id: user.id,
      fullName: fallbackName,
      email: user.email ?? '',
    );
  }
}
