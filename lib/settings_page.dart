import 'package:flutter/material.dart';
import 'login_page.dart'; // Make sure this is imported!

class SettingsPage extends StatefulWidget {
  final bool isDarkMode; // We pass the theme state so it matches the dashboard

  const SettingsPage({super.key, required this.isDarkMode});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  // Mock settings state
  bool ledDisplayOn = true;
  bool soundBeepsOn = true;
  double filterLife = 0.85; // 85% remaining

  void _logout() {
    // This removes all previous screens and pushes the Login Page back to the front
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginPage()),
          (route) => false,
    );
  }

  void _resetFilter() {
    setState(() => filterLife = 1.0);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Filter life reset to 100%")),
    );
  }

  @override
  Widget build(BuildContext context) {
    // --- MATCH THE DIM SLATE PALETTE ---
    Color scaffoldBg = widget.isDarkMode ? const Color(0xFF131B26) : const Color(0xFFF5F7FA);
    Color cardBg = widget.isDarkMode ? const Color(0xFF1A2634) : Colors.white;
    Color textColorMain = widget.isDarkMode ? Colors.white : const Color(0xFF001D3D);
    Color textColorSec = widget.isDarkMode ? Colors.blueGrey.shade300 : Colors.grey.shade600;
    Color accentColor = widget.isDarkMode ? Colors.blueAccent.shade700 : const Color(0xFF004B87);

    return Scaffold(
      backgroundColor: scaffoldBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: textColorMain),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text("Device Settings", style: TextStyle(color: textColorMain, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        physics: const BouncingScrollPhysics(),
        children: [
          // --- HARDWARE SETTINGS SECTION ---
          Text("HARDWARE", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: textColorSec, letterSpacing: 1.5)),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)]),
            child: Column(
              children: [
                // Filter Life Indicator
                ListTile(
                  leading: Icon(Icons.filter_alt_outlined, color: accentColor),
                  title: Text("Filter Life", style: TextStyle(color: textColorMain, fontWeight: FontWeight.w600)),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 8),
                      LinearProgressIndicator(
                        value: filterLife,
                        backgroundColor: widget.isDarkMode ? Colors.blueGrey.shade800 : Colors.grey.shade200,
                        color: filterLife > 0.2 ? Colors.green : Colors.red,
                        minHeight: 6,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      const SizedBox(height: 4),
                      Text("${(filterLife * 100).toInt()}% Remaining", style: TextStyle(color: textColorSec, fontSize: 12)),
                    ],
                  ),
                  trailing: TextButton(
                    onPressed: _resetFilter,
                    child: Text("Reset", style: TextStyle(color: accentColor, fontWeight: FontWeight.bold)),
                  ),
                ),
                Divider(color: widget.isDarkMode ? Colors.blueGrey.shade800 : Colors.grey.shade200, height: 1),

                // LED Display Toggle
                SwitchListTile(
                  activeColor: accentColor,
                  secondary: Icon(Icons.lightbulb_outline, color: textColorMain),
                  title: Text("LED Display", style: TextStyle(color: textColorMain, fontWeight: FontWeight.w600)),
                  subtitle: Text("Turn off screen lights at night", style: TextStyle(color: textColorSec, fontSize: 12)),
                  value: ledDisplayOn,
                  onChanged: (val) => setState(() => ledDisplayOn = val),
                ),
                Divider(color: widget.isDarkMode ? Colors.blueGrey.shade800 : Colors.grey.shade200, height: 1),

                // Beep Sound Toggle
                SwitchListTile(
                  activeColor: accentColor,
                  secondary: Icon(Icons.volume_up_outlined, color: textColorMain),
                  title: Text("Notification Beeps", style: TextStyle(color: textColorMain, fontWeight: FontWeight.w600)),
                  subtitle: Text("Device sounds when changing modes", style: TextStyle(color: textColorSec, fontSize: 12)),
                  value: soundBeepsOn,
                  onChanged: (val) => setState(() => soundBeepsOn = val),
                ),
              ],
            ),
          ),

          const SizedBox(height: 30),

          // --- ACCOUNT SECTION ---
          Text("ACCOUNT", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: textColorSec, letterSpacing: 1.5)),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)]),
            child: ListTile(
              onTap: _logout,
              leading: const Icon(Icons.logout_rounded, color: Colors.redAccent),
              title: const Text("Log Out", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
              trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: Colors.redAccent),
            ),
          ),
        ],
      ),
    );
  }
}