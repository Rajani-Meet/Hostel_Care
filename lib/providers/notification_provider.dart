import 'package:flutter/foundation.dart';
import 'package:hostel_care/models/notification_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class NotificationProvider with ChangeNotifier {
  final List<AppNotification> _notifications = [];
  final _supabase = Supabase.instance.client;

  List<AppNotification> get notifications => List.unmodifiable(_notifications);

  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  NotificationProvider() {
    _initRealtimeSubscription();
  }

  void _initRealtimeSubscription() {
    // Listen for changes in the 'complaints' table
    _supabase.from('complaints').stream(primaryKey: ['id']).listen((
      List<Map<String, dynamic>> data,
    ) {
      // This stream gives us the current state of the table (or rows).
      // However, for notifications, we ideally want events (INSERT/UPDATE).
      // .stream() is good for keeping a list in sync, but for alerts, .onPostgresChanges is better.
    });

    _supabase
        .channel('public:complaints')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'complaints',
          callback: (payload) {
            _handleRealtimeEvent(payload);
          },
        )
        .subscribe();
  }

  void _handleRealtimeEvent(PostgresChangePayload payload) {
    final eventType = payload.eventType;
    final newRecord = payload.newRecord;
    // final oldRecord = payload.oldRecord;

    String title = '';
    String body = '';

    if (eventType == PostgresChangeEvent.insert) {
      // New Complaint Created
      title = 'New Complaint';
      body = 'A new complaint "${newRecord['title']}" has been lodged.';
    } else if (eventType == PostgresChangeEvent.update) {
      // Complaint Updated
      final status = newRecord['status'];
      title = 'Complaint Update';
      body = 'Complaint "${newRecord['title']}" status changed to $status.';
    } else {
      return;
    }

    addNotification(title, body);
  }

  void addNotification(String title, String body) {
    final notification = AppNotification(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      body: body,
      timestamp: DateTime.now(),
    );
    _notifications.insert(0, notification);
    notifyListeners();
  }

  void markAsRead(String id) {
    final index = _notifications.indexWhere((n) => n.id == id);
    if (index != -1) {
      _notifications[index].isRead = true;
      notifyListeners();
    }
  }

  void markAllAsRead() {
    for (var n in _notifications) {
      n.isRead = true;
    }
    notifyListeners();
  }

  void clearAll() {
    _notifications.clear();
    notifyListeners();
  }
}
