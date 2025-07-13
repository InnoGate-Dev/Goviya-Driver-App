import 'package:flutter/material.dart';
import '../models/pickup_item_model.dart';
import '../util/constants.dart';

class PickupCard extends StatelessWidget {
  final PickupItem item;
  final VoidCallback onTap;

  const PickupCard({super.key, required this.item, required this.onTap});

  Color _getStatusColor() {
    switch (item.status) {
      case PickupStatus.pendingPickup:
        return AppConstants.warningColor;
      case PickupStatus.ontheway:
        return AppConstants.infoColor;
      case PickupStatus.completed:
        return AppConstants.successColor;
      case PickupStatus.picked:
        return AppConstants.successColor;
      case PickupStatus.error:
        return AppConstants.errorColor;
    }
  }

  String _getStatusText() {
    switch (item.status) {
      case PickupStatus.pendingPickup:
        return 'Pending Pickup';
      case PickupStatus.ontheway:
        return 'On the Way';
      case PickupStatus.completed:
        return 'Completed';
      case PickupStatus.picked:
        return 'Picked';
      case PickupStatus.error:
        return 'Error';
    }
  }

  IconData _getStatusIcon() {
    switch (item.status) {
      case PickupStatus.pendingPickup:
        return Icons.schedule_rounded;
      case PickupStatus.ontheway:
        return Icons.local_shipping_rounded;
      case PickupStatus.completed:
        return Icons.check_circle_rounded;
      case PickupStatus.picked:
        return Icons.check_circle_rounded;
      case PickupStatus.error:
        return Icons.error_rounded;
    }
  }

  String _getPriorityText() {
    switch (item.priority) {
      case 1:
        return 'ACTIVE';
      case 2:
        return 'INACTIVE';
      default:
        return 'NORMAL';
    }
  }

  Color _getPriorityColor() {
    switch (item.priority) {
      case 1:
        return AppConstants.successColor;
      case 2:
        return AppConstants.textSecondary;
      default:
        return AppConstants.textSecondary;
    }
  }

  String _getFormattedTime() {
    final hour = item.scheduledTime.hour;
    final minute = item.scheduledTime.minute;
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    return '${displayHour}:${minute.toString().padLeft(2, '0')} $period';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: AppConstants.defaultPadding,
        vertical: 8,
      ),
      child: Card(
        elevation: AppConstants.cardElevation,
        shadowColor: _getStatusColor().withOpacity(0.15),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.borderRadius),
        ),
        color: AppConstants.cardColor,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppConstants.borderRadius),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppConstants.borderRadius),
              border: Border(
                left: BorderSide(color: _getStatusColor(), width: 4),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header with title and status
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.title,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: AppConstants.textPrimary,
                                letterSpacing: -0.2,
                                height: 1.2,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 6),
                            // Text(
                            //   item.description,
                            //   style: TextStyle(
                            //     color: AppConstants.textSecondary.withOpacity(0.9),
                            //     fontSize: 14,
                            //     height: 1.4,
                            //     letterSpacing: 0.1,
                            //   ),
                            //   maxLines: 2,
                            //   overflow: TextOverflow.ellipsis,
                            // ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      // Status badge with icon
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: _getStatusColor().withOpacity(0.12),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: _getStatusColor().withOpacity(0.2),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _getStatusIcon(),
                              size: 16,
                              color: _getStatusColor(),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              _getStatusText(),
                              style: TextStyle(
                                color: _getStatusColor(),
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.2,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 18),

                  // Divider
                  Container(
                    height: 1,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          AppConstants.textSecondary.withOpacity(0.1),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 18),

                  // Location and time info
                  Row(
                    children: [
                      // Location section
                      Expanded(
                        flex: 2,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppConstants.primaryColor.withOpacity(
                                  0.1,
                                ),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: AppConstants.primaryColor.withOpacity(
                                    0.2,
                                  ),
                                  width: 1,
                                ),
                              ),
                              child: Icon(
                                Icons.location_on_rounded,
                                size: 18,
                                color: AppConstants.primaryColor,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'LOCATION',
                                    style: TextStyle(
                                      color: AppConstants.textSecondary
                                          .withOpacity(0.7),
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 0.8,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    item.address,
                                    style: const TextStyle(
                                      color: AppConstants.textPrimary,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      height: 1.3,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(width: 20),

                      // Time section
                      Expanded(
                        flex: 1,
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppConstants.infoColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: AppConstants.infoColor.withOpacity(
                                    0.2,
                                  ),
                                  width: 1,
                                ),
                              ),
                              child: Icon(
                                Icons.access_time_rounded,
                                size: 18,
                                color: AppConstants.infoColor,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'TIME',
                                    style: TextStyle(
                                      color: AppConstants.textSecondary
                                          .withOpacity(0.7),
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 0.8,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _getFormattedTime(),
                                    style: const TextStyle(
                                      color: AppConstants.textPrimary,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 0.2,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  // Priority badge
                  if (item.priority == 1) ...[
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: _getPriorityColor(),
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: _getPriorityColor().withOpacity(0.3),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.priority_high_rounded,
                                size: 14,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                _getPriorityText(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
