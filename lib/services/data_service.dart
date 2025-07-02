import '../models/user_model.dart';
import '../models/pickup_item_model.dart';

class DataService {
  static UserModel currentUser = UserModel(
    id: '1',
    name: 'John Doe',
    email: 'john.doe@logistics.com',
    phone: '+1 234 567 8900',
    plateNumber: "LC - 3435",
  );

  static List<PickupItem> pickupItems = [
    PickupItem(
      id: '1',
      title: 'Office Supplies Pickup',
      description: 'Pick up stationery and office equipment',
      address: '123 Business District, Downtown',
      latitude: 37.7749,
      longitude: -122.4194,
      scheduledTime: DateTime.now().add(const Duration(hours: 2)),
      status: PickupStatus.pending,
      contactPerson: 'Sarah Wilson',
      contactPhone: '+1 555 0123',
      priority: 2,
      items: ['Printer', 'Paper boxes', 'Office chairs'],
    ),
    PickupItem(
      id: '2',
      title: 'Medical Equipment',
      description: 'Urgent medical equipment delivery',
      address: '456 Health Center Ave, Medical District',
      latitude: 37.7849,
      longitude: -122.4094,
      scheduledTime: DateTime.now().add(const Duration(hours: 1)),
      status: PickupStatus.pending,
      contactPerson: 'Dr. Smith',
      contactPhone: '+1 555 0456',
      priority: 3,
      items: ['X-ray machine', 'Medical supplies'],
    ),
    PickupItem(
      id: '3',
      title: 'Electronics Pickup',
      description: 'Computer hardware and accessories',
      address: '789 Tech Park, Silicon Valley',
      latitude: 37.7649,
      longitude: -122.4294,
      scheduledTime: DateTime.now().add(const Duration(hours: 4)),
      status: PickupStatus.inProgress,
      contactPerson: 'Mike Johnson',
      contactPhone: '+1 555 0789',
      priority: 1,
      items: ['Laptops', 'Monitors', 'Keyboards'],
    ),
  ];

  static void updatePickupStatus(String id, PickupStatus status) {
    final index = pickupItems.indexWhere((item) => item.id == id);
    if (index != -1) {
      pickupItems[index] = pickupItems[index].copyWith(status: status);
    }
  }

  static void updateUser(UserModel user) {
    currentUser = user;
  }
}