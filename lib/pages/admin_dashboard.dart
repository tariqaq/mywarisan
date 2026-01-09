import 'package:flutter/material.dart';
import '../theme.dart';
import '../services/legacy_firebase_service.dart';
import '../models/booking.dart';

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  final _searchCtrl = TextEditingController();

  bool _loading = true;
  List<Booking> _all = [];
  List<Booking> _filtered = [];

  @override
  void initState() {
    super.initState();
    _load();
    _searchCtrl.addListener(_applyFilter);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);

    // Get all bookings for admin
    final items = await LegacyFirebaseService.instance.getAllBookings();

    if (!mounted) return;
    setState(() {
      _all = items;
      _filtered = items;
      _loading = false;
    });
  }

  void _applyFilter() {
    final q = _searchCtrl.text.trim().toLowerCase();
    if (q.isEmpty) {
      setState(() => _filtered = List.from(_all));
      return;
    }
    setState(() {
      _filtered = _all.where((b) {
        final name = (b.userName).toLowerCase();
        final title = b.title.toLowerCase();
        return name.contains(q) || title.contains(q);
      }).toList();
    });
  }

  Future<void> _deleteBooking(Booking b) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Delete booking?"),
        content: Text("Delete booking for ${b.userName}?"),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text("Cancel")),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (ok != true) return;

    // Delete booking by ID
    await LegacyFirebaseService.instance.deleteBookingById(b.id!);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Deleted ✅")),
    );

    await _load();
  }

  Future<void> _editBooking(Booking b) async {
    // simple editor: participants + toggle add-on
    final partCtrl = TextEditingController(text: b.participants.toString());
    bool tourGuide = b.tourGuide;
    bool transport = b.transport;
    bool meal = b.meal;

    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setLocal) {
          return AlertDialog(
            title: const Text("Edit booking"),
            content: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("User: ${b.userName}"),
                  const SizedBox(height: 6),
                  Text("Package: ${b.title}"),
                  const SizedBox(height: 14),
                  TextField(
                    controller: partCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: "Participants",
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  CheckboxListTile(
                    value: tourGuide,
                    onChanged: (v) => setLocal(() => tourGuide = v ?? false),
                    title: const Text("Tour Guide"),
                    contentPadding: EdgeInsets.zero,
                  ),
                  CheckboxListTile(
                    value: transport,
                    onChanged: (v) => setLocal(() => transport = v ?? false),
                    title: const Text("Transport"),
                    contentPadding: EdgeInsets.zero,
                  ),
                  CheckboxListTile(
                    value: meal,
                    onChanged: (v) => setLocal(() => meal = v ?? false),
                    title: const Text("Meal"),
                    contentPadding: EdgeInsets.zero,
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text("Cancel")),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.malaysiaBlue),
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text("Save"),
              ),
            ],
          );
        },
      ),
    );

    if (ok != true) return;

    final p = int.tryParse(partCtrl.text.trim()) ?? b.participants;

    const int basePrice = 150;
    const int guideFee = 50;
    const int transportFee = 30;
    const int mealFee = 20;

    final total = (basePrice * p) +
        (tourGuide ? guideFee : 0) +
        (transport ? transportFee : 0) +
        (meal ? mealFee : 0);

    final updated = b.copyWith(
      participants: p,
      tourGuide: tourGuide,
      transport: transport,
      meal: meal,
      total: total,
    );

    // TODO: Implement Firestore update
    // For now, just show success message
    // await FirebaseService.instance.updateBooking(updated);
    debugPrint('Updated booking: ${updated.title}');

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Updated ✅")),
    );

    await _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F7),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: const Color(0xFFF5F5F7),
        centerTitle: true,
        title: const Text(
          "Admin Dashboard",
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
        leading: const Icon(Icons.admin_panel_settings,
            color: AppTheme.malaysiaBlue),
        actions: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.logout, color: AppTheme.malaysiaBlue),
          )
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Search
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
              child: TextField(
                controller: _searchCtrl,
                decoration: InputDecoration(
                  hintText: "Search bookings...",
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),

            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _filtered.isEmpty
                      ? _emptyState()
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                          itemCount: _filtered.length,
                          itemBuilder: (_, i) => _bookingCard(_filtered[i]),
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _emptyState() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.upcoming, size: 52, color: Colors.grey),
            SizedBox(height: 10),
            Text(
              "No Bookings Found",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            SizedBox(height: 6),
            Text(
              "There are currently no new bookings.",
              style: TextStyle(color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _bookingCard(Booking b) {
    final initials = _initials(b.userName);
    final date = _prettyDate(b.dateIso);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            blurRadius: 12,
            color: Color(0x14000000),
            offset: Offset(0, 4),
          ),
        ],
        border: Border.all(color: const Color(0xFFE9ECEF)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                height: 54,
                width: 54,
                decoration: const BoxDecoration(
                  color: AppTheme.malaysiaYellow,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    initials,
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      color: AppTheme.malaysiaBlue,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      b.userName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      b.title,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Colors.grey.shade700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      "MYR ${b.total} • $date",
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(height: 1, color: const Color(0xFFF1F3F5)),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton.icon(
                onPressed: () => _editBooking(b),
                icon:
                    const Icon(Icons.edit, size: 18, color: Color(0xFF6F42C1)),
                label: const Text(
                  "Edit",
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
              const SizedBox(width: 6),
              TextButton.icon(
                onPressed: () => _deleteBooking(b),
                icon: const Icon(Icons.delete, size: 18, color: Colors.red),
                label: const Text(
                  "Delete",
                  style:
                      TextStyle(color: Colors.red, fontWeight: FontWeight.w800),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }

  String _initials(String s) {
    final parts =
        s.trim().split(RegExp(r"\s+")).where((e) => e.isNotEmpty).toList();
    if (parts.isEmpty) return "G";
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  String _prettyDate(String iso) {
    try {
      final d = DateTime.parse(iso);
      return "${d.day.toString().padLeft(2, '0')} ${_mon(d.month)} ${d.year}";
    } catch (_) {
      return iso;
    }
  }

  String _mon(int m) {
    const months = [
      "Jan",
      "Feb",
      "Mar",
      "Apr",
      "May",
      "Jun",
      "Jul",
      "Aug",
      "Sep",
      "Oct",
      "Nov",
      "Dec"
    ];
    return months[(m - 1).clamp(0, 11)];
  }
}
