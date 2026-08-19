import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:groccery/core/models/user_profile.dart';
import 'package:groccery/core/models/user_role.dart';
import 'package:groccery/core/services/supabase_client.dart';

/// Wraps Supabase auth + the user's `profiles` row (which carries their role).
class AuthProvider extends ChangeNotifier {
  UserProfile? _profile;
  bool _isLoading = false;

  // Completes once Supabase's auth stream has emitted its first event —
  // which fires after local-storage session hydration finishes. Right after
  // `Supabase.initialize()` returns, `auth.currentUser` can still briefly be
  // null even when a persisted session exists, so callers that need to know
  // "is there really no session" (e.g. the splash screen deciding whether to
  // route to login) must wait on this instead of reading currentUser
  // synchronously.
  final Completer<void> _authReady = Completer<void>();

  UserProfile? get profile => _profile;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _profile != null;
  UserRole? get currentRole => _profile?.role;
  User? get currentUser => supabase.auth.currentUser;

  AuthProvider() {
    supabase.auth.onAuthStateChange.listen((data) async {
      final session = data.session;
      if (session == null) {
        _profile = null;
        notifyListeners();
      } else {
        await _loadProfile(session.user.id, session.user.email);
      }
      if (!_authReady.isCompleted) {
        _authReady.complete();
      }
    });
  }

  /// Call at app startup to restore an existing session, if any. Waits for
  /// Supabase's initial auth-state emission before checking [isLoggedIn], so
  /// an already-logged-in user isn't sent back to the login screen just
  /// because session hydration hadn't finished yet.
  Future<void> restoreSession() async {
    await _authReady.future.timeout(
      const Duration(seconds: 5),
      onTimeout: () {},
    );
    // Fallback in case the timeout above fired before the auth stream's
    // first event: currentUser is the best info available at that point.
    final user = supabase.auth.currentUser;
    if (user != null && _profile == null) {
      await _loadProfile(user.id, user.email);
    }
  }

  Future<void> _loadProfile(String userId, String? email) async {
    final row = await supabase
        .from('profiles')
        .select()
        .eq('id', userId)
        .maybeSingle();
    if (row != null) {
      _profile = UserProfile.fromMap(row, email: email);
    }
    notifyListeners();
  }

  /// Signs in and verifies the resulting profile matches [expectedRole].
  /// Throws an [AuthException]-style [StateError] on role mismatch, and
  /// signs the session back out so a customer can't stay logged into an
  /// owner-only session by picking the wrong tab.
  Future<UserProfile> signIn({
    required String email,
    required String password,
    required UserRole expectedRole,
  }) async {
    _isLoading = true;
    notifyListeners();
    try {
      final result = await supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );
      final user = result.user;
      if (user == null) {
        throw StateError('Login failed. Please try again.');
      }
      final row = await supabase
          .from('profiles')
          .select()
          .eq('id', user.id)
          .maybeSingle();
      if (row == null) {
        await supabase.auth.signOut();
        throw StateError('No profile found for this account.');
      }
      final profile = UserProfile.fromMap(row, email: user.email);
      if (profile.role != expectedRole) {
        await supabase.auth.signOut();
        throw StateError(
          'This account is not registered as a ${expectedRole.name}.',
        );
      }
      _profile = profile;
      return profile;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Public signup is always a customer account — owner accounts are
  /// seeded directly in Supabase, never self-registered.
  ///
  /// Returns null (instead of a profile) when the project has "Confirm
  /// email" enabled: Supabase creates the account but issues no session
  /// until the confirmation link is clicked, so there is nothing to log
  /// the user into yet.
  Future<UserProfile?> signUpCustomer({
    required String email,
    required String password,
    String? fullName,
    String? phone,
  }) async {
    _isLoading = true;
    notifyListeners();
    try {
      final result = await supabase.auth.signUp(
        email: email,
        password: password,
        data: {
          'role': UserRole.customer.name,
          if (fullName != null) 'full_name': fullName,
          if (phone != null) 'phone': phone,
        },
      );
      final user = result.user;
      if (user == null) {
        throw StateError('Signup failed. Please try again.');
      }
      if (result.session == null) {
        // Email confirmation is required — no active session yet, so we
        // cannot read the profiles row (RLS requires an authenticated
        // caller) or treat this as a logged-in state.
        return null;
      }
      final row = await supabase
          .from('profiles')
          .select()
          .eq('id', user.id)
          .maybeSingle();
      final profile = row != null
          ? UserProfile.fromMap(row, email: user.email)
          : UserProfile(
              id: user.id,
              role: UserRole.customer,
              email: user.email,
            );
      _profile = profile;
      return profile;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Updates the current user's `profiles` row (name/phone) and refreshes
  /// local state so every screen watching [profile] updates immediately.
  Future<void> updateProfile({String? fullName, String? phone}) async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) {
      throw StateError('You must be logged in to update your profile.');
    }
    final updates = <String, dynamic>{
      if (fullName != null) 'full_name': fullName,
      if (phone != null) 'phone': phone,
    };
    if (updates.isEmpty) return;

    await supabase.from('profiles').update(updates).eq('id', userId);

    final current = _profile;
    if (current != null) {
      _profile = UserProfile(
        id: current.id,
        role: current.role,
        fullName: fullName ?? current.fullName,
        phone: phone ?? current.phone,
        email: current.email,
      );
      notifyListeners();
    }
  }

  /// Lets the currently-logged-in user (owner or customer) change their
  /// own email. Supabase sends a confirmation link to the new address.
  Future<void> updateEmail(String newEmail) async {
    await supabase.auth.updateUser(UserAttributes(email: newEmail));
  }

  /// Lets the currently-logged-in user change their own password.
  Future<void> updatePassword(String newPassword) async {
    await supabase.auth.updateUser(UserAttributes(password: newPassword));
  }

  Future<void> signOut() async {
    await supabase.auth.signOut();
    _profile = null;
    notifyListeners();
  }
}
