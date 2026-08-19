import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Provider class for managing onboarding flow state
/// Handles the current page index and navigation between onboarding screens
class OnboardingProvider extends ChangeNotifier {
  static const _prefsKey = 'isOnboardingCompleted';
  // Private field to store the current page index (0, 1, or 2)
  int _currentPageIndex = 0;

  /// Getter to access the current page index
  /// Returns the index of the currently displayed onboarding screen
  int get currentPageIndex => _currentPageIndex;

  /// Updates the current page index and notifies all listeners
  /// This triggers a rebuild of all widgets listening to this provider
  ///
  /// [index] - The new page index to set (0 for SetLocation, 1 for MakeOrder, 2 for ReceiveOrder)
  void setPageIndex(int index) {
    _currentPageIndex = index;
    // Notify all listening widgets that the state has changed
    notifyListeners();
  }

  /// Navigates to the next onboarding screen
  /// Increments the current page index by 1 if not already on the last page
  void nextPage() {
    if (_currentPageIndex < 2) {
      _currentPageIndex++;
      notifyListeners();
    }
  }

  /// Skips the onboarding flow
  /// Sets the page index to the last screen (index 2)
  void skipToEnd() {
    _currentPageIndex = 2;
    notifyListeners();
  }

  /// Resets the onboarding flow to the first screen
  /// Useful when user wants to restart the onboarding process
  void reset() {
    _currentPageIndex = 0;
    notifyListeners();
  }

  /// Marks onboarding as finished and persists that to disk, so the splash
  /// screen never shows the intro flow again on a future cold start. Must be
  /// called when the user actually exits onboarding (Skip/Get Started on the
  /// final screen) — [reset] alone only resets in-memory page state.
  Future<void> completeOnboarding() async {
    _currentPageIndex = 0;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prefsKey, true);
  }
}
