import 'package:shared_preferences/shared_preferences.dart';

class StreakService {
  static const _keyDate   = 'streak_last_date';
  static const _keyCount  = 'streak_count';

  Future<int> getStreak() async {
    final prefs = await SharedPreferences.getInstance();
    final lastStr = prefs.getString(_keyDate);
    if (lastStr == null) return 0;
    final last = DateTime.tryParse(lastStr);
    if (last == null) return 0;
    final today = _dateOnly(DateTime.now());
    final diff  = today.difference(_dateOnly(last)).inDays;
    // If missed more than 1 day, streak is broken
    if (diff > 1) {
      await prefs.setInt(_keyCount, 0);
      return 0;
    }
    return prefs.getInt(_keyCount) ?? 0;
  }

  /// Call this when user waters or fertilizes any plant
  Future<int> recordCareAction() async {
    final prefs = await SharedPreferences.getInstance();
    final today = _dateOnly(DateTime.now());
    final lastStr = prefs.getString(_keyDate);
    final last = lastStr != null ? DateTime.tryParse(lastStr) : null;

    int count = prefs.getInt(_keyCount) ?? 0;

    if (last == null) {
      // First ever action
      count = 1;
    } else {
      final diff = today.difference(_dateOnly(last)).inDays;
      if (diff == 0) {
        // Already counted today — don't change
      } else if (diff == 1) {
        // Consecutive day
        count++;
      } else {
        // Missed days — reset
        count = 1;
      }
    }

    await prefs.setString(_keyDate, today.toIso8601String());
    await prefs.setInt(_keyCount, count);
    return count;
  }

  DateTime _dateOnly(DateTime dt) => DateTime(dt.year, dt.month, dt.day);
}
