import 'package:flutter/material.dart';
import 'database_helper.dart';
import 'login_page.dart';
import 'package:flutter/services.dart';
import 'settings_page.dart';

void main() {
  runApp(const PurisenseApp());
}

class PurisenseApp extends StatelessWidget {
  const PurisenseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const LoginPage(),
    );
  }
}

class AirScoreScreen extends StatefulWidget {
  const AirScoreScreen({super.key});

  @override
  State<AirScoreScreen> createState() => _AirScoreScreenState();
}

class _AirScoreScreenState extends State<AirScoreScreen> with SingleTickerProviderStateMixin {
  // --- APP STATE ---
  bool isAutoMode = true;
  bool isPowerOn = true;
  int fanSpeed = 1;
  bool isDarkMode = false; // Toggle only on this screen

  // LIVE SENSOR DATA
  double currentPM25 = 201.0;
  double currentPM10 = 207.0;
  // --- ANIMATION VARIABLES ---
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    // This creates a 1.5-second loop that smoothly goes in and out
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true); // Loops infinitely

    _pulseAnimation = CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOutSine,
    );
  }

  @override
  void dispose() {
    _pulseController.dispose(); // Always clean up animations!
    super.dispose();
  }

  final dbHelper = DatabaseHelper();

  // --- DYNAMIC UI LOGIC ---
  Color _getAQIColor(double pm25) {
    if (!isPowerOn) return Colors.grey;
    if (pm25 <= 12.0) return Colors.green;
    if (pm25 <= 35.4) return Colors.orange;
    if (pm25 <= 55.4) return Colors.deepOrange;
    if (pm25 <= 150.4) return Colors.red;
    return Colors.purple;
  }

  String _getAQIStatus(double pm25) {
    if (!isPowerOn) return "System Standby";
    if (pm25 <= 12.0) return "Air Quality is Excellent";
    if (pm25 <= 35.4) return "Air Quality is Fair";
    if (pm25 <= 150.4) return "Air’s looking dusty – filtering now!";
    return "Hazardous Air Detected!";
  }

  // --- BUTTON ACTIONS ---
  void _togglePower() async {
    setState(() => isPowerOn = !isPowerOn);

    if (isPowerOn) {
      await dbHelper.insertLog({
        'pm25': currentPM25,
        'pm10': currentPM10,
        'timestamp': DateTime.now().toIso8601String(),
      });
      _showSnackBar("Power ON - Data Logged");
    } else {
      _showSnackBar("Power OFF");
    }
  }

  void _setMode(bool auto) {
    if (!isPowerOn) return;
    setState(() => isAutoMode = auto);
  }

  void _setFanSpeed(int level) {
    if (!isPowerOn || isAutoMode) return;
    setState(() {
      fanSpeed = level;
    });
    HapticFeedback.lightImpact();
    _showSnackBar("Fan Speed set to Level $fanSpeed");
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(milliseconds: 800)),
    );
  }

  void _viewLogs() async {
    final logs = await dbHelper.queryAllLogs();
    if (!mounted) return;

    // Dim Slate theme for bottom sheet
    Color sheetBg = isDarkMode ? const Color(0xFF1A2634) : Colors.white;
    Color sheetText = isDarkMode ? Colors.white : Colors.black87;
    Color cardBg = isDarkMode ? const Color(0xFF233547) : Colors.grey.shade100;

    showModalBottomSheet(
      context: context,
      backgroundColor: sheetBg,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Recent Logs", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: sheetText)),
              const SizedBox(height: 10),
              Expanded(
                child: logs.isEmpty
                    ? Center(child: Text("No logs yet.", style: TextStyle(color: sheetText)))
                    : ListView.builder(
                  itemCount: logs.length,
                  itemBuilder: (context, index) {
                    final log = logs[index];
                    return Card(
                      elevation: 0,
                      color: cardBg,
                      margin: const EdgeInsets.symmetric(vertical: 5),
                      child: ListTile(
                        leading: Icon(Icons.history, color: sheetText),
                        title: Text("PM 2.5: ${log['pm25']}  |  PM 10: ${log['pm10']}", style: TextStyle(color: sheetText)),
                        subtitle: Text(log['timestamp'].toString().split('T').join(' ').substring(0, 19), style: TextStyle(color: Colors.grey)),
                      ),
                    );
                  },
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
    Color activeColor = _getAQIColor(currentPM25);

    // --- DIM SLATE MODE COLOR PALETTE ---
    Color scaffoldBg = isDarkMode ? const Color(0xFF131B26) : const Color(0xFFF5F7FA);
    Color mainContainerBg = isDarkMode ? const Color(0xFF1A2634) : Colors.white;
    Color textColorMain = isDarkMode ? Colors.white : const Color(0xFF001D3D);
    Color textColorSec = isDarkMode ? Colors.blueGrey.shade200 : Colors.grey.shade700;
    Color cardBg = isDarkMode ? const Color(0xFF233547) : Colors.white;
    Color inactiveCardBg = isDarkMode ? const Color(0xFF1D2C3D) : Colors.grey.shade100;

    return Scaffold(
      backgroundColor: scaffoldBg,
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 500),
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              activeColor.withValues(alpha: isDarkMode ? 0.15 : 0.2),
              scaffoldBg
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Action Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.wifi, color: isPowerOn ? Colors.green : Colors.grey, size: 20),
                        const SizedBox(width: 8),
                        Text(isPowerOn ? "Connected" : "Offline", style: TextStyle(color: textColorSec)),
                      ],
                    ),
                    Row(
                      children: [
                        // DIM MODE TOGGLE BUTTON
                        _iconButton(
                            isDarkMode ? Icons.wb_sunny : Icons.nightlight_round,
                            "Theme",
                            cardBg,
                            textColorMain,
                            onTap: () => setState(() => isDarkMode = !isDarkMode)
                        ),
                        const SizedBox(width: 10),
                        _iconButton(Icons.history, "Logs", cardBg, textColorMain, onTap: _viewLogs),
                        const SizedBox(width: 10),
                        _iconButton(
                            Icons.settings_outlined,
                            "Settings",
                            cardBg,
                            textColorMain,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => SettingsPage(isDarkMode: isDarkMode),
                                ),
                              );
                            }
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("PuriSense", style: TextStyle(fontSize: 16, color: textColorSec, letterSpacing: 1.5)),
                    Text("Room 1", style: TextStyle(fontSize: 36, fontWeight: FontWeight.w900, color: textColorMain)),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: mainContainerBg,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(40)),
                    boxShadow: [BoxShadow(color: isDarkMode ? Colors.black26 : Colors.black12, blurRadius: 20, offset: const Offset(0, -5))],
                  ),
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      children: [
                        const SizedBox(height: 30),

                        // Status Text
                        Text(
                          _getAQIStatus(currentPM25),
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: activeColor),
                        ),

                        const SizedBox(height: 20),

                        // --- TEMPORARY TEST SLIDER ---
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 40),
                          child: Column(
                            children: [
                              Slider(
                                value: currentPM25,
                                min: 0,
                                max: 250,
                                activeColor: activeColor,
                                inactiveColor: isDarkMode ? Colors.blueGrey.shade700 : Colors.grey.shade300,
                                onChanged: isPowerOn ? (value) {
                                  setState(() {
                                    currentPM25 = double.parse(value.toStringAsFixed(1));
                                  });
                                } : null,
                              ),
                              Text("Drag to simulate PM 2.5 levels", style: TextStyle(fontSize: 12, color: textColorSec)),
                            ],
                          ),
                        ),

                        const SizedBox(height: 30),

                        // Sensor Cards
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _pmCard("PM 2.5", currentPM25.toString(), activeColor, cardBg, inactiveCardBg, textColorMain, textColorSec),
                            _pmCard("PM 10", currentPM10.toString(), Colors.blueGrey, cardBg, inactiveCardBg, textColorMain, textColorSec),
                          ],
                        ),

                        const SizedBox(height: 40),

                        // Power Button
// Power Button (Breathing Animation)
                        AnimatedBuilder(
                            animation: _pulseAnimation,
                            builder: (context, child) {
                              // Only pulse if the power is actually ON
                              double pulse = isPowerOn ? _pulseAnimation.value : 0.0;

                              return GestureDetector(
                                onTap: () {
                                  HapticFeedback.mediumImpact(); // A slightly heavier click for the main power
                                  _togglePower();
                                },
                                child: Container(
                                  height: 90,
                                  width: 90,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: isPowerOn ? activeColor : cardBg,
                                    boxShadow: isPowerOn
                                        ? [
                                      BoxShadow(
                                        color: activeColor.withOpacity(0.4 + (pulse * 0.3)), // Opacity shifts
                                        blurRadius: 20 + (pulse * 15), // Blur expands
                                        spreadRadius: 5 + (pulse * 8), // Shadow grows outward
                                      )
                                    ]
                                        : [BoxShadow(color: isDarkMode ? Colors.black12 : Colors.black12, blurRadius: 10)],
                                    border: Border.all(color: isPowerOn ? activeColor : (isDarkMode ? Colors.blueGrey.shade800 : Colors.grey.shade300), width: 2),
                                  ),
                                  child: Icon(
                                      Icons.power_settings_new_rounded,
                                      size: 45,
                                      color: isPowerOn ? Colors.white : textColorSec
                                  ),
                                ),
                              );
                            }
                        ),
                        const SizedBox(height: 15),
                        Text("POWER", style: TextStyle(fontWeight: FontWeight.bold, color: textColorSec, letterSpacing: 1.2)),

                        const SizedBox(height: 40),

                        // Grid of Control Buttons
// Grid of Control Buttons
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 30),
                          child: Column(
                            children: [
                              // ROW 1: The Mode Selector (Always Accessible)
                              Row(
                                children: [
                                  _controlButton("Auto Mode", Icons.hdr_auto_rounded, isActive: isAutoMode, onTap: () {
                                    HapticFeedback.lightImpact();
                                    _setMode(true);
                                  }, isDarkMode: isDarkMode),
                                  const SizedBox(width: 15),
                                  _controlButton("Manual", Icons.pan_tool_rounded, isActive: !isAutoMode, onTap: () {
                                    HapticFeedback.lightImpact();
                                    _setMode(false);
                                  }, isDarkMode: isDarkMode),
                                ],
                              ),

                              const SizedBox(height: 15),

                              // ROW 2 & 3: Manual Controls (Locked & Dimmed if Auto Mode is ON)
// ROW 2 & 3: Manual Controls (Locked & Dimmed if Auto Mode is ON)
                              AnimatedOpacity(
                                duration: const Duration(milliseconds: 300),
                                opacity: isAutoMode ? 0.3 : 1.0, // Dims to 30% visibility when Auto is on
                                child: IgnorePointer(
                                  ignoring: isAutoMode, // Physically blocks taps when Auto is on
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.only(left: 10, bottom: 8),
                                        child: Text("FAN SPEED", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: textColorSec, letterSpacing: 1.2)),
                                      ),
                                      // The new Sliding Fan Control
                                      _buildFanSlider(isDarkMode),

                                      const SizedBox(height: 20),

                                      // Timer Button (Spans full width)
                                      Row(
                                        children: [
                                          _controlButton("Set Sleep Timer", Icons.timer_outlined, isActive: false, onTap: () {
                                            HapticFeedback.lightImpact();
                                            _showSnackBar("Timer set for 1 hour");
                                          }, isDarkMode: isDarkMode),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- REUSABLE WIDGETS ---

  Widget _iconButton(IconData icon, String label, Color bgColor, Color iconColor, {VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap ?? () => _showSnackBar("Opening $label..."),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 5)],
        ),
        child: Icon(icon, color: iconColor, size: 22),
      ),
    );
  }

  Widget _pmCard(String label, String value, Color indicatorColor, Color activeBg, Color inactiveBg, Color textColor, Color secTextColor) {
    return Container(
      width: 150,
      padding: const EdgeInsets.symmetric(vertical: 25, horizontal: 15),
      decoration: BoxDecoration(
        color: isPowerOn ? activeBg : inactiveBg,
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: isPowerOn ? indicatorColor.withValues(alpha: 0.3) : Colors.transparent, width: 2),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 5))],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 10, height: 10,
                decoration: BoxDecoration(shape: BoxShape.circle, color: isPowerOn ? indicatorColor : Colors.grey),
              ),
              const SizedBox(width: 8),
              Text(label, style: TextStyle(fontSize: 16, color: secTextColor, fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(isPowerOn ? value : "--", style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: textColor)),
              const SizedBox(width: 4),
              Text("µg", style: TextStyle(fontSize: 14, color: secTextColor, fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _controlButton(String text, IconData icon, {bool isActive = false, required VoidCallback onTap, required bool isDarkMode}) {
    // Premium Smart Home Aesthetic Colors
    Color activeBg = isDarkMode ? Colors.blueAccent.shade100 : const Color(0xFF004B87);
    Color inactiveBg = isDarkMode ? const Color(0xFF233547) : Colors.white;

    Color activeIconColor = isDarkMode ? const Color(0xFF131B26) : Colors.white;
    Color inactiveIconColor = isDarkMode ? Colors.blueGrey.shade300 : Colors.grey.shade500;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          // Triggers a subtle, premium vibration on the phone
          HapticFeedback.lightImpact();
          onTap();
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(vertical: 20), // Slightly taller for better touch targets
          decoration: BoxDecoration(
            color: isActive ? activeBg : inactiveBg,
            borderRadius: BorderRadius.circular(24), // Smoother, rounder corners (Squircles)
            border: Border.all(
              color: isActive ? Colors.transparent : (isDarkMode ? Colors.white10 : Colors.black.withOpacity(0.05)),
              width: 1.5,
            ),
            boxShadow: isActive
                ? [
              BoxShadow(
                  color: activeBg.withOpacity(0.4),
                  blurRadius: 15,
                  offset: const Offset(0, 8)
              )
            ]
                : [
              const BoxShadow(
                  color: Colors.black12,
                  blurRadius: 8,
                  offset: Offset(0, 3)
              )
            ],
          ),
          child: Column(
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: Icon(
                    icon,
                    key: ValueKey<bool>(isActive), // Forces animation when state changes
                    color: isActive ? activeIconColor : inactiveIconColor,
                    size: 32
                ),
              ),
              const SizedBox(height: 12),
              Text(
                text,
                style: TextStyle(
                  color: isActive ? activeIconColor : inactiveIconColor,
                  fontWeight: isActive ? FontWeight.w800 : FontWeight.w600,
                  letterSpacing: 0.5,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  // A condensed version of the control button to fit 3 in a row
  // --- PREMIUM SLIDING FAN CONTROL ---
// --- PREMIUM SLIDING FAN CONTROL ---
  Widget _buildFanSlider(bool isDarkMode) {
    Color trackBg = isDarkMode ? const Color(0xFF233547) : Colors.grey.shade200;
    Color thumbBg = isDarkMode ? Colors.blueAccent.shade700 : const Color(0xFF001D3D);
    Color activeText = Colors.white;
    Color inactiveText = isDarkMode ? Colors.blueGrey.shade300 : Colors.grey.shade600;

    // Map the fan speed (1, 2, 3) to horizontal alignments (-1.0, 0.0, 1.0)
    Alignment thumbAlignment = Alignment.centerLeft;
    if (fanSpeed == 2) thumbAlignment = Alignment.center;
    if (fanSpeed == 3) thumbAlignment = Alignment.centerRight;

    return Container(
      height: 55,
      decoration: BoxDecoration(
        color: trackBg,
        borderRadius: BorderRadius.circular(30),
        // Removed the invalid boxShadow from here! The background color is enough.
      ),
      child: Stack(
        children: [
          // The Sliding Thumb
          AnimatedAlign(
            alignment: thumbAlignment,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
            child: FractionallySizedBox(
              widthFactor: 0.333, // Takes up exactly 1/3 of the track
              heightFactor: 1.0,
              child: Container(
                decoration: BoxDecoration(
                  color: thumbBg,
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 6, offset: const Offset(0, 3))],
                ),
              ),
            ),
          ),
          // The Tap Zones and Text
          Row(
            children: [
              _sliderTapZone(1, "Lvl 1", activeText, inactiveText),
              _sliderTapZone(2, "Lvl 2", activeText, inactiveText),
              _sliderTapZone(3, "Lvl 3", activeText, inactiveText),
            ],
          ),
        ],
      ),
    );
  }
  // Helper for the tap zones inside the slider
  Widget _sliderTapZone(int level, String text, Color activeColor, Color inactiveColor) {
    bool isSelected = (fanSpeed == level);
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _setFanSpeed(level),
        child: Center(
          child: AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 200),
            style: TextStyle(
              color: isSelected ? activeColor : inactiveColor,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
              fontFamily: 'Roboto', // Matches default system font
              fontSize: 14,
            ),
            child: Text(text),
          ),
        ),
      ),
    );
  }
}