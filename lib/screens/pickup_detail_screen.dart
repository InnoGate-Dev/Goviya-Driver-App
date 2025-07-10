import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/pickup_item_model.dart';
import 'package:url_launcher/url_launcher.dart';

class PickupDetailScreen extends StatefulWidget {
  final PickupItem item;

  const PickupDetailScreen({super.key, required this.item});

  @override
  State<PickupDetailScreen> createState() => _PickupDetailScreenState();
}

class _PickupDetailScreenState extends State<PickupDetailScreen>
    with TickerProviderStateMixin {
  late PickupItem _item;
  late AnimationController _statusAnimationController;
  late Animation<double> _statusAnimation;
  bool _isUpdatingStatus = false;

  @override
  void initState() {
    super.initState();
    _item = widget.item;
    print("Allocation ID: ${_item.allocationId}");
    print("Notification ID: ${_item.notificationId}");
    _statusAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _statusAnimation = CurvedAnimation(
      parent: _statusAnimationController,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _statusAnimationController.dispose();
    super.dispose();
  }

  Future<void> _updateStatus(PickupStatus status) async {
    if (_isUpdatingStatus) return;

    setState(() {
      _isUpdatingStatus = true;
    });

    try {
      // Update the allocation status in the database
      String allocationStatus = _getStatusText(status);

      // You'll need to implement this in your DataService
      // DataService.updateAllocationStatus(_item.allocationId, allocationStatus);

      setState(() {
        _item = _item.copyWith(allocationStatus: allocationStatus);
        _isUpdatingStatus = false;
      });

      _statusAnimationController.forward().then((_) {
        _statusAnimationController.reverse();
      });

      HapticFeedback.lightImpact();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(_getStatusIcon(status), color: Colors.white, size: 20),
                const SizedBox(width: 12),
                Text(
                  'Status updated to ${_getStatusText(status).toLowerCase()}',
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
              ],
            ),
            backgroundColor: _getStatusColor(status),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            margin: const EdgeInsets.all(16),
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isUpdatingStatus = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.error_outline, color: Colors.white, size: 20),
                SizedBox(width: 12),
                Text('Failed to update status. Please try again.'),
              ],
            ),
            backgroundColor: Colors.red.shade400,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            margin: const EdgeInsets.all(16),
          ),
        );
      }
    }
  }

  Color _getStatusColor(PickupStatus status) {
    switch (status) {
      case PickupStatus.pendingPickup:
        return Colors.amber.shade600;
      case PickupStatus.Ontheway:
        return Colors.purple.shade600;
      case PickupStatus.completed:
        return Colors.green.shade600;
    }
  }

  IconData _getStatusIcon(PickupStatus status) {
    switch (status) {
      case PickupStatus.pendingPickup:
        return Icons.schedule;
      case PickupStatus.Ontheway:
        return Icons.local_shipping;
      case PickupStatus.completed:
        return Icons.check_circle;
    }
  }

  String _getStatusText(PickupStatus status) {
    switch (status) {
      case PickupStatus.pendingPickup:
        return 'Pending Pickup';
      case PickupStatus.Ontheway:
        return 'On the Way';
      case PickupStatus.completed:
        return 'Completed';
    }
  }

  // String _formatDateTime(DateTime dateTime) {
  //   final months = [
  //     'Jan',
  //     'Feb',
  //     'Mar',
  //     'Apr',
  //     'May',
  //     'Jun',
  //     'Jul',
  //     'Aug',
  //     'Sep',
  //     'Oct',
  //     'Nov',
  //     'Dec',
  //   ];

  //   final day = dateTime.day;
  //   final month = months[dateTime.month - 1];
  //   final year = dateTime.year;
  //   final hour = dateTime.hour;
  //   final minute = dateTime.minute.toString().padLeft(2, '0');
  //   final period = hour >= 12 ? 'PM' : 'AM';
  //   final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);

  //   return '$day $month $year at $displayHour:$minute $period';
  // }

  double _getProgressValue() {
    switch (_item.status) {
      case PickupStatus.pendingPickup:
        return 0.2;
      case PickupStatus.Ontheway:
        return 0.4;
      case PickupStatus.completed:
        return 1.0;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text(
          'Pickup Details',
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 18),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Status Progress Header
            Container(
              width: double.infinity,
              color: Colors.white,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
                    child: Row(
                      children: [
                        AnimatedBuilder(
                          animation: _statusAnimation,
                          builder: (context, child) {
                            return Transform.scale(
                              scale: 1.0 + (_statusAnimation.value * 0.1),
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: _getStatusColor(
                                    _item.status,
                                  ).withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Icon(
                                  _getStatusIcon(_item.status),
                                  color: _getStatusColor(_item.status),
                                  size: 24,
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _getStatusText(_item.status),
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  color: _getStatusColor(_item.status),
                                ),
                              ),
                              // const SizedBox(height: 4),
                              // Text(
                              //   'Ref: ${_item.referenceNumber}',
                              //   style: TextStyle(
                              //     fontSize: 14,
                              //     color: Colors.grey.shade600,
                              //   ),
                              // ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: _getProgressValue(),
                        backgroundColor: Colors.grey.shade200,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          _getStatusColor(_item.status),
                        ),
                        minHeight: 6,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Main Content
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  // Title Card
                  _buildCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _item.title,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 8),
                        // Text(
                        //   _item.description,
                        //   style: TextStyle(
                        //     fontSize: 16,
                        //     color: Colors.grey.shade700,
                        //     height: 1.4,
                        //   ),
                        // ),
                        if (_item.notes.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.amber.shade50,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: Colors.amber.shade200,
                                width: 1,
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.note_alt_outlined,
                                  size: 18,
                                  color: Colors.amber.shade700,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    _item.notes,
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.amber.shade700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Farmer Information Card
                  _buildCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const _SectionHeader(
                          icon: Icons.person,
                          title: 'Farmer Information',
                        ),
                        const SizedBox(height: 20),
                        _buildDetailRow(
                          icon: Icons.person_outline,
                          label: 'Farmer Name',
                          value: _item.farmerName,
                          showDivider: true,
                        ),
                        _buildDetailRow(
                          icon: Icons.phone_outlined,
                          label: 'Contact Number',
                          value: _item.farmerContactNumber,
                          showDivider: true,
                        ),
                        _buildDetailRow(
                          icon: Icons.email_outlined,
                          label: 'Email',
                          value: _item.farmerEmail,
                          showDivider: true,
                        ),
                        _buildDetailRow(
                          icon: Icons.location_city_outlined,
                          label: 'District',
                          value: _item.farmerDistrict,
                          showDivider: true,
                        ),
                        _buildDetailRow(
                          icon: Icons.map_outlined,
                          label: 'Province',
                          value: _item.farmerProvince,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Pickup Location Card
                  _buildCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const _SectionHeader(
                          icon: Icons.location_on,
                          title: 'Pickup Location',
                        ),
                        const SizedBox(height: 20),
                        _buildDetailRow(
                          icon: Icons.place,
                          label: 'Pickup Address',
                          value: _item.address,
                          showDivider: true,
                        ),
                        // if (_item.pickupLocation != null) ...[
                        //   _buildDetailRow(
                        //     icon: Icons.home_outlined,
                        //     label: 'Location Type',
                        //     value: _item.pickupLocation!.type.toUpperCase(),
                        //     showDivider: true,
                        //   ),
                        //   if (_item.pickupLocation!.isDefault)
                        //     _buildDetailRow(
                        //       icon: Icons.star_outline,
                        //       label: 'Default Location',
                        //       value: 'Yes',
                        //       showDivider: true,
                        //     ),
                        // ],
                        // _buildDetailRow(
                        //   icon: Icons.schedule,
                        //   label: 'Scheduled Time',
                        //   value: _formatDateTime(_item.scheduledTime),
                        //   showDivider: true,
                        // ),
                        // if (_item.createdAt != null)
                        //   _buildDetailRow(
                        //     icon: Icons.access_time,
                        //     label: 'Request Created',
                        //     value: _formatDateTime(_item.createdAt!),
                        //   ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Products Card
                  if (_item.products.isNotEmpty)
                    _buildCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _SectionHeader(
                            icon: Icons.inventory_2_outlined,
                            title: 'Products to Pickup',
                            subtitle: '${_item.products.length} items',
                          ),
                          const SizedBox(height: 20),
                          ..._item.products.asMap().entries.map((entry) {
                            final index = entry.key;
                            final product = entry.value;
                            return Padding(
                              padding: EdgeInsets.only(
                                bottom:
                                    index < _item.products.length - 1 ? 16 : 0,
                              ),
                              child: Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade50,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: Colors.grey.shade200,
                                    width: 1,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 24,
                                      height: 24,
                                      decoration: BoxDecoration(
                                        color: Colors.blue.shade100,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Center(
                                        child: Text(
                                          '${index + 1}',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.blue.shade600,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            product.productName,
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.black87,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            'Quantity: ${product.amount}',
                                            style: TextStyle(
                                              fontSize: 14,
                                              color: Colors.grey.shade600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }),

                          // Total Price Section
                          const SizedBox(height: 20),
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.green.shade50,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: Colors.green.shade200,
                                width: 1,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.account_balance_wallet_outlined,
                                      color: Colors.green.shade600,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Total Value',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.green.shade700,
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  'Rs. ${_item.totalPrice.toStringAsFixed(2)}',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green.shade700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                  const SizedBox(height: 24),

                  // Action Buttons
                  if (_item.status != PickupStatus.completed) ...[
                    // Primary Action Button
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed:
                            _isUpdatingStatus
                                ? null
                                : (_item.status == PickupStatus.pendingPickup
                                    ? () => _updateStatus(PickupStatus.Ontheway)
                                    : (_item.status == PickupStatus.Ontheway
                                        ? () => _updateStatus(
                                          PickupStatus.completed,
                                        )
                                        : null)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              _item.status == PickupStatus.pendingPickup
                                  ? Colors.blue.shade600
                                  : Colors.green.shade600,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child:
                            _isUpdatingStatus
                                ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white,
                                    ),
                                  ),
                                )
                                : Text(
                                  _item.status == PickupStatus.pendingPickup
                                      ? 'Start Pickup'
                                      : 'Mark as Completed',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Secondary Actions
                    Row(
                      children: [
                        // Expanded(
                        //   child: SizedBox(
                        //     height: 48,
                        //     child: OutlinedButton.icon(
                        //       onPressed: () {
                        //         HapticFeedback.lightImpact();
                        //         ScaffoldMessenger.of(context).showSnackBar(
                        //           SnackBar(
                        //             content: const Row(
                        //               children: [
                        //                 Icon(
                        //                   Icons.navigation,
                        //                   color: Colors.white,
                        //                   size: 20,
                        //                 ),
                        //                 SizedBox(width: 12),
                        //                 Text('Opening navigation...'),
                        //               ],
                        //             ),
                        //             backgroundColor: Colors.blue.shade600,
                        //             behavior: SnackBarBehavior.floating,
                        //             shape: RoundedRectangleBorder(
                        //               borderRadius: BorderRadius.circular(12),
                        //             ),
                        //             margin: const EdgeInsets.all(16),
                        //           ),
                        //         );
                        //       },
                        //       icon: const Icon(Icons.navigation, size: 18),
                        //       label: const Text('Navigate'),
                        //       style: OutlinedButton.styleFrom(
                        //         foregroundColor: Colors.blue.shade600,
                        //         side: BorderSide(color: Colors.blue.shade600),
                        //         shape: RoundedRectangleBorder(
                        //           borderRadius: BorderRadius.circular(12),
                        //         ),
                        //       ),
                        //     ),
                        //   ),
                        //),
                        //const SizedBox(width: 12),
                        Expanded(
                          child: SizedBox(
                            height: 48,
                            child: OutlinedButton.icon(
                              onPressed: () async {
                                HapticFeedback.lightImpact();

                                // Show confirmation dialog
                                bool? shouldCall = await showDialog<bool>(
                                  context: context,
                                  builder: (BuildContext context) {
                                    return AlertDialog(
                                      title: const Text('Make Phone Call'),
                                      content: const Text(
                                        'Do you want to make a phone call?',
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed:
                                              () => Navigator.of(
                                                context,
                                              ).pop(false),
                                          child: const Text('Cancel'),
                                        ),
                                        TextButton(
                                          onPressed:
                                              () => Navigator.of(
                                                context,
                                              ).pop(true),
                                          child: const Text('Call'),
                                        ),
                                      ],
                                    );
                                  },
                                );

                                if (shouldCall == true) {
                                  // Make phone call using farmer contact number
                                  final String phoneNumber =
                                      _item.farmerContactNumber;

                                  if (phoneNumber.isNotEmpty) {
                                    final Uri phoneUri = Uri(
                                      scheme: 'tel',
                                      path: phoneNumber,
                                    );

                                    try {
                                      if (await canLaunchUrl(phoneUri)) {
                                        await launchUrl(phoneUri);
                                      } else {
                                        // Show error if phone app cannot be launched
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              'Unable to make phone call',
                                            ),
                                            backgroundColor: Colors.red,
                                          ),
                                        );
                                      }
                                    } catch (e) {
                                      // Handle any errors
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            'Error making phone call: $e',
                                          ),
                                          backgroundColor: Colors.red,
                                        ),
                                      );
                                    }
                                  } else {
                                    // Show error if phone number is empty
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Phone number not available',
                                        ),
                                        backgroundColor: Colors.orange,
                                      ),
                                    );
                                  }
                                }
                              },
                              icon: const Icon(Icons.phone, size: 18),
                              label: const Text('Call'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.green.shade600,
                                side: BorderSide(color: Colors.green.shade600),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],

                  const SizedBox(height: 32),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
    bool isClickable = false,
    VoidCallback? onTap,
    bool showDivider = false,
  }) {
    Widget content = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 20, color: Colors.grey.shade600),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: TextStyle(
                  fontSize: 16,
                  color: isClickable ? Colors.blue.shade600 : Colors.black87,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        if (isClickable)
          Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey.shade400),
      ],
    );

    Widget result =
        isClickable
            ? InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: content,
              ),
            )
            : content;

    return Column(
      children: [
        result,
        if (showDivider) ...[
          const SizedBox(height: 20),
          Divider(color: Colors.grey.shade200, thickness: 1, height: 1),
          const SizedBox(height: 20),
        ],
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;

  const _SectionHeader({
    required this.icon,
    required this.title,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.blue.shade50,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, size: 22, color: Colors.blue.shade600),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(
                  subtitle!,
                  style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
