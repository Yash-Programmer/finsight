import 'package:flutter/foundation.dart';

class UserActivity {
  final String action;
  final String description;
  final DateTime timestamp;

  UserActivity({
    required this.action,
    required this.description,
    required this.timestamp,
  });

  String get timeAgo {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inSeconds < 60) {
      return '${difference.inSeconds} seconds ago';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes} minutes ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} hours ago';
    } else {
      return '${difference.inDays} days ago';
    }
  }
}

class UserActivityProvider extends ChangeNotifier {
  List<UserActivity> _activities = [];
  bool _isNewUser = true;

  List<UserActivity> get activities => _activities;
  bool get isNewUser => _isNewUser;

  // Get recent activities (last 30 seconds, max 4 items)
  List<UserActivity> get recentActivities {
    final now = DateTime.now();
    final thirtySecondsAgo = now.subtract(const Duration(seconds: 30));

    return _activities
        .where((activity) => activity.timestamp.isAfter(thirtySecondsAgo))
        .take(4)
        .toList();
  }

  void trackActivity(String action, String description) {
    final activity = UserActivity(
      action: action,
      description: description,
      timestamp: DateTime.now(),
    );

    _activities.insert(0, activity); // Add to beginning

    // Keep only last 50 activities to prevent memory issues
    if (_activities.length > 50) {
      _activities = _activities.take(50).toList();
    }

    // Mark user as not new after first activity
    if (_isNewUser) {
      _isNewUser = false;
    }

    notifyListeners();
  }

  void clearActivities() {
    _activities.clear();
    notifyListeners();
  }

  void markAsNewUser() {
    _isNewUser = true;
    notifyListeners();
  }
}
