import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

class DestinationsScreen extends StatefulWidget {
  const DestinationsScreen({super.key});

  @override
  State<DestinationsScreen> createState() => _DestinationsScreenState();
}

class _DestinationsScreenState extends State<DestinationsScreen> {
  final TextEditingController _searchController = TextEditingController();

  String selectedCategory = 'All';

  final List<String> categories = [
    'All',
    'Beaches',
    'Mountains',
    'Cities',
    'Nature',
  ];

  final List<Map<String, dynamic>> destinations = [
    {
      'name': 'Bali',
      'country': 'Indonesia',
      'category': 'Beaches',
      'description': 'Discover beautiful beaches, tropical landscapes and peaceful temples.',
      'image':
          'https://images.unsplash.com/photo-1537996194471-e657df975ab4?w=900',
      'rating': '4.9',
      'tag': 'Popular',
    },
    {
      'name': 'Tokyo',
      'country': 'Japan',
      'category': 'Cities',
      'description': 'Experience a fascinating mix of modern technology and ancient culture.',
      'image':
          'https://images.unsplash.com/photo-1540959733332-eab4deabeeaf?w=900',
      'rating': '4.8',
      'tag': 'Trending',
    },
    {
      'name': 'Swiss Alps',
      'country': 'Switzerland',
      'category': 'Mountains',
      'description':
          'Explore breathtaking mountain views, beautiful villages and nature.',
      'image':
          'https://images.unsplash.com/photo-1531366936337-7c912a4589a7?w=900',
      'rating': '4.9',
      'tag': 'Adventure',
    },
    {
      'name': 'Maldives',
      'country': 'Maldives',
      'category': 'Beaches',
      'description': 'Relax in crystal-clear waters and experience stunning island resorts.',
      'image':
          'https://images.unsplash.com/photo-1514282401047-d79a71a590e8?w=900',
      'rating': '4.9',
      'tag': 'Popular',
    },
    {
      'name': 'Paris',
      'country': 'France',
      'category': 'Cities',
      'description':
          'Enjoy beautiful architecture, art, culture and unforgettable food.',
      'image':
          'https://images.unsplash.com/photo-1502602898657-3e91760cbb34?w=900',
      'rating': '4.8',
      'tag': 'Trending',
    },
    {
      'name': 'Ella',
      'country': 'Sri Lanka',
      'category': 'Nature',
      'description': 'Discover green mountains, tea plantations and scenic train journeys.',
      'image':
          'https://images.unsplash.com/photo-1588598198321-9735fd5f6b4b?w=900',
      'rating': '4.8',
      'tag': 'Local favourite',
    },
  ];

  List<Map<String, dynamic>> get filteredDestinations {
    final query = _searchController.text.toLowerCase();

    return destinations.where((destination) {
      final matchesSearch =
          destination['name'].toLowerCase().contains(query) ||
          destination['country'].toLowerCase().contains(query);

      final matchesCategory =
          selectedCategory == 'All' ||
          destination['category'] == selectedCategory;

      return matchesSearch && matchesCategory;
    }).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showDestinationDetails(Map<String, dynamic> destination) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.72,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(28),
                ),
                child: Image.network(
                  destination['image'],
                  height: 240,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    height: 240,
                    color: Theme.of(context).colorScheme.surface,
                    child: const Icon(Icons.landscape, size: 60),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        destination['country'].toUpperCase(),
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.5,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(destination['name'], style: AppTextStyles.heading),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const Icon(Icons.star, color: Colors.amber, size: 19),
                          const SizedBox(width: 5),
                          Text(
                            destination['rating'],
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(width: 12),
                          const Icon(
                            Icons.location_on_outlined,
                            size: 18,
                            color: AppColors.muted,
                          ),
                          Text(
                            destination['category'],
                            style: const TextStyle(color: AppColors.muted),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Text(
                        destination['description'],
                        style: const TextStyle(
                          fontSize: 15,
                          height: 1.6,
                          color: Color(0xFF687484),
                        ),
                      ),
                      const Spacer(),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pop(context);
                            ScaffoldMessenger.of(this.context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  '${destination['name']} selected!',
                                ),
                              ),
                            );
                          },
                          child: const Text('Plan a trip here'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = filteredDestinations;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'EXPLORE THE WORLD',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Find your next\\nadventure.',
                      style: AppTextStyles.heading,
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Discover amazing places and start planning '
                      'your next unforgettable journey.',
                      style: TextStyle(
                        color: AppColors.muted,
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 22),

                    // Search field
                    TextField(
                      controller: _searchController,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        hintText: 'Search destinations or countries',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() {});
                                },
                                icon: const Icon(Icons.close),
                              )
                            : null,
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Featured heading
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Featured destinations',
                          style: AppTextStyles.title,
                        ),
                        Text(
                          '${destinations.length} places',
                          style: const TextStyle(
                            color: AppColors.muted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                  ],
                ),
              ),
            ),

            // Featured horizontal cards
            SliverToBoxAdapter(
              child: SizedBox(
                height: 205,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  scrollDirection: Axis.horizontal,
                  itemCount: 3,
                  separatorBuilder: (_, _) => const SizedBox(width: 14),
                  itemBuilder: (context, index) {
                    final destination = destinations[index];

                    return GestureDetector(
                      onTap: () => _showDestinationDetails(destination),
                      child: Container(
                        width: 275,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          image: DecorationImage(
                            image: NetworkImage(destination['image']),
                            fit: BoxFit.cover,
                            onError: (error, stackTrace) {},
                          ),
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            gradient: const LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Colors.transparent, Colors.black87],
                            ),
                          ),
                          padding: const EdgeInsets.all(17),
                          alignment: Alignment.bottomLeft,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                destination['tag'].toUpperCase(),
                                style: const TextStyle(
                                  color: Color(0xFFB8F4E8),
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.5,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                destination['name'],
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 23,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                destination['country'],
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 26, 20, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Explore by category',
                      style: AppTextStyles.title,
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 42,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: categories.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 9),
                        itemBuilder: (context, index) {
                          final category = categories[index];
                          final isSelected = selectedCategory == category;

                          return ChoiceChip(
                            label: Text(category),
                            selected: isSelected,
                            onSelected: (_) {
                              setState(() {
                                selectedCategory = category;
                              });
                            },
                            selectedColor: AppColors.primary,
                            backgroundColor: Colors.white,
                            labelStyle: TextStyle(
                              color: isSelected
                                  ? Colors.white
                                  : Theme.of(context).colorScheme.onSurface,
                              fontWeight: FontWeight.w600,
                            ),
                            side: BorderSide.none,
                            showCheckmark: false,
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 22),
                    const Text(
                      'Popular destinations',
                      style: AppTextStyles.title,
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'Places worth adding to your travel list.',
                      style: TextStyle(color: AppColors.muted, fontSize: 13),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),

            // Destination results
            if (filtered.isEmpty)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(35),
                  child: Column(
                    children: [
                      Icon(
                        Icons.travel_explore,
                        size: 48,
                        color: AppColors.muted,
                      ),
                      SizedBox(height: 12),
                      Text('No destinations found', style: AppTextStyles.title),
                      SizedBox(height: 6),
                      Text(
                        'Try another search or category.',
                        style: TextStyle(color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 25),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final destination = filtered[index];

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: GestureDetector(
                        onTap: () => _showDestinationDetails(destination),
                        child: Container(
                          height: 125,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: const BorderRadius.horizontal(
                                  left: Radius.circular(18),
                                ),
                                child: Image.network(
                                  destination['image'],
                                  width: 118,
                                  height: 125,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) =>
                                      Container(
                                        width: 118,
                                        color: Theme.of(context)
                                            .colorScheme
                                            .surface,
                                        child: const Icon(
                                          Icons.landscape,
                                          size: 35,
                                          color: AppColors.muted,
                                        ),
                                      ),
                                ),
                              ),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              destination['name'],
                                              style: const TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                          const Icon(
                                            Icons.star,
                                            size: 15,
                                            color: Colors.amber,
                                          ),
                                          Text(
                                            destination['rating'],
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        destination['country'],
                                        style: const TextStyle(
                                          color: AppColors.muted,
                                          fontSize: 12,
                                        ),
                                      ),
                                      const SizedBox(height: 9),
                                      Text(
                                        destination['description'],
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          height: 1.4,
                                          color: Color(0xFF687484),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }, childCount: filtered.length),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
