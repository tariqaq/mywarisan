import 'package:flutter/material.dart';
import '../theme.dart';
import '../services/legacy_firebase_service.dart';
import 'admin_login.dart';
import 'auth_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool _isLoggedIn = false;
  String _name = "Guest";
  String _email = "Please sign in to view your profile";

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  void _loadUser() {
    final isLoggedIn = LegacyFirebaseService.instance.isLoggedIn;

    setState(() {
      _isLoggedIn = isLoggedIn;
      _name = isLoggedIn ? LegacyFirebaseService.instance.userName : "Guest";
      _email = isLoggedIn
          ? LegacyFirebaseService.instance.userEmail
          : "Please sign in to view your profile";
    });
  }

  Future<void> _logout() async {
    await LegacyFirebaseService.instance.signOut();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Logged out ✅")),
    );

    // Navigate to auth page
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const AuthPage()),
      (route) => false,
    );
  }

  Future<void> _openUserLogin() async {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const AuthPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F7),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 18),

            // Avatar + name + email
            Column(
              children: [
                Container(
                  height: 86,
                  width: 86,
                  decoration: const BoxDecoration(
                    color: AppTheme.malaysiaYellow,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: _isLoggedIn
                        ? Text(
                            _name.isNotEmpty ? _name[0].toUpperCase() : "U",
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w900,
                              color: AppTheme.malaysiaBlue,
                            ),
                          )
                        : const Icon(
                            Icons.person,
                            size: 46,
                            color: AppTheme.malaysiaBlue,
                          ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  _name,
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Text(
                  _email,
                  style: TextStyle(color: Colors.grey.shade600),
                ),
              ],
            ),

            const SizedBox(height: 18),

            // Menu cards
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  _menuTile(
                    icon: Icons.history,
                    title: "Booking History",
                    enabled: _isLoggedIn,
                    onTap: () {},
                  ),
                  const SizedBox(height: 12),
                  _menuTile(
                    icon: Icons.credit_card,
                    title: "Payment Methods",
                    enabled: _isLoggedIn,
                    onTap: () {},
                  ),
                  const SizedBox(height: 12),
                  _menuTile(
                    icon: Icons.settings,
                    title: "Settings",
                    enabled: _isLoggedIn,
                    onTap: () {},
                  ),
                  const SizedBox(height: 12),
                  _menuTile(
                    icon: Icons.logout,
                    title: "Logout",
                    enabled: _isLoggedIn,
                    iconColor: Colors.red,
                    textColor: Colors.red,
                    onTap: _logout,
                  ),
                ],
              ),
            ),

            const Spacer(),

            // ✅ CTA login utk user (hanya bila belum login)
            if (!_isLoggedIn)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.malaysiaBlue,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: _openUserLogin,
                    child: const Text(
                      "Sign in to continue",
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ),

            const SizedBox(height: 12),

            // ✅ Admin link kekal
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
              child: Center(
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const AdminLoginPage()),
                    );
                  },
                  child: RichText(
                    text: const TextSpan(
                      style: TextStyle(fontSize: 14),
                      children: [
                        TextSpan(
                          text: "Are you admin? ",
                          style: TextStyle(color: Colors.grey),
                        ),
                        TextSpan(
                          text: "Sign in",
                          style: TextStyle(
                            color: AppTheme.malaysiaBlue,
                            fontWeight: FontWeight.w800,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _menuTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool enabled = true,
    Color iconColor = AppTheme.malaysiaBlue,
    Color textColor = Colors.black87,
  }) {
    final Color muted = Colors.grey.shade500;

    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(18),
      child: Opacity(
        opacity: enabled ? 1.0 : 0.55,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: const [
              BoxShadow(
                blurRadius: 10,
                color: Colors.black12,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              Icon(icon, color: enabled ? iconColor : muted),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: enabled ? textColor : muted,
                  ),
                ),
              ),
              Icon(
                enabled ? Icons.chevron_right : Icons.lock,
                color: enabled ? Colors.grey : muted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
