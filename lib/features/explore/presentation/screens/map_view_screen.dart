import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ActivityLocation {
  final String id;
  final String name;
  final String address;
  final double latitude;
  final double longitude;
  final String category;
  final double rating;
  final String imageUrl;

  ActivityLocation({
    required this.id,
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.category,
    required this.rating,
    required this.imageUrl,
  });
}

class MapViewScreen extends StatefulWidget {
  final String? activityId;

  const MapViewScreen({super.key, this.activityId});

  @override
  State<MapViewScreen> createState() => _MapViewScreenState();
}

class _MapViewScreenState extends State<MapViewScreen> {
  final List<ActivityLocation> _locations = [
    ActivityLocation(
      id: '1',
      name: 'Traditional Batik Workshop',
      address: 'Kampung Cherating, Pahang',
      latitude: 4.1234,
      longitude: 103.3919,
      category: 'Art & Craft',
      rating: 4.8,
      imageUrl: 'assets/images/activities/batik.jpg',
    ),
    ActivityLocation(
      id: '2',
      name: 'Heritage Cooking Class',
      address: 'George Town, Penang',
      latitude: 5.4141,
      longitude: 100.3288,
      category: 'Food & Culinary',
      rating: 4.9,
      imageUrl: 'assets/images/activities/cooking.jpg',
    ),
    ActivityLocation(
      id: '3',
      name: 'Traditional Kampung Stay',
      address: 'Kampung Baru, Melaka',
      latitude: 2.1896,
      longitude: 102.2501,
      category: 'Accommodation',
      rating: 4.7,
      imageUrl: 'assets/images/activities/kampung.jpg',
    ),
    ActivityLocation(
      id: '4',
      name: 'Silat Martial Arts',
      address: 'Kuala Lumpur',
      latitude: 3.1390,
      longitude: 101.6869,
      category: 'Sports & Wellness',
      rating: 4.6,
      imageUrl: 'assets/images/activities/silat.jpg',
    ),
    ActivityLocation(
      id: '5',
      name: 'Gamelan Music Experience',
      address: 'Kota Bharu, Kelantan',
      latitude: 6.1254,
      longitude: 102.2453,
      category: 'Music & Performance',
      rating: 4.8,
      imageUrl: 'assets/images/activities/gamelan.jpg',
    ),
    ActivityLocation(
      id: '6',
      name: 'Traditional Fishing Village',
      address: 'Kuala Terengganu',
      latitude: 5.3117,
      longitude: 103.1324,
      category: 'Experience',
      rating: 4.5,
      imageUrl: 'assets/images/activities/fishing.jpg',
    ),
  ];

  ActivityLocation? _selectedLocation;
  String _selectedFilter = 'All';
  bool _showList = false;

  @override
  void initState() {
    super.initState();
    if (widget.activityId != null) {
      _selectedLocation = _locations.firstWhere(
        (loc) => loc.id == widget.activityId,
        orElse: () => _locations.first,
      );
    }
  }

  List<ActivityLocation> get _filteredLocations {
    if (_selectedFilter == 'All') return _locations;
    return _locations.where((loc) => loc.category == _selectedFilter).toList();
  }

  final List<String> _categories = [
    'All',
    'Art & Craft',
    'Food & Culinary',
    'Accommodation',
    'Sports & Wellness',
    'Music & Performance',
    'Experience',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      body: Stack(
        children: [
          // Map Placeholder
          _buildMapPlaceholder(),

          // Top Bar
          SafeArea(
            child: Column(
              children: [
                _buildTopBar(),
                const SizedBox(height: 8),
                _buildCategoryFilter(),
              ],
            ),
          ),

          // Location Markers
          ..._buildMarkers(),

          // Bottom Panel
          if (_selectedLocation != null)
            Positioned(
              bottom: 100,
              left: 20,
              right: 20,
              child: _buildLocationCard(_selectedLocation!),
            ),

          // List View Toggle
          Positioned(
            bottom: 20,
            left: 20,
            right: 20,
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      setState(() => _showList = !_showList);
                      if (_showList) {
                        _showLocationsList();
                      }
                    },
                    icon: Icon(_showList ? Icons.map : Icons.list),
                    label: Text(_showList ? 'Show Map' : 'Show List'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2D2D44),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFD4AF37),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: IconButton(
                    onPressed: _centerOnUserLocation,
                    icon: const Icon(Icons.my_location, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFF2D2D44),
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => context.pop(),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: const Color(0xFF2D2D44),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const TextField(
                style: TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Search locations...',
                  hintStyle: TextStyle(color: Colors.grey),
                  border: InputBorder.none,
                  icon: Icon(Icons.search, color: Color(0xFFD4AF37)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryFilter() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: _categories.map((category) {
          final isSelected = _selectedFilter == category;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              selected: isSelected,
              label: Text(category),
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : Colors.grey[400],
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
              backgroundColor: const Color(0xFF2D2D44),
              selectedColor: const Color(0xFFD4AF37),
              checkmarkColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              onSelected: (selected) {
                setState(() {
                  _selectedFilter = category;
                  _selectedLocation = null;
                });
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildMapPlaceholder() {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFF1A1A2E),
            const Color(0xFF2D2D44).withValues(alpha: 0.8),
            const Color(0xFF1A1A2E),
          ],
        ),
      ),
      child: Stack(
        children: [
          // Grid pattern to simulate map
          CustomPaint(
            size: Size.infinite,
            painter: GridPainter(),
          ),
          // Map label
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.map,
                  size: 48,
                  color: Colors.grey[700],
                ),
                const SizedBox(height: 8),
                Text(
                  'Interactive Map',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 16,
                  ),
                ),
                Text(
                  'Integrate with Google Maps or OpenStreetMap',
                  style: TextStyle(
                    color: Colors.grey[700],
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildMarkers() {
    final locations = _filteredLocations;
    final screenWidth = MediaQuery.of(context).size.width;

    return locations.asMap().entries.map((entry) {
      final index = entry.key;
      final location = entry.value;
      final isSelected = _selectedLocation?.id == location.id;

      // Distribute markers across the screen
      final xPos = 60.0 + (index % 3) * (screenWidth - 120) / 2;
      final yPos = 200.0 + (index ~/ 3) * 120;

      return Positioned(
        left: xPos,
        top: yPos,
        child: GestureDetector(
          onTap: () {
            setState(() => _selectedLocation = location);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFFD4AF37)
                        : const Color(0xFF008B8B),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: (isSelected
                            ? const Color(0xFFD4AF37)
                            : const Color(0xFF008B8B)).withValues(alpha: 0.4),
                        blurRadius: 8,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Icon(
                    _getCategoryIcon(location.category),
                    color: Colors.white,
                    size: isSelected ? 24 : 20,
                  ),
                ),
                if (isSelected)
                  Container(
                    margin: const EdgeInsets.only(top: 4),
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2D2D44),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      location.name.length > 15
                          ? '${location.name.substring(0, 15)}...'
                          : location.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
    }).toList();
  }

  Widget _buildLocationCard(ActivityLocation location) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF2D2D44),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          // Image
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: const Color(0xFF008B8B).withValues(alpha: 0.3),
            ),
            child: const Icon(
              Icons.image,
              color: Color(0xFF008B8B),
              size: 32,
            ),
          ),
          const SizedBox(width: 16),

          // Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  location.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.location_on, color: Color(0xFFD4AF37), size: 14),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        location.address,
                        style: TextStyle(
                          color: Colors.grey[400],
                          fontSize: 12,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.star, color: Color(0xFFD4AF37), size: 14),
                    const SizedBox(width: 4),
                    Text(
                      location.rating.toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFF008B8B).withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        location.category,
                        style: const TextStyle(
                          color: Color(0xFF008B8B),
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Actions
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                onPressed: () {
                  context.push('/activity/${location.id}');
                },
                icon: const Icon(Icons.arrow_forward, color: Color(0xFFD4AF37)),
              ),
              IconButton(
                onPressed: () {
                  _openDirections(location);
                },
                icon: const Icon(Icons.directions, color: Color(0xFF008B8B)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showLocationsList() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (context, scrollController) => Container(
          decoration: const BoxDecoration(
            color: Color(0xFF1A1A2E),
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[600],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${_filteredLocations.length} Locations',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: _filteredLocations.length,
                  itemBuilder: (context, index) {
                    final location = _filteredLocations[index];
                    return _buildListItem(location);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    ).then((_) {
      setState(() => _showList = false);
    });
  }

  Widget _buildListItem(ActivityLocation location) {
    return GestureDetector(
      onTap: () {
        Navigator.pop(context);
        setState(() {
          _selectedLocation = location;
          _showList = false;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
        ),
        child: Row(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: const Color(0xFF008B8B).withValues(alpha: 0.2),
              ),
              child: Icon(
                _getCategoryIcon(location.category),
                color: const Color(0xFF008B8B),
                size: 28,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    location.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    location.address,
                    style: TextStyle(
                      color: Colors.grey[400],
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.star, color: Color(0xFFD4AF37), size: 14),
                      const SizedBox(width: 4),
                      Text(
                        location.rating.toString(),
                        style: const TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Art & Craft':
        return Icons.palette;
      case 'Food & Culinary':
        return Icons.restaurant;
      case 'Accommodation':
        return Icons.home;
      case 'Sports & Wellness':
        return Icons.fitness_center;
      case 'Music & Performance':
        return Icons.music_note;
      case 'Experience':
        return Icons.explore;
      default:
        return Icons.place;
    }
  }

  void _centerOnUserLocation() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Row(
          children: [
            Icon(Icons.my_location, color: Colors.white),
            SizedBox(width: 12),
            Text('Centering on your location...'),
          ],
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _openDirections(ActivityLocation location) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.directions, color: Colors.white),
            const SizedBox(width: 12),
            Text('Opening directions to ${location.name}...'),
          ],
        ),
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: 'Open Maps',
          textColor: const Color(0xFFD4AF37),
          onPressed: () {
            // Would open external maps app
          },
        ),
      ),
    );
  }
}

// Custom painter for grid pattern
class GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.03)
      ..strokeWidth = 1;

    const gridSize = 50.0;

    // Vertical lines
    for (double x = 0; x < size.width; x += gridSize) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }

    // Horizontal lines
    for (double y = 0; y < size.height; y += gridSize) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
