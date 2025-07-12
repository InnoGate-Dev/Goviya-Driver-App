import 'package:flutter/material.dart';
import 'package:goviya_driver/screens/pickup_detail_screen.dart';
import 'package:goviya_driver/util/userData.dart';
import '../firebase/firebaseUserData.dart';
import '../util/constants.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/pickup_card.dart';
import '../models/pickup_item_model.dart';

class PickupListScreen extends StatefulWidget {
  const PickupListScreen({super.key});

  @override
  State<PickupListScreen> createState() => _PickupListScreenState();
}

class _PickupListScreenState extends State<PickupListScreen> {
  String _selectedFilter = 'All';
  final List<String> _filters = ['All', 'Pending', 'On the way', 'Completed'];
  final _firebaseService = FirestoreUserService();
  bool _loading = true;
  List<PickupItem> _allItems = [];

  @override
  void initState() {
    super.initState();
    _loadPickupData();
  }

  Future<void> _loadPickupData() async {
    try {
      print("Fetching Allocated Pickups.......");

      // Await the getUserId() function since it returns a Future<String?>
      final userId = await getUserId();
      print("Getting allocation : ${userId}");
      Map<String, dynamic> userdata = await _firebaseService.GetUserDetailById(
        userId!,
      );
      print("User data : ${userdata}");
      // Check if userId is not null before proceeding
      print("User Id : ${userdata['id']}");
      if (userId != null) {
        final pickups = await GetAllocatedPickupsAsObjects(userdata['id']);
        setState(() {
          _allItems = pickups;
          _loading = false;
        });
        print("Allocations : ${pickups}");
        print("Item status : ${pickups[0].status}");
      } else {
        print("User ID is null");
        setState(() {
          _loading = false;
        });
      }
    } catch (e) {
      print("Error fetching pickups: $e");
      setState(() {
        _loading = false;
      });
    }
  }

  List<PickupItem> get _filteredItems {
    if (_selectedFilter == 'All') return _allItems;

    PickupStatus? filterStatus;
    switch (_selectedFilter) {
      case 'Pending':
        filterStatus = PickupStatus.pendingPickup;
        break;
      case 'On the Way':
        filterStatus = PickupStatus.ontheway;
        break;
      case 'Completed':
        filterStatus = PickupStatus.picked;
        break;
      case 'Error':
        filterStatus = PickupStatus.error;
        break;
    }

    return _allItems.where((item) => item.status == filterStatus).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Pickup List'),
      body: Column(
        children: [
          Container(
            height: 60,
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _filters.length,
              itemBuilder: (context, index) {
                final filter = _filters[index];
                final isSelected = filter == _selectedFilter;

                return Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: FilterChip(
                    label: Text(filter),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        _selectedFilter = filter;
                      });
                    },
                    backgroundColor: Colors.white,
                    selectedColor: AppConstants.primaryColor.withOpacity(0.2),
                    labelStyle: TextStyle(
                      color:
                          isSelected
                              ? AppConstants.primaryColor
                              : AppConstants.textSecondary,
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.normal,
                    ),
                    side: BorderSide(
                      color:
                          isSelected
                              ? AppConstants.primaryColor
                              : Colors.grey.shade300,
                    ),
                  ),
                );
              },
            ),
          ),
          Expanded(
            child:
                _loading
                    ? const Center(child: CircularProgressIndicator())
                    : _filteredItems.isEmpty
                    ? const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.inbox_outlined,
                            size: 64,
                            color: AppConstants.textSecondary,
                          ),
                          SizedBox(height: 16),
                          Text(
                            'No pickups found',
                            style: TextStyle(
                              fontSize: 18,
                              color: AppConstants.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    )
                    : ListView.builder(
                      padding: const EdgeInsets.only(top: 10),
                      itemCount: _filteredItems.length,
                      itemBuilder: (context, index) {
                        final item = _filteredItems[index];
                        return PickupCard(
                          item: item,
                          onTap: () async {
                            final updated = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder:
                                    (context) => PickupDetailScreen(item: item),
                              ),
                            );
                            if (updated == true) {
                              _loadPickupData(); // Re-fetch fresh data from Firestore
                            }
                          },
                        );
                      },
                    ),
          ),
        ],
      ),
    );
  }
}
