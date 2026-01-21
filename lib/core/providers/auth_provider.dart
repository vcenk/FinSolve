import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/user_profile.dart';

/// Supabase client provider
final supabaseClientProvider = Provider<SupabaseClient>((ref) {
  return Supabase.instance.client;
});

/// Auth state provider - streams the current auth state
final authStateProvider = StreamProvider<User?>((ref) {
  final supabase = ref.watch(supabaseClientProvider);
  return supabase.auth.onAuthStateChange.map((event) => event.session?.user);
});

/// Current user provider
final currentUserProvider = Provider<User?>((ref) {
  return ref.watch(authStateProvider).valueOrNull;
});

/// User profile provider
final userProfileProvider = FutureProvider<UserProfile>((ref) async {
  final user = ref.watch(currentUserProvider);

  if (user == null) {
    return UserProfile.anonymous();
  }

  final supabase = ref.watch(supabaseClientProvider);

  try {
    final response = await supabase
        .from('profiles')
        .select()
        .eq('id', user.id)
        .single();

    return UserProfile.fromJson(response);
  } catch (e) {
    // If profile doesn't exist, create it
    final newProfile = UserProfile(
      id: user.id,
      email: user.email,
      subscriptionTier: SubscriptionTier.free,
      solvesUsedThisMonth: 0,
      createdAt: DateTime.now(),
    );

    await supabase.from('profiles').insert(newProfile.toJson());
    return newProfile;
  }
});

/// Auth service for authentication operations
class AuthService {
  AuthService(this._supabase);

  final SupabaseClient _supabase;

  /// Sign in with email and password
  Future<AuthResponse> signInWithEmail(String email, String password) async {
    return await _supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  /// Sign up with email and password
  Future<AuthResponse> signUpWithEmail(String email, String password) async {
    return await _supabase.auth.signUp(
      email: email,
      password: password,
    );
  }

  /// Sign in with Google
  Future<bool> signInWithGoogle() async {
    final response = await _supabase.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: 'io.finsolve.app://login-callback',
    );
    return response;
  }

  /// Sign in with Apple
  Future<bool> signInWithApple() async {
    final response = await _supabase.auth.signInWithOAuth(
      OAuthProvider.apple,
      redirectTo: 'io.finsolve.app://login-callback',
    );
    return response;
  }

  /// Sign out
  Future<void> signOut() async {
    await _supabase.auth.signOut();
  }

  /// Reset password
  Future<void> resetPassword(String email) async {
    await _supabase.auth.resetPasswordForEmail(email);
  }

  /// Update user profile
  Future<void> updateProfile(UserProfile profile) async {
    await _supabase
        .from('profiles')
        .update(profile.toJson())
        .eq('id', profile.id);
  }

  /// Update target exam
  Future<void> updateTargetExam(String userId, String exam) async {
    await _supabase
        .from('profiles')
        .update({'target_exam': exam})
        .eq('id', userId);
  }

  /// Increment solves used
  Future<void> incrementSolvesUsed(String userId) async {
    await _supabase.rpc('increment_solves_used', params: {'user_id': userId});
  }
}

/// Auth service provider
final authServiceProvider = Provider<AuthService>((ref) {
  final supabase = ref.watch(supabaseClientProvider);
  return AuthService(supabase);
});

/// Import SubscriptionTier
export '../models/user_profile.dart' show SubscriptionTier;
