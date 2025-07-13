import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../firebase/Getnotification.dart';

class NotificationScreen extends StatefulWidget {
  final String driverId;
  final FireNotificationService _notificationService;

  NotificationScreen({
    required this.driverId,
    FireNotificationService? notificationService,
    super.key,
  }) : _notificationService = notificationService ?? FireNotificationService();

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _showUnreadOnly = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: _buildAppBar(),
      body: Column(
        children: [
          _buildFilterChips(),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: widget._notificationService.getNotificationsForDriver(
                widget.driverId,
              ),
              builder: (context, snapshot) {
                // Add more specific error handling
                if (snapshot.hasError) {
                  print('StreamBuilder error: ${snapshot.error}');
                  return _buildErrorState(snapshot.error);
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return _buildLoadingState();
                }

                // Check if snapshot has data and is not null
                if (!snapshot.hasData) {
                  return _buildEmptyState();
                }

                final notifications = snapshot.data!.docs;

                if (notifications.isEmpty) {
                  return _buildEmptyState();
                }

                List<QueryDocumentSnapshot> filteredNotifications;
                try {
                  filteredNotifications =
                      _showUnreadOnly
                          ? notifications.where((doc) {
                            try {
                              final data = doc.data() as Map<String, dynamic>?;
                              if (data == null) return false;
                              return !(data['isRead'] ?? false);
                            } catch (e) {
                              print('Error filtering notification: $e');
                              return false;
                            }
                          }).toList()
                          : notifications;
                } catch (e) {
                  print('Error filtering notifications: $e');
                  return _buildErrorState(e);
                }

                if (filteredNotifications.isEmpty && _showUnreadOnly) {
                  return _buildNoUnreadState();
                }

                return _buildNotificationsList(filteredNotifications);
              },
            ),
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const Text(
        'Notifications',
        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 22),
      ),
      backgroundColor: Colors.white,
      foregroundColor: Colors.black87,
      elevation: 0,
      centerTitle: false,
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(
          height: 1,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.grey.shade200, Colors.transparent],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChips() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          FilterChip(
            label: Text(
              'All',
              style: TextStyle(
                color: !_showUnreadOnly ? Colors.white : Colors.grey[700],
                fontWeight: FontWeight.w500,
              ),
            ),
            selected: !_showUnreadOnly,
            onSelected: (selected) {
              if (mounted) {
                setState(() {
                  _showUnreadOnly = false;
                });
              }
            },
            selectedColor: Colors.green[600],
            backgroundColor: Colors.grey[200],
            checkmarkColor: Colors.white,
          ),
          const SizedBox(width: 8),
          FilterChip(
            label: Text(
              'Unread',
              style: TextStyle(
                color: _showUnreadOnly ? Colors.white : Colors.grey[700],
                fontWeight: FontWeight.w500,
              ),
            ),
            selected: _showUnreadOnly,
            onSelected: (selected) {
              if (mounted) {
                setState(() {
                  _showUnreadOnly = selected;
                });
              }
            },
            selectedColor: Colors.blue[600],
            backgroundColor: Colors.grey[200],
            checkmarkColor: Colors.white,
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationsList(List<QueryDocumentSnapshot> notifications) {
    return RefreshIndicator(
      onRefresh: () async {
        // Better refresh implementation
        if (mounted) {
          setState(() {});
        }
      },
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: notifications.length,
        itemBuilder: (context, index) {
          final notification = notifications[index];
          try {
            final data = notification.data() as Map<String, dynamic>?;
            if (data == null) {
              return const SizedBox.shrink(); // Skip null data
            }
            return _buildNotificationCard(notification, data);
          } catch (e) {
            print('Error building notification card: $e');
            return const SizedBox.shrink(); // Skip problematic items
          }
        },
      ),
    );
  }

  Widget _buildNotificationCard(
    QueryDocumentSnapshot notification,
    Map<String, dynamic> data,
  ) {
    final isRead = data['isRead'] ?? false;
    final title = data['title'] ?? 'No Title';
    final body = data['body'] ?? 'No Body';
    final type = data['type'] ?? 'general';

    // Safe timestamp handling
    DateTime? timestamp;
    try {
      final timestampData = data['timestamp'];
      if (timestampData is Timestamp) {
        timestamp = timestampData.toDate();
      }
    } catch (e) {
      print('Error parsing timestamp: $e');
      timestamp = null;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
        border:
            isRead ? null : Border.all(color: Colors.blue.shade200, width: 1),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => _handleNotificationTap(notification.id, isRead),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildNotificationIcon(type, isRead),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              title,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight:
                                    isRead ? FontWeight.w500 : FontWeight.w600,
                                color: Colors.grey[800],
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (!isRead)
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: Colors.blue,
                                shape: BoxShape.circle,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        body,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                          height: 1.4,
                        ),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (timestamp != null) ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(
                              Icons.access_time,
                              size: 14,
                              color: Colors.grey[500],
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _formatTimestamp(timestamp),
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[500],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                if (!isRead)
                  IconButton(
                    icon: const Icon(
                      Icons.mark_email_read_outlined,
                      color: Colors.blue,
                      size: 20,
                    ),
                    onPressed: () => _markAsRead(notification.id),
                    splashRadius: 20,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNotificationIcon(String type, bool isRead) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.blue.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(
        Icons.notifications_outlined,
        color: isRead ? Colors.grey.withOpacity(0.6) : Colors.blue,
        size: 20,
      ),
    );
  }

  Widget _buildLoadingState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text(
            'Loading notifications...',
            style: TextStyle(color: Colors.grey, fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.notifications_none_outlined,
              size: 64,
              color: Colors.grey[400],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'No notifications yet',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Colors.grey[700],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'You\'ll receive notifications about your farm here',
            style: TextStyle(fontSize: 16, color: Colors.grey[500]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildNoUnreadState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.green[50],
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.mark_email_read_outlined,
              size: 64,
              color: Colors.green[400],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'All caught up!',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Colors.grey[700],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'No unread notifications',
            style: TextStyle(fontSize: 16, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(Object? error) {
    String errorMessage = 'Error loading notifications';

    if (error != null) {
      final errorString = error.toString();
      if (errorString.contains('FAILED_PRECONDITION')) {
        errorMessage = 'Database connection issue. Please try again later.';
      } else if (errorString.contains('PERMISSION_DENIED')) {
        errorMessage = 'Permission denied. Please check your access rights.';
      } else if (errorString.contains('UNAVAILABLE')) {
        errorMessage = 'Service temporarily unavailable. Please try again.';
      } else if (errorString.contains('network')) {
        errorMessage = 'Network connection issue. Please check your internet.';
      }
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.red[50],
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.error_outline,
                size: 64,
                color: Colors.red[400],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Oops! Something went wrong',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              errorMessage,
              style: TextStyle(fontSize: 16, color: Colors.grey[500]),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                if (mounted) {
                  setState(() {});
                }
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleNotificationTap(
    String notificationId,
    bool isRead,
  ) async {
    if (!isRead) {
      await _markAsRead(notificationId);
    }
    // Add navigation to notification details if needed
  }

  Future<void> _markAsRead(String notificationId) async {
    try {
      await widget._notificationService.markNotificationAsRead(notificationId);
    } catch (e) {
      print('Error marking notification as read: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error marking notification as read: $e'),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        );
      }
    }
  }

  String _formatTimestamp(DateTime timestamp) {
    try {
      final now = DateTime.now();
      final difference = now.difference(timestamp);

      if (difference.inMinutes < 1) {
        return 'Just now';
      } else if (difference.inMinutes < 60) {
        return '${difference.inMinutes}m ago';
      } else if (difference.inHours < 24) {
        return '${difference.inHours}h ago';
      } else if (difference.inDays < 7) {
        return '${difference.inDays}d ago';
      } else {
        return '${timestamp.day}/${timestamp.month}/${timestamp.year}';
      }
    } catch (e) {
      print('Error formatting timestamp: $e');
      return 'Unknown';
    }
  }
}
