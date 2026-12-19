import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/services/storage_service.dart';

class JournalScreen extends StatefulWidget {
  const JournalScreen({super.key});

  @override
  State<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends State<JournalScreen> {
  final List<Map<String, dynamic>> memories = [];
  final ImagePicker imagePicker = ImagePicker();
  bool _loadingMemories = true;

  @override
  void initState() {
    super.initState();
    _loadMemories();
  }

  Future<void> _loadMemories() async {
    final savedMemories = await StorageService.loadCollection(
      StorageService.journal,
    );
    if (!mounted) return;
    setState(() {
      memories
        ..clear()
        ..addAll(savedMemories);
      _loadingMemories = false;
    });
  }

  Future<void> _saveMemories() =>
      StorageService.saveCollection(StorageService.journal, memories);

  Future<void> _showAddMemoryDialog({
    Map<String, dynamic>? memoryToEdit,
    int? editIndex,
  }) async {
    final titleController = TextEditingController(
      text: memoryToEdit?['title'] as String?,
    );
    final locationController = TextEditingController(
      text: memoryToEdit?['location'] as String?,
    );
    final descriptionController = TextEditingController(
      text: memoryToEdit?['description'] as String?,
    );

    final existingImagePath = memoryToEdit?['image'] as String?;
    XFile? selectedImage;
    DateTime selectedDate =
        memoryToEdit?['date'] as DateTime? ?? DateTime.now();

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(
                memoryToEdit == null ? 'Create a memory' : 'Edit memory',
              ),
              content: SizedBox(
                width: 420,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      GestureDetector(
                        onTap: () async {
                          final image = await imagePicker.pickImage(
                            source: ImageSource.gallery,
                            imageQuality: 75,
                          );

                          if (image != null) {
                            setDialogState(() {
                              selectedImage = image;
                            });
                          }
                        },
                        child: Container(
                          height: 145,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.surface,
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: selectedImage != null
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(15),
                                  child: Image.file(
                                    File(selectedImage!.path),
                                    fit: BoxFit.cover,
                                    width: double.infinity,
                                  ),
                                )
                              : existingImagePath != null
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(15),
                                  child: _buildMemoryImage(
                                    existingImagePath,
                                    height: 145,
                                  ),
                                )
                              : const Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.add_a_photo_outlined,
                                      size: 35,
                                      color: AppColors.primary,
                                    ),
                                    SizedBox(height: 8),
                                    Text('Add a photo'),
                                  ],
                                ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: titleController,
                        decoration: const InputDecoration(
                          labelText: 'Memory title',
                          hintText: 'e.g. A beautiful sunset',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: locationController,
                        decoration: const InputDecoration(
                          labelText: 'Location',
                          prefixIcon: Icon(Icons.location_on_outlined),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: descriptionController,
                        maxLines: 4,
                        decoration: const InputDecoration(
                          labelText: 'Your story',
                          hintText: 'Write about your experience...',
                        ),
                      ),
                      const SizedBox(height: 12),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(
                          Icons.calendar_month,
                          color: AppColors.primary,
                        ),
                        title: const Text('Memory date'),
                        subtitle: Text(_formatDate(selectedDate)),
                        trailing: const Icon(Icons.edit_calendar),
                        onTap: () async {
                          final date = await showDatePicker(
                            context: dialogContext,
                            initialDate: selectedDate,
                            firstDate: DateTime(2000),
                            lastDate: DateTime.now(),
                          );

                          if (date != null) {
                            setDialogState(() {
                              selectedDate = date;
                            });
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (titleController.text.trim().isEmpty ||
                        locationController.text.trim().isEmpty ||
                        descriptionController.text.trim().isEmpty) {
                      ScaffoldMessenger.of(this.context).showSnackBar(
                        const SnackBar(
                          content: Text('Please complete all required fields'),
                        ),
                      );
                      return;
                    }

                    final messenger = ScaffoldMessenger.of(this.context);
                    final navigator = Navigator.of(dialogContext);
                    var savedImagePath = existingImagePath;
                    if (selectedImage != null) {
                      savedImagePath = await _copyImageToAppStorage(
                        selectedImage!,
                      );
                    }
                    if (!mounted || !dialogContext.mounted) return;
                    setState(() {
                      final updatedMemory =
                          Map<String, dynamic>.from(
                            memoryToEdit ?? const <String, dynamic>{},
                          )..addAll({
                            'title': titleController.text.trim(),
                            'location': locationController.text.trim(),
                            'description': descriptionController.text.trim(),
                            'date': selectedDate,
                            'image': savedImagePath,
                          });
                      if (editIndex != null && editIndex < memories.length) {
                        memories[editIndex] = updatedMemory;
                      } else {
                        memories.insert(0, updatedMemory);
                      }
                    });

                    _saveMemories();
                    navigator.pop();

                    messenger.showSnackBar(
                      SnackBar(
                        content: Text(
                          memoryToEdit == null
                              ? 'Travel memory saved successfully!'
                              : 'Travel memory updated!',
                        ),
                      ),
                    );
                  },
                  child: Text(
                    memoryToEdit == null ? 'Save memory' : 'Save changes',
                  ),
                ),
              ],
            );
          },
        );
      },
    );

    titleController.dispose();
    locationController.dispose();
    descriptionController.dispose();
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

  void _showMemoryDetails(Map<String, dynamic> memory) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) {
        return SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 5, 22, 35),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (memory['image'] != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: _buildMemoryImage(memory['image'], height: 230),
                  ),
                const SizedBox(height: 18),
                Text(memory['title'], style: AppTextStyles.heading),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 18,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 6),
                    Text(memory['location']),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  _formatDate(memory['date']),
                  style: const TextStyle(color: AppColors.muted),
                ),
                const SizedBox(height: 18),
                Text(
                  memory['description'],
                  style: const TextStyle(fontSize: 15, height: 1.7),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<String> _copyImageToAppStorage(XFile image) async {
    final documentsDirectory = await getApplicationDocumentsDirectory();
    final photoDirectory = Directory(
      '${documentsDirectory.path}/journal_photos',
    );
    await photoDirectory.create(recursive: true);
    final extension = image.path.contains('.')
        ? image.path.substring(image.path.lastIndexOf('.'))
        : '.jpg';
    final destination =
        '${photoDirectory.path}/${DateTime.now().microsecondsSinceEpoch}$extension';
    return (await File(image.path).copy(destination)).path;
  }

  Widget _buildMemoryImage(String path, {required double height}) {
    if (path.startsWith('users/')) return _imagePlaceholder(height);
    final image = path.startsWith('http://') || path.startsWith('https://')
        ? Image.network(
            path,
            height: height,
            width: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) =>
                _imagePlaceholder(height),
          )
        : Image.file(
            File(path),
            height: height,
            width: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) =>
                _imagePlaceholder(height),
          );
    return image;
  }

  Widget _imagePlaceholder(double height) => SizedBox(
    height: height,
    child: const Center(child: Icon(Icons.broken_image_outlined)),
  );

  void _deleteMemory(int index) {
    setState(() {
      memories.removeAt(index);
    });
    _saveMemories();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddMemoryDialog,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add memory'),
      ),
      body: _loadingMemories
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
                            'COLLECT YOUR MOMENTS',
                            style: TextStyle(
                              color: AppColors.primary,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 2,
                            ),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'Travel Journal',
                            style: AppTextStyles.heading,
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Every journey tells a story. Keep your favourite travel moments alive.',
                            style: TextStyle(
                              color: AppColors.muted,
                              fontSize: 14,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 22),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color:
                                  Theme.of(context).brightness ==
                                      Brightness.dark
                                  ? AppColors.darkSurface
                                  : AppColors.darkBackground,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Your journey, your story',
                                        style: TextStyle(
                                          color: Colors.white70,
                                          fontSize: 13,
                                        ),
                                      ),
                                      SizedBox(height: 8),
                                      Text(
                                        'Memories worth\nremembering.',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 21,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(
                                  Icons.auto_stories_outlined,
                                  color: AppColors.secondary,
                                  size: 52,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 25),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Your memories',
                                style: AppTextStyles.title,
                              ),
                              Text(
                                '${memories.length} entries',
                                style: const TextStyle(
                                  color: AppColors.muted,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 15),
                        ],
                      ),
                    ),
                  ),
                  if (memories.isEmpty)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(25, 25, 25, 100),
                        child: Column(
                          children: [
                            Container(
                              width: 110,
                              height: 110,
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(
                                  alpha: 0.10,
                                ),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.menu_book_outlined,
                                color: AppColors.primary,
                                size: 52,
                              ),
                            ),
                            const SizedBox(height: 20),
                            const Text(
                              'Your journal is waiting',
                              style: AppTextStyles.title,
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Start capturing your adventures, photos and unforgettable experiences.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: AppColors.muted,
                                height: 1.5,
                              ),
                            ),
                            const SizedBox(height: 18),
                            OutlinedButton.icon(
                              onPressed: _showAddMemoryDialog,
                              icon: const Icon(Icons.add),
                              label: const Text('Create your first memory'),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate((context, index) {
                          final memory = memories[index];

                          return Card(
                            color: Colors.white,
                            margin: const EdgeInsets.only(bottom: 15),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(18),
                              onTap: () => _showMemoryDetails(memory),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (memory['image'] != null)
                                    ClipRRect(
                                      borderRadius: const BorderRadius.vertical(
                                        top: Radius.circular(18),
                                      ),
                                      child: _buildMemoryImage(
                                        memory['image'],
                                        height: 190,
                                      ),
                                    )
                                  else
                                    Container(
                                      height: 115,
                                      decoration: const BoxDecoration(
                                        color: Color(0xFFE5F3EF),
                                        borderRadius: BorderRadius.vertical(
                                          top: Radius.circular(18),
                                        ),
                                      ),
                                      child: const Center(
                                        child: Icon(
                                          Icons.landscape_outlined,
                                          size: 45,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                    ),
                                  Padding(
                                    padding: const EdgeInsets.all(15),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                memory['title'],
                                                style: AppTextStyles.subtitle,
                                              ),
                                            ),
                                            IconButton(
                                              tooltip: 'Edit memory',
                                              onPressed: () =>
                                                  _showAddMemoryDialog(
                                                    memoryToEdit: memory,
                                                    editIndex: index,
                                                  ),
                                              icon: const Icon(
                                                Icons.edit_outlined,
                                              ),
                                            ),
                                            IconButton(
                                              tooltip: 'Delete memory',
                                              onPressed: () =>
                                                  _deleteMemory(index),
                                              icon: const Icon(
                                                Icons.delete_outline,
                                                color: AppColors.error,
                                              ),
                                            ),
                                          ],
                                        ),
                                        Row(
                                          children: [
                                            const Icon(
                                              Icons.location_on_outlined,
                                              size: 15,
                                              color: AppColors.primary,
                                            ),
                                            const SizedBox(width: 5),
                                            Text(
                                              memory['location'],
                                              style: const TextStyle(
                                                color: AppColors.muted,
                                                fontSize: 12,
                                              ),
                                            ),
                                            const Spacer(),
                                            Text(
                                              _formatDate(memory['date']),
                                              style: const TextStyle(
                                                color: AppColors.muted,
                                                fontSize: 11,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 10),
                                        Text(
                                          memory['description'],
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: AppColors.muted,
                                            height: 1.5,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }, childCount: memories.length),
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}
