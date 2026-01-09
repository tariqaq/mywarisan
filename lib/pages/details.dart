import 'package:flutter/material.dart';
import '../theme.dart';
import 'booking_input.dart';

class PackageDetails extends StatelessWidget {
  final String title;
  final String image;
  final String location;
  final String price; // contoh: "RM90"

  const PackageDetails({
    super.key,
    required this.title,
    required this.image,
    required this.location,
    required this.price,
  });

  int _parsePriceToInt(String s) {
    final digits = s.replaceAll(RegExp(r'[^0-9]'), '');
    return int.tryParse(digits) ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    final basePrice = _parsePriceToInt(price); // ✅ convert "RM90" -> 90

    return Scaffold(
      body: Stack(
        children: [
          SizedBox(
            height: 380,
            width: double.infinity,
            child: _smartImage(image, fit: BoxFit.cover),
          ),
          Positioned(
            top: 40,
            left: 16,
            right: 16,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _circleButton(
                  Icons.arrow_back_ios_new,
                  onTap: () => Navigator.pop(context),
                ),
                _circleButton(Icons.favorite_border),
              ],
            ),
          ),
          Positioned.fill(
            top: 340,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.malaysiaBlue,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(Icons.location_on,
                          color: AppTheme.malaysiaBlue),
                      const SizedBox(width: 6),
                      Text(
                        "$location, Malaysia",
                        style: const TextStyle(
                            fontSize: 16, color: Colors.black87),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    "Explore the historic heart of Malaysia with a guided tour through "
                    "Melaka's UNESCO World Heritage sites. Discover centuries of culture, "
                    "from the Dutch Square to Jonker Street's vibrant markets. This journey "
                    "offers a unique glimpse into the rich tapestry of history that has "
                    "shaped modern Malaysia.",
                    style: TextStyle(
                        fontSize: 15, height: 1.6, color: Colors.black87),
                  ),
                  const Spacer(),
                ],
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: Colors.grey.shade300)),
                boxShadow: const [
                  BoxShadow(
                      color: Colors.black12,
                      blurRadius: 8,
                      offset: Offset(0, -2)),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("From",
                          style: TextStyle(fontSize: 12, color: Colors.grey)),
                      Text(
                        "$price / person",
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.malaysiaBlue,
                        ),
                      )
                    ],
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.malaysiaBlue,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 40, vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => BookingInput(
                            title: title,
                            image: image,
                            basePrice: basePrice, // ✅ PASS
                          ),
                        ),
                      );
                    },
                    child: const Text(
                      "Book Now",
                      style: TextStyle(
                          fontSize: 17,
                          color: Colors.white,
                          fontWeight: FontWeight.bold),
                    ),
                  )
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _smartImage(String path, {BoxFit fit = BoxFit.cover}) {
    final isUrl = path.startsWith('http://') || path.startsWith('https://');
    if (isUrl) return Image.network(path, fit: fit);
    return Image.asset(path, fit: fit);
  }

  Widget _circleButton(IconData icon, {VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 44,
        width: 44,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.85),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 22, color: Colors.black87),
      ),
    );
  }
}
