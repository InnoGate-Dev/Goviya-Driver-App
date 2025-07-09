import 'package:cloud_firestore/cloud_firestore.dart';

enum PickupStatus {
  pendingPickup,
  inProgress,
  completed,
  failed,
  driverAllocated
}

class ProductItem {
  final String productName;
  final int amount;
  final double price;
  final double productTotal;

  ProductItem({
    required this.productName,
    required this.amount,
    required this.price,
    required this.productTotal,
  });

  factory ProductItem.fromMap(Map<String, dynamic> map) {
    return ProductItem(
      productName: map['productName'] ?? '',
      amount: map['amount'] ?? 0,
      price: (map['price'] ?? 0).toDouble(),
      productTotal: (map['productTotal'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'productName': productName,
      'amount': amount,
      'price': price,
      'productTotal': productTotal,
    };
  }
}

class PickupLocation {
  final String address;
  final bool isDefault;
  final String type;

  PickupLocation({
    required this.address,
    required this.isDefault,
    required this.type,
  });

  factory PickupLocation.fromMap(Map<String, dynamic> map) {
    return PickupLocation(
      address: map['default_pickup_address'] ?? '',
      isDefault: map['isDefault'] ?? false,
      type: map['type'] ?? 'address',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'default_pickup_address': address,
      'isDefault': isDefault,
      'type': type,
    };
  }
}

class PickupItem {
  // Allocation data
  final String allocationId;
  final String driverId;
  final String notificationId;
  final String allocationStatus;

  // Notification data
  final DateTime? approvedAt;
  final DateTime? createdAt;
  final String farmerId;
  final bool isActive;
  final bool isComplete;
  final String notes;
  final PickupLocation? pickupLocation;
  final double price;
  final List<ProductItem> products;
  final String referenceNumber;
  final String notificationStatus;
  final double totalPrice;


  // Farmer data
  final String farmerName;
  final String farmerAddress;
  final String farmerContactNumber;
  final String farmerEmail;
  final String farmerDistrict;
  final String farmerProvince;
  final String farmerNic;
  final String farmerDob;
  final String farmerAuthProvider;
  final bool farmerIsActive;
  final String farmerUid;
  final DateTime? farmerCreatedAt;
  final DateTime? farmerUpdatedAt;

  PickupItem({
    required this.allocationId,
    required this.driverId,
    required this.notificationId,
    required this.allocationStatus,
    this.approvedAt,
    this.createdAt,
    required this.farmerId,
    this.isActive = true,
    this.isComplete = false,
    this.notes = '',
    this.pickupLocation,
    required this.price,
    this.products = const [],
    required this.referenceNumber,
    required this.notificationStatus,
    required this.totalPrice,
    required this.farmerName,
    required this.farmerAddress,
    required this.farmerContactNumber,
    required this.farmerEmail,
    required this.farmerDistrict,
    required this.farmerProvince,
    required this.farmerNic,
    required this.farmerDob,
    this.farmerAuthProvider = 'email',
    this.farmerIsActive = true,
    required this.farmerUid,
    this.farmerCreatedAt,
    this.farmerUpdatedAt,
  });

  // Factory constructor to create from the enriched data
  factory PickupItem.fromEnrichedData(Map<String, dynamic> data) {
    final allocation = data['allocation'] ?? {};
    final notification = data['notification'] ?? {};
    final farmer = data['farmer'] ?? {};

    // Parse products
    List<ProductItem> productList = [];
    if (notification['products'] != null) {
      for (var product in notification['products']) {
        productList.add(ProductItem.fromMap(product));
      }
    }

    // Parse pickup location
    PickupLocation? location;
    if (notification['pickup_location'] != null) {
      location = PickupLocation.fromMap(notification['pickup_location']);
    }

    return PickupItem(
      // Allocation data
      allocationId: allocation['id'] ?? '',
      driverId: allocation['driverId'] ?? '',
      notificationId: allocation['notificationId'] ?? '',
      allocationStatus: allocation['status'] ?? '',

      // Notification data
      approvedAt: notification['approvedAt']?.toDate(),
      createdAt: notification['created_at']?.toDate(),
      farmerId: notification['farmer_id'] ?? '',
      isActive: notification['isActive'] ?? true,
      isComplete: notification['isComplete'] ?? false,
      notes: notification['notes'] ?? '',
      pickupLocation: location,
      price: (notification['price'] ?? 0).toDouble(),
      products: productList,
      referenceNumber: notification['referenceNumber'] ?? '',
      notificationStatus: notification['status'] ?? '',
      totalPrice: (notification['totalPrice'] ?? 0).toDouble(),

      // Farmer data
      farmerName: farmer['name'] ?? '',
      farmerAddress: farmer['address'] ?? '',
      farmerContactNumber: farmer['contact_number'] ?? '',
      farmerEmail: farmer['email'] ?? '',
      farmerDistrict: farmer['district'] ?? '',
      farmerProvince: farmer['province'] ?? '',
      farmerNic: farmer['nic'] ?? '',
      farmerDob: farmer['dob'] ?? '',
      farmerAuthProvider: farmer['auth_provider'] ?? 'email',
      farmerIsActive: farmer['is_active'] ?? true,
      farmerUid: farmer['uid'] ?? '',
      farmerCreatedAt: farmer['created_at']?.toDate(),
      farmerUpdatedAt: farmer['updated_at']?.toDate(),
    );
  }

  // Factory constructor for flattened data structure
  factory PickupItem.fromFlattenedData(Map<String, dynamic> data) {
    // Parse products
    List<ProductItem> productList = [];
    if (data['notification_products'] != null) {
      for (var product in data['notification_products']) {
        productList.add(ProductItem.fromMap(product));
      }
    }

    // Parse pickup location
    PickupLocation? location;
    if (data['notification_pickup_location'] != null) {
      location = PickupLocation.fromMap(data['notification_pickup_location']);
    }

    return PickupItem(
      // Allocation data
      allocationId: data['allocation_id'] ?? '',
      driverId: data['allocation_driverId'] ?? '',
      notificationId: data['allocation_notificationId'] ?? '',
      allocationStatus: data['allocation_status'] ?? '',

      // Notification data
      approvedAt: data['notification_approvedAt']?.toDate(),
      createdAt: data['notification_created_at']?.toDate(),
      farmerId: data['notification_farmer_id'] ?? '',
      isActive: data['notification_isActive'] ?? true,
      isComplete: data['notification_isComplete'] ?? false,
      notes: data['notification_notes'] ?? '',
      pickupLocation: location,
      price: (data['notification_price'] ?? 0).toDouble(),
      products: productList,
      referenceNumber: data['notification_referenceNumber'] ?? '',
      notificationStatus: data['notification_status'] ?? '',
      totalPrice: (data['notification_totalPrice'] ?? 0).toDouble(),

      // Farmer data
      farmerName: data['farmer_name'] ?? '',
      farmerAddress: data['farmer_address'] ?? '',
      farmerContactNumber: data['farmer_contact_number'] ?? '',
      farmerEmail: data['farmer_email'] ?? '',
      farmerDistrict: data['farmer_district'] ?? '',
      farmerProvince: data['farmer_province'] ?? '',
      farmerNic: data['farmer_nic'] ?? '',
      farmerDob: data['farmer_dob'] ?? '',
      farmerAuthProvider: data['farmer_auth_provider'] ?? 'email',
      farmerIsActive: data['farmer_is_active'] ?? true,
      farmerUid: data['farmer_uid'] ?? '',
      farmerCreatedAt: data['farmer_created_at']?.toDate(),
      farmerUpdatedAt: data['farmer_updated_at']?.toDate(),
    );
  }

  // Helper methods for easy access
  String get title => 'Pickup from ${farmerName}';
  String get description => 'Reference: $referenceNumber';
  String get address => pickupLocation?.address ?? farmerAddress;
  String get contactPerson => farmerName;
  String get contactPhone => farmerContactNumber;
  DateTime get scheduledTime => approvedAt ?? createdAt ?? DateTime.now();

  PickupStatus get status {
    switch (allocationStatus.toLowerCase()) {
      case 'pending pickup':
        return PickupStatus.pendingPickup;
      case 'in progress':
        return PickupStatus.inProgress;
      case 'completed':
        return PickupStatus.completed;
      case 'failed':
        return PickupStatus.failed;
      case 'driver allocated':
        return PickupStatus.driverAllocated;
      default:
        return PickupStatus.pendingPickup;
    }
  }

  int get priority => isActive ? 1 : 2;

  List<String> get items => products.map((p) => '${p.productName} (${p.amount})').toList();

  // CopyWith method
  PickupItem copyWith({
    String? allocationStatus,
    String? notificationStatus,
    bool? isComplete,
    String? notes,
  }) {
    return PickupItem(
      allocationId: allocationId,
      driverId: driverId,
      notificationId: notificationId,
      allocationStatus: allocationStatus ?? this.allocationStatus,
      approvedAt: approvedAt,
      createdAt: createdAt,
      farmerId: farmerId,
      isActive: isActive,
      isComplete: isComplete ?? this.isComplete,
      notes: notes ?? this.notes,
      pickupLocation: pickupLocation,
      price: price,
      products: products,
      referenceNumber: referenceNumber,
      notificationStatus: notificationStatus ?? this.notificationStatus,
      totalPrice: totalPrice,
      farmerName: farmerName,
      farmerAddress: farmerAddress,
      farmerContactNumber: farmerContactNumber,
      farmerEmail: farmerEmail,
      farmerDistrict: farmerDistrict,
      farmerProvince: farmerProvince,
      farmerNic: farmerNic,
      farmerDob: farmerDob,
      farmerAuthProvider: farmerAuthProvider,
      farmerIsActive: farmerIsActive,
      farmerUid: farmerUid,
      farmerCreatedAt: farmerCreatedAt,
      farmerUpdatedAt: farmerUpdatedAt,
    );
  }

  // Convert to map for database operations
  Map<String, dynamic> toMap() {
    return {
      'allocation_id': allocationId,
      'driverId': driverId,
      'notificationId': notificationId,
      'allocation_status': allocationStatus,
      'approvedAt': approvedAt,
      'created_at': createdAt,
      'farmer_id': farmerId,
      'isActive': isActive,
      'isComplete': isComplete,
      'notes': notes,
      'pickup_location': pickupLocation?.toMap(),
      'price': price,
      'products': products.map((p) => p.toMap()).toList(),
      'referenceNumber': referenceNumber,
      'notification_status': notificationStatus,
      'totalPrice': totalPrice,
      'farmer_name': farmerName,
      'farmer_address': farmerAddress,
      'farmer_contact_number': farmerContactNumber,
      'farmer_email': farmerEmail,
      'farmer_district': farmerDistrict,
      'farmer_province': farmerProvince,
      'farmer_nic': farmerNic,
      'farmer_dob': farmerDob,
      'farmer_auth_provider': farmerAuthProvider,
      'farmer_is_active': farmerIsActive,
      'farmer_uid': farmerUid,
      'farmer_created_at': farmerCreatedAt,
      'farmer_updated_at': farmerUpdatedAt,
    };
  }
}

final FirebaseFirestore _db = FirebaseFirestore.instance;

// Updated function to return PickupItem objects
Future<List<PickupItem>> GetAllocatedPickupsAsObjects(String userId) async {
  try {
    print("Function called to get Allocation");
    print("Getting allocation for ${userId}");
    // Get driver allocations
    QuerySnapshot querySnapshot = await _db
        .collection('driver_allocation')
        .where("driverId", isEqualTo: userId)
        .get();
    print(querySnapshot);
    List<PickupItem> pickupItems = [];

    // Process each allocation document
    for (QueryDocumentSnapshot doc in querySnapshot.docs) {
      Map<String, dynamic> allocation = doc.data() as Map<String, dynamic>;
      allocation['id'] = doc.id;

      try {
        // Get notification details
        String notificationId = allocation['notificationId'];
        DocumentSnapshot notificationDoc = await _db
            .collection('harvest_notification')
            .doc(notificationId)
            .get();

        if (notificationDoc.exists) {
          Map<String, dynamic> notificationData = notificationDoc.data() as Map<String, dynamic>;

          // Get farmer details
          String farmerId = notificationData['farmer_id'];
          DocumentSnapshot farmerDoc = await _db
              .collection('user_data')
              .doc(farmerId)
              .get();

          Map<String, dynamic> farmerData = {};
          if (farmerDoc.exists) {
            farmerData = farmerDoc.data() as Map<String, dynamic>;
          }

          // Create enriched data structure
          Map<String, dynamic> enrichedData = {
            'allocation': allocation,
            'notification': notificationData,
            'farmer': farmerData,
          };

          // Convert to PickupItem object
          PickupItem pickupItem = PickupItem.fromEnrichedData(enrichedData);
          pickupItems.add(pickupItem);
        }
      } catch (e) {
        print('Error processing allocation ${doc.id}: $e');
      }
    }

    return pickupItems;
  } catch (err) {
    print('Error fetching allocated pickups: $err');
    throw err;
  }
}