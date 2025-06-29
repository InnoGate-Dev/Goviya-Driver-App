enum PickupStatus { pending, inProgress, completed, failed }

class PickupItem {
  final String id;
  final String title;
  final String description;
  final String address;
  final double latitude;
  final double longitude;
  final DateTime scheduledTime;
  final PickupStatus status;
  final String contactPerson;
  final String contactPhone;
  final int priority;
  final List<String> items;

  PickupItem({
    required this.id,
    required this.title,
    required this.description,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.scheduledTime,
    required this.status,
    required this.contactPerson,
    required this.contactPhone,
    this.priority = 1,
    this.items = const [],
  });

  PickupItem copyWith({
    PickupStatus? status,
  }) {
    return PickupItem(
      id: id,
      title: title,
      description: description,
      address: address,
      latitude: latitude,
      longitude: longitude,
      scheduledTime: scheduledTime,
      status: status ?? this.status,
      contactPerson: contactPerson,
      contactPhone: contactPhone,
      priority: priority,
      items: items,
    );
  }
}