import 'package:flutter/material.dart';
import 'package:goviya_driver/screens/pickup_detail_screen.dart';
import '../util/constants.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/pickup_card.dart';
import '../services/data_service.dart';
import '../models/pickup_item_model.dart';


class PickupListScreen extends StatefulWidget {
  const PickupListScreen({super.key});

  @override
  State<PickupListScreen> createState() => _PickupListScreenState();
}

class _PickupListScreenState extends State<PickupListScreen> {
  String _selectedFilter = 'All';
  final List<String> _filters = ['All', 'Pending', 'In Progress', 'Completed'];

  List<PickupItem> get _filteredItems {
    if (_selectedFilter == 'All') return DataService.pickupItems;

    PickupStatus status;
    switch (_selectedFilter) {
      case 'Pending':
        status = PickupStatus.pending;
        break;
      case 'In Progress':
        status = PickupStatus.inProgress;
        break;
      case 'Completed':
        status = PickupStatus.completed;
        break;
      default:
        return DataService.pickupItems;
    }

    return DataService.pickupItems.where((item) => item.status == status).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      //backgroundColor: AppConstants.backgroundColor,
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
                      color: isSelected ? AppConstants.primaryColor : AppConstants.textSecondary,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                    ),
                    side: BorderSide(
                      color: isSelected ? AppConstants.primaryColor : Colors.grey.shade300,
                    ),
                  ),
                );
              },
            ),
          ),
          Expanded(
            child: _filteredItems.isEmpty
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
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PickupDetailScreen(item: item),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}