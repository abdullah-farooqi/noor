import 'package:noor/main.dart';

/// Nūr (نور) — The Duolingo of Spiritual Recovery
///
/// An offline-first, compassionate prayer rebuilding companion for Muslims.
/// This file maps the conceptual architecture, database schema, user flows, 
/// and UX principles from the requirement documents into code. 
///
/// Graphify parses this file locally (AST-only) to build a structured, 
/// queryable knowledge graph of the product's concepts for other AI agents.
abstract class NurAppArchitecture {
  /// The root Flutter application entry point: [NurApp].
  NurApp get appRoot;

  /// The temporary splash placeholder until dashboard is built: [_SplashPlaceholder].
  /// Will be replaced by DashboardPage in Sprint 3.
  String get dashboardRoot;
}

// ==========================================
// 1. PRODUCT REQUIREMENTS & CORE PHILOSOPHY
// ==========================================

/// Core product values and ethical guidelines of Nūr.
abstract class ProductPhilosophy {
  /// Tiny Habits: Focus on "One prayer today" rather than overwhelming goals.
  void tinyHabits();

  /// Compassionate recovery: Avoid streak shaming or visible streak numbers by default.
  /// User must explicitly opt-in to see streaks.
  void graceMode();

  /// Shame Prevention: NEVER display total missed prayers (backlog/debt) on the UI.
  /// Displays are limited to "Today's Plan" only.
  void hideTotalBacklog();

  /// Ethical guidelines check (pre-launch audit).
  /// - No prayer is auto-marked without user notification.
  /// - 24-hour grace period before auto-marking missed prayers.
  /// - No "Missed" notification sent at the exact time of miss (prevents guilt).
  /// - Warm gray colors for missed states (never red).
  void ethicalGuidelines();
}

/// The MVP features list (P0 / Sacred Five)
abstract class MVPFeatures {
  /// Feature 1: 1-Tap Prayer Logging.
  /// Under 2 seconds, no confirmation modals, tactile haptic feedback.
  void oneTapLogging();

  /// Feature 2: Daily Recovery Plan Generator.
  /// Uses a FIFO queue of missed prayers to schedule goals (default 1 Qaza/day).
  void dailyRecoveryPlan();

  /// Feature 3: Compassionate Notifications.
  /// supportive, human notification copy before prayer times.
  void compassionateNotifications();

  /// Feature 4: Weekly Grace Reset.
  /// Banner shown on Sunday: "Bad week? Start fresh" resets visible progress.
  void weeklyGraceReset();

  /// Feature 5: Simple Weekly Progress.
  /// Text-only summary (e.g., "You prayed 4/7 days this week"). No complex charts.
  void weeklyProgressSummary();
}

// ==========================================
// 2. USER & SYSTEM FLOWS
// ==========================================

/// High-Level App States and Screens.
abstract class AppFlows {
  /// Onboarding Flow: Welcome (Screen 1) -> Location & Calc Method (Screen 2) 
  /// -> Starting Point (Screen 3) -> Notification Settings (Screen 4).
  /// Target completion time: <50 seconds.
  void onboardingFlow();

  /// Dashboard Flows:
  /// - State A: Active Prayer Window (Displays logged buttons with glow).
  /// - State B: Between Prayers (Timer showing time to next prayer).
  /// - State C: All Logged (Peace state with animated vector).
  void dashboardStates();

  /// Conditional dashboard warning/correction banners:
  /// - Battery Whitelist Banner: Prompts to disable battery optimizations.
  /// - Exact Alarm Banner: Warns if alarms are inexact.
  /// - Yesterday's Correction Banner: Prompts to correct yesterday's auto-missed prayers.
  void dashboardBanners();

  /// System Background routines:
  /// - BootCompletedReceiver: Silent alarm rescheduling on boot.
  /// - HeartbeatWorker (8h): Verifies alarm chain is active.
  /// - WatchdogWorker (6h): Repairs broken alarm schedules.
  /// - Auto-Mark (Midnight): Auto-marks unlogged prayers after a 24-hour grace window.
  void systemFlows();
}

// ==========================================
// 3. DATABASE SCHEMA & DATA MODEL
// ==========================================

/// Drift (SQLite) Local database tables.
abstract class DatabaseTables {
  /// Profiles table containing user configuration, location settings, and goals.
  void profilesTable({
    required String id,
    required String city,
    required String calcMethod,
    required String madhab,
    required int dailyQazaGoal,
    required bool graceModeEnabled,
    required bool onboardingComplete,
  });

  /// Prayer Logs: Immutable daily prayer entry (prayed_on_time, qaza, missed, not_logged).
  void prayerLogsTable({
    required String id,
    required String prayerName,
    required String status,
    required String method,
    required int loggedAt,
  });

  /// Qaza Queue: FIFO queue tracking missed prayers that need to be made up.
  void qazaQueueTable({
    required String id,
    required String prayerName,
    required String missedDate,
    required String status, // pending, assigned_today, completed
    required int queuePosition,
  });

  /// Prayer Times Cache: Stores computed prayer times for 30 days to reduce API requests.
  void prayerTimesCacheTable({
    required String city,
    required String calcMethod,
    required int expiresAt,
  });

  /// Daily Plans: Denormalized snapshot containing today's current prayer + assigned Qaza IDs.
  void dailyPlansTable({
    required String planDate,
    required String currentPrayer,
    required List<String> assignedQazaIds,
  });

  /// Notification Preferences: User notification configuration and quiet hours.
  void notificationPreferencesTable({
    required bool masterEnabled,
    required int prayerReminderMinutes,
    required bool eveningSummaryEnabled,
  });
}

/// System RPC functions & Local Database operations.
abstract class DatabaseOperations {
  /// Pulls the next Qaza items using FIFO queue positions.
  void getNextQazaItems();

  /// Assigns N pending Qaza items to today's daily plan.
  void assignQazaToToday();

  /// Aggregates all stats for the dashboard in a single transaction (saves processing/bandwidth).
  void getDashboardSummary();

  /// Fetches weekly performance metrics.
  void getWeeklyStats();

  /// Automatically marks prayers missed after the 24-hour grace window expires.
  void autoMarkMissedPrayers();

  /// Corrects an auto-marked prayer status and updates the Qaza queue.
  void correctPrayer();

  /// Generates the daily plan on dashboard start or at Fajr.
  void generateDailyPlan();
}
