import 'package:flutter/material.dart';
import '../theme.dart';

import 'details.dart';
import 'bookings_page.dart';
import 'saved_page.dart';
import 'profile_page.dart';

import '../services/legacy_firebase_service.dart';
import '../models/favorite.dart';

class Homepage extends StatefulWidget {
  const Homepage({super.key});

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      const HomeContent(),
      const SavedPage(),
      const BookingsPage(),
      const ProfilePage(),
    ];

    return Scaffold(
      bottomNavigationBar: _bottomBar(),
      body: SafeArea(child: pages[_currentIndex]),
    );
  }

  Widget _bottomBar() {
    return BottomNavigationBar(
      currentIndex: _currentIndex,
      onTap: (i) => setState(() => _currentIndex = i),
      selectedItemColor: AppTheme.primary,
      unselectedItemColor: Colors.grey,
      type: BottomNavigationBarType.fixed,
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.explore), label: "Home"),
        BottomNavigationBarItem(icon: Icon(Icons.favorite), label: "Saved"),
        BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long), label: "Bookings"),
        BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
      ],
    );
  }
}

class HomeContent extends StatefulWidget {
  const HomeContent({super.key});

  @override
  State<HomeContent> createState() => _HomeContentState();
}

class _HomeContentState extends State<HomeContent> {
  final Set<String> _favTitles = {};

  final List<FavoriteItem> _experiences = const [
    FavoriteItem(
      title: "Georgetown Heritage Mural Tour",
      location: "Penang",
      price: "RM150",
      image: "assets/images/georgetown.png",
    ),
    FavoriteItem(
      title: "Traditional Batik Workshop",
      location: "Kota Bharu",
      price: "RM90",
      image: "assets/images/batik.png",
    ),
    FavoriteItem(
      title: "Malacca River Heritage Cruise",
      location: "Malacca",
      price: "RM75",
      image: "assets/images/melaka.png",
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadFavs();
  }

  Future<void> _loadFavs() async {
    final favs = await LegacyFirebaseService.instance.getFavorites();
    if (!mounted) return;
    setState(() {
      _favTitles
        ..clear()
        ..addAll(favs.map((e) => e.title));
    });
  }

  Future<void> _toggleFav(FavoriteItem item) async {
    final isFav = _favTitles.contains(item.title);

    if (isFav) {
      await LegacyFirebaseService.instance.removeFavoriteByTitle(item.title);
      if (!mounted) return;
      setState(() => _favTitles.remove(item.title));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Removed from Saved")),
      );
    } else {
      await LegacyFirebaseService.instance.addFavorite(item);
      if (!mounted) return;
      setState(() => _favTitles.add(item.title));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Saved ❤️")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // ✅ menu icon jadi biasa (tak pergi admin dah)
                Padding(
                  padding: EdgeInsets.all(6),
                  child: Icon(Icons.menu, size: 28),
                ),
                Text(
                  "MyWarisan",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Icon(Icons.notifications),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              decoration: InputDecoration(
                hintText: "Search experiences, places...",
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 38,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.only(left: 16),
              children: [
                _chip("Heritage Walks", AppTheme.primary.withValues(alpha: 0.2)),
                _chip("Craft Workshops", Colors.white),
                _chip("Food Tours", Colors.white),
                _chip("Nature", Colors.white),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              "Featured Experiences",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 14),
          for (final e in _experiences) ...[
            _experienceCard(context, item: e),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _chip(String text, Color bg) {
    return Container(
      margin: const EdgeInsets.only(right: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: Text(
          text,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Widget _experienceCard(BuildContext context, {required FavoriteItem item}) {
    final isFav = _favTitles.contains(item.title);

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => PackageDetails(
              title: item.title,
              image: item.image,
              location: item.location,
              price: item.price,
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: const [
            BoxShadow(
              blurRadius: 12,
              color: Colors.black12,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(18)),
                  child: item.image.startsWith('http')
                      ? Image.network(
                          item.image,
                          height: 180,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        )
                      : Image.asset(
                          item.image,
                          height: 180,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: InkWell(
                    onTap: () => _toggleFav(item),
                    borderRadius: BorderRadius.circular(999),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.92),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isFav ? Icons.favorite : Icons.favorite_border,
                        color: isFav ? Colors.red : Colors.black87,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.location_on,
                              size: 16, color: Colors.grey),
                          const SizedBox(width: 4),
                          Text(
                            item.location,
                            style: const TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppTheme.malaysiaYellow,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          "From ${item.price}",
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      )
                    ],
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}
