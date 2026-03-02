import 'package:shared_preferences/shared_preferences.dart';

class OnboardingManager {
  static const String _kKeyHasSeenWelcome = 'has_seen_welcome_v1';
  static const String _kKeyHasSeenPublishGuide = 'has_seen_publish_guide_v1';
  static const String _kKeyHasSeenMoodStarGuide = 'has_seen_mood_star_guide_v1';
  static const String _kKeyHasSeenFlipCardGuide = 'has_seen_flip_card_guide_v1'; // New

  static final OnboardingManager instance = OnboardingManager._();
  OnboardingManager._();

  Future<bool> shouldShowWelcome() async {
    final prefs = await SharedPreferences.getInstance();
    return !(prefs.getBool(_kKeyHasSeenWelcome) ?? false);
  }

  Future<void> markWelcomeAsSeen() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kKeyHasSeenWelcome, true);
  }

  Future<bool> shouldShowPublishGuide() async {
    final prefs = await SharedPreferences.getInstance();
    return !(prefs.getBool(_kKeyHasSeenPublishGuide) ?? false);
  }

  Future<void> markPublishGuideAsSeen() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kKeyHasSeenPublishGuide, true);
  }

  Future<bool> shouldShowMoodStarGuide() async {
    final prefs = await SharedPreferences.getInstance();
    // Only show if publish guide is seen
    final hasSeenPublish = prefs.getBool(_kKeyHasSeenPublishGuide) ?? false;
    final hasSeenThis = prefs.getBool(_kKeyHasSeenMoodStarGuide) ?? false;
    return hasSeenPublish && !hasSeenThis;
  }

  Future<void> markMoodStarGuideAsSeen() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kKeyHasSeenMoodStarGuide, true);
  }

  Future<bool> shouldShowFlipCardGuide() async {
    final prefs = await SharedPreferences.getInstance();
    // Show after Mood Star guide is seen
    final hasSeenMoodStar = prefs.getBool(_kKeyHasSeenMoodStarGuide) ?? false;
    final hasSeenThis = prefs.getBool(_kKeyHasSeenFlipCardGuide) ?? false;
    return hasSeenMoodStar && !hasSeenThis;
  }

  Future<void> markFlipCardGuideAsSeen() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kKeyHasSeenFlipCardGuide, true);
  }
  
  // Reset for testing
  Future<void> resetAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kKeyHasSeenWelcome);
    await prefs.remove(_kKeyHasSeenPublishGuide);
    await prefs.remove(_kKeyHasSeenMoodStarGuide);
    await prefs.remove(_kKeyHasSeenFlipCardGuide);
  }
}
