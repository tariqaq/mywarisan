import 'package:flutter/material.dart';
import '../theme.dart';
import '../services/legacy_firebase_service.dart';
import '../models/booking.dart';
import 'homepage.dart';

class PriceSummary extends StatelessWidget {
  final String title;
  final int basePrice; // ✅ ikut package
  final int participants;
  final bool tourGuide;
  final bool transport;
  final bool meal;
  final DateTime date;

  const PriceSummary({
    super.key,
    required this.title,
    required this.basePrice,
    required this.participants,
    required this.tourGuide,
    required this.transport,
    required this.meal,
    required this.date,
  });

  @override
  Widget build(BuildContext context) {
    const int guideFee = 50;
    const int transportFee = 30;
    const int mealFee = 20;

    final int baseTotal = basePrice * participants;
    final int addons = (tourGuide ? guideFee : 0) +
        (transport ? transportFee : 0) +
        (meal ? mealFee : 0);
    final int total = baseTotal + addons;

    return Scaffold(
      backgroundColor: const Color(0xFFF0F2F5),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.92),
          border: Border(top: BorderSide(color: Colors.grey.shade300)),
          boxShadow: const [
            BoxShadow(
              blurRadius: 16,
              offset: Offset(0, -6),
              color: Color(0x14000000),
            )
          ],
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.malaysiaBlue,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: () async {
                    final userName = LegacyFirebaseService.instance.userName;

                    final booking = Booking(
                      userName: userName,
                      title: title,
                      participants: participants,
                      dateIso: date.toIso8601String(),
                      tourGuide: tourGuide,
                      transport: transport,
                      meal: meal,
                      total: total,
                    );

                    await LegacyFirebaseService.instance.insertBooking(booking);

                    if (!context.mounted) return;

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Booking saved ✅")),
                    );

                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const Homepage()),
                    );
                  },
                  child: const Text(
                    "Confirm Booking",
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF212529),
                    side: const BorderSide(color: Colors.grey, width: 1.4),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    "Modify",
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.lock, size: 16, color: Color(0xFF6C757D)),
                  SizedBox(width: 6),
                  Text(
                    "Secure Payment",
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF6C757D),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 190),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              Row(
                children: [
                  InkWell(
                    borderRadius: BorderRadius.circular(999),
                    onTap: () => Navigator.pop(context),
                    child: const SizedBox(
                      width: 44,
                      height: 44,
                      child: Center(
                        child: Icon(Icons.arrow_back,
                            size: 28, color: Colors.black87),
                      ),
                    ),
                  ),
                  const Expanded(
                    child: Text(
                      "Booking Summary",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 44),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF212529),
                  letterSpacing: -0.2,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                "Date: ${date.day}/${date.month}/${date.year}",
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF6C757D),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x12000000),
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    const Padding(
                      padding: EdgeInsets.all(16),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "Price Details",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.1,
                          ),
                        ),
                      ),
                    ),
                    _priceItem(
                      label: "Base Price (RM $basePrice x $participants)",
                      value: "RM ${baseTotal.toStringAsFixed(0)}",
                      bottomBorder: (tourGuide || transport || meal),
                    ),
                    if (tourGuide)
                      _priceItem(
                        label: "Private Guide Fee",
                        value: "RM ${guideFee.toStringAsFixed(0)}",
                        bottomBorder: (transport || meal),
                      ),
                    if (transport)
                      _priceItem(
                        label: "Transport Fee",
                        value: "RM ${transportFee.toStringAsFixed(0)}",
                        bottomBorder: meal,
                      ),
                    if (meal)
                      _priceItem(
                        label: "Lunch Set",
                        value: "RM ${mealFee.toStringAsFixed(0)}",
                        bottomBorder: false,
                      ),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 18),
                      decoration: BoxDecoration(
                        color: AppTheme.malaysiaYellow.withValues(alpha: 0.30),
                        borderRadius: const BorderRadius.vertical(
                          bottom: Radius.circular(18),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Total",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: AppTheme.malaysiaBlue,
                            ),
                          ),
                          Text(
                            "RM ${total.toStringAsFixed(0)}",
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w900,
                              color: AppTheme.malaysiaBlue,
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
        ),
      ),
    );
  }

  Widget _priceItem({
    required String label,
    required String value,
    required bool bottomBorder,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        border: bottomBorder
            ? Border(bottom: BorderSide(color: Colors.grey.shade200))
            : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 15,
                color: Color(0xFF6C757D),
                height: 1.2,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            value,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: Color(0xFF212529),
            ),
          ),
        ],
      ),
    );
  }
}
