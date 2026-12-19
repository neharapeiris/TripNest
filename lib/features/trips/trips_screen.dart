import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/services/storage_service.dart';

class TripsScreen extends StatefulWidget {
  const TripsScreen({super.key});

  @override
  State<TripsScreen> createState() => _TripsScreenState();
}

class _TripsScreenState extends State<TripsScreen> {
  final List<Map<String, dynamic>> trips = [];
  bool _loadingTrips = true;

  @override
  void initState() {
    super.initState();
    _loadTrips();
  }

  Future<void> _loadTrips() async {
    final savedTrips = await StorageService.loadCollection(
      StorageService.trips,
    );
    if (!mounted) return;
    setState(() {
      trips
        ..clear()
        ..addAll(savedTrips);
      _loadingTrips = false;
    });
  }

  Future<void> _saveTrips() =>
      StorageService.saveCollection(StorageService.trips, trips);

  final List<String> popularDestinations = [
    'Bali, Indonesia',
    'Tokyo, Japan',
    'Paris, France',
    'Maldives',
    'Ella, Sri Lanka',
    'Swiss Alps, Switzerland',
    'Other',
  ];

  void _showAddTripDialog({Map<String, dynamic>? tripToEdit, int? editIndex}) {
    final titleController = TextEditingController(
      text: tripToEdit?['title'] as String?,
    );
    final destinationController = TextEditingController(
      text: tripToEdit?['destination'] as String?,
    );
    final notesController = TextEditingController(
      text: tripToEdit?['notes'] as String? ?? '',
    );

    DateTime? startDate = tripToEdit?['startDate'] as DateTime?;
    DateTime? endDate = tripToEdit?['endDate'] as DateTime?;
    int travellers = tripToEdit?['travellers'] as int? ?? 1;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            Future<void> selectDate(bool isStart) async {
              final selected = await showDatePicker(
                context: dialogContext,
                initialDate: isStart
                    ? (startDate ?? DateTime.now())
                    : (endDate ?? startDate ?? DateTime.now()),
                firstDate: isStart
                    ? (tripToEdit == null ? DateTime.now() : DateTime(2000))
                    : (startDate ??
                          (tripToEdit == null
                              ? DateTime.now()
                              : DateTime(2000))),
                lastDate: DateTime(2035),
              );

              if (selected != null) {
                setDialogState(() {
                  if (isStart) {
                    startDate = selected;
                    if (endDate != null && endDate!.isBefore(selected)) {
                      endDate = null;
                    }
                  } else {
                    endDate = selected;
                  }
                });
              }
            }

            return AlertDialog(
              title: Text(tripToEdit == null ? 'Plan a new trip' : 'Edit trip'),
              content: SizedBox(
                width: 420,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Trip name'),
                      const SizedBox(height: 7),
                      TextField(
                        controller: titleController,
                        decoration: const InputDecoration(
                          hintText: 'e.g. Summer Vacation',
                          prefixIcon: Icon(Icons.luggage_outlined),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text('Destination'),
                      const SizedBox(height: 7),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: popularDestinations.map((dest) {
                          final isSelected = destinationController.text == dest;
                          return ChoiceChip(
                            label: Text(dest),
                            selected: isSelected,
                            onSelected: (selected) {
                              if (selected) {
                                setDialogState(() {
                                  destinationController.text = dest;
                                });
                              }
                            },
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 16),
                      const Text('Travel dates'),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => selectDate(true),
                              icon: const Icon(Icons.calendar_today),
                              label: Text(
                                startDate == null
                                    ? 'Start date'
                                    : _formatDate(startDate!),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => selectDate(false),
                              icon: const Icon(Icons.event),
                              label: Text(
                                endDate == null
                                    ? 'End date'
                                    : _formatDate(endDate!),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Text('Number of travellers'),
                      Row(
                        children: [
                          IconButton(
                            onPressed: travellers > 1
                                ? () => setDialogState(() {
                                    travellers--;
                                  })
                                : null,
                            icon: const Icon(Icons.remove_circle_outline),
                          ),
                          Text('$travellers', style: AppTextStyles.title),
                          IconButton(
                            onPressed: () => setDialogState(() {
                              travellers++;
                            }),
                            icon: const Icon(Icons.add_circle_outline),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      const Text('Notes (optional)'),
                      const SizedBox(height: 7),
                      TextField(
                        controller: notesController,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          hintText: 'Add some details about your trip...',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    FocusScope.of(dialogContext).unfocus();
                    Navigator.pop(dialogContext);
                  },
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final title = titleController.text.trim();
                    final destination = destinationController.text.trim();

                    if (title.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Please enter a trip name'),
                        ),
                      );
                      return;
                    }

                    if (destination.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Please select a destination'),
                        ),
                      );
                      return;
                    }

                    if (startDate == null || endDate == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Please select both travel dates'),
                        ),
                      );
                      return;
                    }

                    if (endDate!.isBefore(startDate!)) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('End date must be after start date'),
                        ),
                      );
                      return;
                    }

                    FocusScope.of(dialogContext).unfocus();
                    setState(() {
                      final updatedTrip = <String, dynamic>{
                        'title': title,
                        'destination': destination,
                        'startDate': startDate!,
                        'endDate': endDate!,
                        'travellers': travellers,
                        'notes': notesController.text.trim(),
                      };
                      if (editIndex != null && editIndex < trips.length) {
                        trips[editIndex] = {
                          ...trips[editIndex],
                          ...updatedTrip,
                        };
                      } else {
                        trips.add(updatedTrip);
                      }
                    });

                    _saveTrips();
                    Navigator.pop(dialogContext);

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          tripToEdit == null
                              ? 'Your trip has been created!'
                              : 'Your trip has been updated!',
                        ),
                      ),
                    );
                  },
                  child: Text(
                    tripToEdit == null ? 'Create trip' : 'Save changes',
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  void _showTripDetails(Map<String, dynamic> trip, int index) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(22, 10, 22, 30),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(trip['title'], style: AppTextStyles.heading),
              const SizedBox(height: 8),
              _detailRow(Icons.location_on_outlined, trip['destination']),
              _detailRow(
                Icons.calendar_month_outlined,
                '${_formatDate(trip['startDate'])} - ${_formatDate(trip['endDate'])}',
              ),
              _detailRow(
                Icons.people_outline,
                '${trip['travellers']} traveller(s)',
              ),
              if (trip['notes'].toString().isNotEmpty) ...[
                const SizedBox(height: 14),
                const Text('Trip notes', style: AppTextStyles.subtitle),
                const SizedBox(height: 6),
                Text(trip['notes']),
              ],
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    _showAddTripDialog(tripToEdit: trip, editIndex: index);
                  },
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Edit trip'),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.error,
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                    _confirmDelete(index);
                  },
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Delete trip'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _detailRow(IconData icon, String value) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary, size: 20),
          const SizedBox(width: 10),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  void _confirmDelete(int index) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete trip?'),
          content: const Text(
            'Are you sure you want to delete this planned trip?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  trips.removeAt(index);
                });
                _saveTrips();
                Navigator.pop(context);
              },
              child: const Text(
                'Delete',
                style: TextStyle(color: AppColors.error),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddTripDialog,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Plan a trip'),
      ),
      body: _loadingTrips
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 25, 20, 20),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'YOUR ADVENTURES',
                            style: TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                              letterSpacing: 2,
                            ),
                          ),
                          const SizedBox(height: 10),
                          const Text('My Trips', style: AppTextStyles.heading),
                          const SizedBox(height: 8),
                          const Text(
                            'Organise your journeys and keep all your travel plans in one place.',
                            style: TextStyle(
                              color: AppColors.muted,
                              fontSize: 14,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 22),
                          Container(
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color:
                                  Theme.of(context).brightness ==
                                      Brightness.dark
                                  ? AppColors.darkSurface
                                  : AppColors.darkBackground,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              children: [
                                const Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Your travel journey',
                                        style: TextStyle(
                                          color: Colors.white70,
                                          fontSize: 13,
                                        ),
                                      ),
                                      SizedBox(height: 8),
                                      Text(
                                        'Make memories.\nExplore more.',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 21,
                                          fontWeight: FontWeight.bold,
                                          height: 1.3,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(
                                  Icons.flight_takeoff,
                                  color: AppColors.secondary,
                                  size: 55,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 25),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Planned trips',
                                style: AppTextStyles.title,
                              ),
                              Text(
                                '${trips.length} trips',
                                style: const TextStyle(
                                  color: AppColors.muted,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (trips.isEmpty)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(25, 25, 25, 100),
                        child: Column(
                          children: [
                            Container(
                              height: 115,
                              width: 115,
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(
                                  alpha: 0.10,
                                ),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.luggage_outlined,
                                size: 55,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(height: 20),
                            const Text(
                              'No trips planned yet',
                              style: AppTextStyles.title,
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Your next adventure is waiting. Create your first trip and start planning!',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: AppColors.muted,
                                height: 1.5,
                              ),
                            ),
                            const SizedBox(height: 20),
                            OutlinedButton.icon(
                              onPressed: _showAddTripDialog,
                              icon: const Icon(Icons.add),
                              label: const Text('Create your first trip'),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 5, 20, 100),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate((context, index) {
                          final trip = trips[index];

                          return Card(
                            color: Colors.white,
                            margin: const EdgeInsets.only(bottom: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(18),
                              onTap: () => _showTripDetails(trip, index),
                              child: Padding(
                                padding: const EdgeInsets.all(17),
                                child: Row(
                                  children: [
                                    Container(
                                      height: 65,
                                      width: 65,
                                      decoration: BoxDecoration(
                                        color: AppColors.primary.withValues(
                                          alpha: 0.10,
                                        ),
                                        borderRadius: BorderRadius.circular(15),
                                      ),
                                      child: const Icon(
                                        Icons.flight_takeoff,
                                        color: AppColors.primary,
                                        size: 30,
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            trip['title'],
                                            style: AppTextStyles.subtitle,
                                          ),
                                          const SizedBox(height: 5),
                                          Text(
                                            trip['destination'],
                                            style: const TextStyle(
                                              color: AppColors.muted,
                                              fontSize: 13,
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            '${_formatDate(trip['startDate'])} - ${_formatDate(trip['endDate'])}',
                                            style: const TextStyle(
                                              color: AppColors.primary,
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const Icon(
                                      Icons.chevron_right,
                                      color: AppColors.muted,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }, childCount: trips.length),
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}
