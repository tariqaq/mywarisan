import 'package:flutter/material.dart';
import '../theme.dart';
import 'price_summary.dart';

class BookingInput extends StatefulWidget {
  final String title;
  final String image;
  final int basePrice; // ✅ tambah

  const BookingInput({
    super.key,
    required this.title,
    required this.image,
    required this.basePrice,
  });

  @override
  State<BookingInput> createState() => _BookingInputState();
}

class _BookingInputState extends State<BookingInput> {
  int participants = 2;
  DateTime selectedDate = DateTime.now();

  bool tourGuide = true;
  bool transport = false;
  bool meal = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F7),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.9),
          border: Border(top: BorderSide(color: Colors.grey.shade300)),
        ),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.malaysiaYellow,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => PriceSummary(
                  title: widget.title,
                  basePrice: widget.basePrice, // ✅ pass harga betul
                  participants: participants,
                  tourGuide: tourGuide,
                  transport: transport,
                  meal: meal,
                  date: selectedDate,
                ),
              ),
            );
          },
          child: const Text(
            "Calculate Price",
            style: TextStyle(
              fontSize: 17,
              color: AppTheme.malaysiaBlue,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                color: AppTheme.malaysiaBlue,
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    InkWell(
                      onTap: () => Navigator.pop(context),
                      child: const Icon(Icons.arrow_back_ios_new,
                          color: Colors.white),
                    ),
                    const Spacer(),
                    const Text(
                      "Book Your Tour",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    const SizedBox(width: 20),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: _smartImage(
                    widget.image,
                    height: 220,
                    width: double.infinity,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  widget.title,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ),

              // ✅ optional: show base price supaya nampak terus betul
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: Text(
                  "Base price: RM ${widget.basePrice} / person",
                  style: TextStyle(
                    color: Colors.grey.shade700,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              const SizedBox(height: 14),
              _sectionTitle("How many people?"),
              _participantsCard(),
              const SizedBox(height: 24),
              _sectionTitle("Select your date"),
              _dateCard(context),
              const SizedBox(height: 24),
              _sectionTitle("Enhance Your Trip"),
              _addonCard(
                icon: Icons.tour,
                title: "Private Tour Guide",
                subtitle: "Expert local insights",
                selected: tourGuide,
                onTap: () => setState(() => tourGuide = !tourGuide),
              ),
              _addonCard(
                icon: Icons.directions_car,
                title: "Round-trip Transport",
                subtitle: "Comfortable hotel pickup",
                selected: transport,
                onTap: () => setState(() => transport = !transport),
              ),
              _addonCard(
                icon: Icons.restaurant,
                title: "Traditional Meal Set",
                subtitle: "Authentic local cuisine",
                selected: meal,
                onTap: () => setState(() => meal = !meal),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _smartImage(String path,
      {required double height, required double width}) {
    final isUrl = path.startsWith('http://') || path.startsWith('https://');
    if (isUrl) {
      return Image.network(path,
          height: height, width: width, fit: BoxFit.cover);
    }
    return Image.asset(path, height: height, width: width, fit: BoxFit.cover);
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: AppTheme.malaysiaBlue,
        ),
      ),
    );
  }

  Widget _participantsCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Row(
        children: [
          const Icon(Icons.group, size: 32, color: AppTheme.malaysiaBlue),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              "Participants",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
          _roundButton(
            Icons.remove,
            onTap: () {
              setState(() {
                if (participants > 1) participants--;
              });
            },
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              "$participants",
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),
          _roundButton(Icons.add, onTap: () => setState(() => participants++)),
        ],
      ),
    );
  }

  Widget _dateCard(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: selectedDate,
          firstDate: DateTime.now(),
          lastDate: DateTime(2035),
        );
        if (picked != null) setState(() => selectedDate = picked);
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.all(16),
        decoration: _cardDecoration(),
        child: Row(
          children: [
            const Icon(Icons.calendar_month,
                size: 32, color: AppTheme.malaysiaBlue),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                "${selectedDate.day}/${selectedDate.month}/${selectedDate.year}",
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
            const Icon(Icons.chevron_right, size: 32, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _addonCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        padding: const EdgeInsets.all(16),
        decoration: _cardDecoration(
          border: selected ? AppTheme.malaysiaYellow : Colors.transparent,
        ),
        child: Row(
          children: [
            Icon(icon, size: 34, color: AppTheme.malaysiaBlue),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w700)),
                  Text(subtitle,
                      style: const TextStyle(fontSize: 13, color: Colors.grey)),
                ],
              ),
            ),
            Container(
              height: 22,
              width: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? AppTheme.malaysiaYellow : Colors.transparent,
                border: Border.all(
                  color: selected ? Colors.transparent : Colors.grey,
                  width: 2,
                ),
              ),
              child: selected
                  ? const Icon(Icons.check,
                      size: 16, color: AppTheme.malaysiaBlue)
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  BoxDecoration _cardDecoration({Color border = Colors.transparent}) {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: border, width: 2),
      boxShadow: const [
        BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2)),
      ],
    );
  }

  Widget _roundButton(IconData icon, {required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 32,
        width: 32,
        decoration: const BoxDecoration(
          color: Color(0xFFECECEC),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 18, color: AppTheme.malaysiaBlue),
      ),
    );
  }
}
