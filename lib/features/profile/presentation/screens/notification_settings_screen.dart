import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() => _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState extends State<NotificationSettingsScreen> {
  // Push Notification Settings
  bool _pushEnabled = true;
  bool _bookingUpdates = true;
  bool _promotions = true;
  bool _reminders = true;
  bool _reviewReplies = true;
  bool _systemUpdates = false;

  // Email Notification Settings
  bool _emailEnabled = true;
  bool _emailBookings = true;
  bool _emailPromotions = false;
  bool _emailNewsletter = true;

  // Reminder Settings
  String _reminderTime = '1 day before';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => context.pop(),
        ),
        title: const Text(
          'Notification Settings',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Push Notifications Section
            _buildSectionHeader('Push Notifications', Icons.notifications_active),
            const SizedBox(height: 12),
            _buildSettingsCard([
              _buildMainSwitch(
                'Enable Push Notifications',
                'Receive notifications on your device',
                _pushEnabled,
                (value) => setState(() {
                  _pushEnabled = value;
                  if (!value) {
                    _bookingUpdates = false;
                    _promotions = false;
                    _reminders = false;
                    _reviewReplies = false;
                    _systemUpdates = false;
                  }
                }),
              ),
              if (_pushEnabled) ...[
                const Divider(color: Colors.white12, height: 1),
                _buildSubSwitch(
                  'Booking Updates',
                  'Confirmations, cancellations, changes',
                  Icons.calendar_today,
                  _bookingUpdates,
                  (value) => setState(() => _bookingUpdates = value),
                ),
                _buildSubSwitch(
                  'Promotions & Offers',
                  'Special deals and discounts',
                  Icons.local_offer,
                  _promotions,
                  (value) => setState(() => _promotions = value),
                ),
                _buildSubSwitch(
                  'Reminders',
                  'Upcoming activity reminders',
                  Icons.alarm,
                  _reminders,
                  (value) => setState(() => _reminders = value),
                ),
                _buildSubSwitch(
                  'Review Replies',
                  'When hosts reply to your reviews',
                  Icons.star,
                  _reviewReplies,
                  (value) => setState(() => _reviewReplies = value),
                ),
                _buildSubSwitch(
                  'System Updates',
                  'App updates and announcements',
                  Icons.info,
                  _systemUpdates,
                  (value) => setState(() => _systemUpdates = value),
                ),
              ],
            ]),

            const SizedBox(height: 24),

            // Email Notifications Section
            _buildSectionHeader('Email Notifications', Icons.email),
            const SizedBox(height: 12),
            _buildSettingsCard([
              _buildMainSwitch(
                'Enable Email Notifications',
                'Receive updates via email',
                _emailEnabled,
                (value) => setState(() {
                  _emailEnabled = value;
                  if (!value) {
                    _emailBookings = false;
                    _emailPromotions = false;
                    _emailNewsletter = false;
                  }
                }),
              ),
              if (_emailEnabled) ...[
                const Divider(color: Colors.white12, height: 1),
                _buildSubSwitch(
                  'Booking Confirmations',
                  'Receive booking details via email',
                  Icons.receipt_long,
                  _emailBookings,
                  (value) => setState(() => _emailBookings = value),
                ),
                _buildSubSwitch(
                  'Promotional Emails',
                  'Deals and special offers',
                  Icons.percent,
                  _emailPromotions,
                  (value) => setState(() => _emailPromotions = value),
                ),
                _buildSubSwitch(
                  'Newsletter',
                  'Weekly heritage stories and tips',
                  Icons.newspaper,
                  _emailNewsletter,
                  (value) => setState(() => _emailNewsletter = value),
                ),
              ],
            ]),

            const SizedBox(height: 24),

            // Reminder Timing Section
            _buildSectionHeader('Reminder Timing', Icons.schedule),
            const SizedBox(height: 12),
            _buildSettingsCard([
              _buildDropdownTile(
                'Activity Reminder',
                'When to remind you about upcoming activities',
                _reminderTime,
                ['30 minutes before', '1 hour before', '3 hours before', '1 day before', '2 days before'],
                (value) => setState(() => _reminderTime = value!),
              ),
            ]),

            const SizedBox(height: 24),

            // Quiet Hours Section
            _buildSectionHeader('Quiet Hours', Icons.do_not_disturb_on),
            const SizedBox(height: 12),
            _buildSettingsCard([
              _buildQuietHoursTile(),
            ]),

            const SizedBox(height: 32),

            // Reset Button
            Center(
              child: TextButton.icon(
                onPressed: _resetToDefaults,
                icon: const Icon(Icons.refresh, color: Colors.grey),
                label: const Text(
                  'Reset to Defaults',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFFD4AF37), size: 20),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildSettingsCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Column(children: children),
    );
  }

  Widget _buildMainSwitch(
    String title,
    String subtitle,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return SwitchListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      title: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          color: Colors.grey[400],
          fontSize: 12,
        ),
      ),
      value: value,
      onChanged: onChanged,
      activeTrackColor: const Color(0xFFD4AF37),
      inactiveTrackColor: Colors.grey[700],
    );
  }

  Widget _buildSubSwitch(
    String title,
    String subtitle,
    IconData icon,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: const Color(0xFFD4AF37).withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: const Color(0xFFD4AF37), size: 18),
      ),
      title: Text(
        title,
        style: const TextStyle(color: Colors.white, fontSize: 14),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(color: Colors.grey[500], fontSize: 11),
      ),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeTrackColor: const Color(0xFFD4AF37),
        inactiveTrackColor: Colors.grey[700],
      ),
    );
  }

  Widget _buildDropdownTile(
    String title,
    String subtitle,
    String currentValue,
    List<String> options,
    ValueChanged<String?> onChanged,
  ) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      title: Text(
        title,
        style: const TextStyle(color: Colors.white),
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Text(
          subtitle,
          style: TextStyle(color: Colors.grey[500], fontSize: 11),
        ),
      ),
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: const Color(0xFFD4AF37).withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(8),
        ),
        child: DropdownButton<String>(
          value: currentValue,
          items: options.map((option) => DropdownMenuItem(
            value: option,
            child: Text(
              option,
              style: const TextStyle(color: Color(0xFFD4AF37), fontSize: 13),
            ),
          )).toList(),
          onChanged: onChanged,
          underline: const SizedBox(),
          dropdownColor: const Color(0xFF2D2D44),
          icon: const Icon(Icons.arrow_drop_down, color: Color(0xFFD4AF37)),
        ),
      ),
    );
  }

  Widget _buildQuietHoursTile() {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      title: const Text(
        'Do Not Disturb',
        style: TextStyle(color: Colors.white),
      ),
      subtitle: Text(
        'No notifications during quiet hours',
        style: TextStyle(color: Colors.grey[500], fontSize: 11),
      ),
      trailing: TextButton(
        onPressed: _showQuietHoursDialog,
        child: const Text(
          '10 PM - 7 AM',
          style: TextStyle(
            color: Color(0xFFD4AF37),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  void _showQuietHoursDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Set Quiet Hours',
          style: TextStyle(color: Colors.white),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildTimePicker('Start Time', '10:00 PM'),
            const SizedBox(height: 16),
            _buildTimePicker('End Time', '7:00 AM'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Quiet hours updated'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFD4AF37),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Save', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildTimePicker(String label, String time) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.white70)),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            time,
            style: const TextStyle(
              color: Color(0xFFD4AF37),
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  void _resetToDefaults() {
    setState(() {
      _pushEnabled = true;
      _bookingUpdates = true;
      _promotions = true;
      _reminders = true;
      _reviewReplies = true;
      _systemUpdates = false;
      _emailEnabled = true;
      _emailBookings = true;
      _emailPromotions = false;
      _emailNewsletter = true;
      _reminderTime = '1 day before';
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Settings reset to defaults'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
