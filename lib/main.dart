import 'dart:async';
import 'dart:math';
import 'dart:ui';
import 'dart:io';

import 'package:animate_do/animate_do.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:file_picker/file_picker.dart'; // REAL FILE PICKER
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

// =============================================================================
// 1. CONFIGURATION & THEME
// =============================================================================

class AppColors {
  // Dark Theme
  static const Color primary = Color(0xFF6C63FF);
  static const Color secondary = Color(0xFF00D2FF);
  static const Color bgDark = Color(0xFF050511);
  static const Color surfaceDark = Color(0xFF151528);

  // Light Theme
  static const Color bgLight = Color(0xFFF4F6F9);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color textLight = Color(0xFF1A1A2E);

  // Accents
  static const Color accentRed = Color(0xFFFF4B4B);
  static const Color accentGreen = Color(0xFF00FFC2);
  static const Color accentOrange = Color(0xFFFFB74D);
}

class ThemeProvider extends ChangeNotifier {
  bool _isDark = true;
  bool get isDark => _isDark;

  void toggleTheme() {
    _isDark = !_isDark;
    notifyListeners();
  }

  ThemeData get currentTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: _isDark ? Brightness.dark : Brightness.light,
      scaffoldBackgroundColor: _isDark ? AppColors.bgDark : AppColors.bgLight,
      primaryColor: AppColors.primary,
      textTheme: GoogleFonts.outfitTextTheme(
          _isDark ? ThemeData.dark().textTheme : ThemeData.light().textTheme),
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: _isDark ? Brightness.dark : Brightness.light,
        surface: _isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
      ),
    );
  }
}

// =============================================================================
// 2. DATA MODELS
// =============================================================================

enum RiskLevel { low, medium, high, critical }

enum Sender { user, ai }

class Transaction {
  final String id;
  final String date;
  final String description;
  final double amount;
  final String category;
  final RiskLevel riskLevel;
  final String aiExplanation;

  Transaction({
    required this.id,
    required this.date,
    required this.description,
    required this.amount,
    required this.category,
    this.riskLevel = RiskLevel.low,
    this.aiExplanation = '',
  });
}

class ChatMessage {
  final String text;
  final Sender sender;
  final DateTime timestamp;
  ChatMessage(
      {required this.text, required this.sender, required this.timestamp});
}

// =============================================================================
// 3. APP STATE (LOGIC CENTER)
// =============================================================================

class AppProvider extends ChangeNotifier {
  // User Profile
  String _userName = "Alex";
  double _totalBalance = 12450.80;
  bool _isPrivacyMode = false;
  int _financialHealthScore = 720; // Gamification Score

  // Data
  List<Transaction> _transactions = [
    Transaction(
        id: '1',
        date: 'Today',
        description: 'Netflix Premium',
        amount: 19.99,
        category: 'Sub',
        riskLevel: RiskLevel.low),
    Transaction(
        id: '2',
        date: 'Yesterday',
        description: 'Unknown Merch NY',
        amount: 450.00,
        category: 'General',
        riskLevel: RiskLevel.medium,
        aiExplanation: 'Merchant ID unfamiliar. Location mismatch.'),
    Transaction(
        id: '3',
        date: 'Jan 10',
        description: 'Comcast Internet',
        amount: 120.00,
        category: 'Bill',
        riskLevel: RiskLevel.low),
  ];

  final List<ChatMessage> _messages = [
    ChatMessage(
        text:
            "Hello! I'm Parallax. I've analyzed your uploaded statements. Ask me about your spending!",
        sender: Sender.ai,
        timestamp: DateTime.now()),
  ];

  // Upload Logic
  String? _uploadedFileName;
  bool _isUploading = false;
  double _uploadProgress = 0.0;

  // Getters
  String get userName => _userName;
  double get totalBalance => _totalBalance;
  bool get isPrivacyMode => _isPrivacyMode;
  List<Transaction> get transactions => _transactions;
  List<ChatMessage> get messages => _messages;
  bool get isUploading => _isUploading;
  double get uploadProgress => _uploadProgress;
  String? get uploadedFileName => _uploadedFileName;
  int get healthScore => _financialHealthScore;

  // Actions
  void setUserName(String name) {
    _userName = name;
    notifyListeners();
  }

  void togglePrivacy() {
    _isPrivacyMode = !_isPrivacyMode;
    notifyListeners();
  }

  // --- REAL FILE PICKER ---
  Future<void> pickAndUploadFile() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'png', 'jpeg'],
      );

      if (result != null) {
        _isUploading = true;
        _uploadProgress = 0.0;
        _uploadedFileName = result.files.single.name;
        notifyListeners();

        // Simulate AI Parsing Progress
        for (int i = 0; i <= 10; i++) {
          await Future.delayed(const Duration(milliseconds: 200));
          _uploadProgress = i / 10;
          notifyListeners();
        }

        // Add Mock Parsed Data
        _transactions.insert(
            0,
            Transaction(
              id: 'UPLOAD_${Random().nextInt(999)}',
              date: 'Parsed Just Now',
              description: 'Apple Store',
              amount: 1299.00,
              category: 'Shopping',
              riskLevel: RiskLevel.high,
              aiExplanation:
                  'High value purchase detected from uploaded statement.',
            ));

        _totalBalance -= 1299.00;
        _financialHealthScore -= 15; // Drop score due to high spending

        _isUploading = false;
        notifyListeners();
      }
    } catch (e) {
      debugPrint("File picker error: $e");
      _isUploading = false;
      notifyListeners();
    }
  }

  // --- CHAT BOT ---
  Future<void> sendMessage(String text) async {
    _messages.add(ChatMessage(
        text: text, sender: Sender.user, timestamp: DateTime.now()));
    notifyListeners();
    await Future.delayed(const Duration(milliseconds: 800)); // Thinking delay

    String response = "I can visualize that for you. Check the Analytics tab.";
    if (text.toLowerCase().contains("score"))
      response =
          "Your Financial Health Score is $_financialHealthScore. It dropped recently due to the Apple Store purchase.";
    if (text.toLowerCase().contains("fraud"))
      response =
          "I flagged the 'Unknown Merch' transaction because the location doesn't match your history.";

    _messages.add(ChatMessage(
        text: response, sender: Sender.ai, timestamp: DateTime.now()));
    notifyListeners();
  }

  // --- FRAUD CHECK ---
  Stream<String> runFraudCheck() async* {
    yield "Scanning ${_transactions.length} Transactions...";
    await Future.delayed(const Duration(milliseconds: 1000));
    yield "Cross-referencing Global Blacklists...";
    await Future.delayed(const Duration(milliseconds: 1000));
    yield "Analyzing Spending Patterns...";
    await Future.delayed(const Duration(milliseconds: 1000));
    yield "Done. 1 High Risk Transaction Found.";
  }
}

// =============================================================================
// 4. UI COMPONENTS
// =============================================================================

class GlassCard extends StatelessWidget {
  final Widget child;
  final double padding;
  final VoidCallback? onTap;
  final Color? color;

  const GlassCard(
      {super.key,
      required this.child,
      this.padding = 16.0,
      this.onTap,
      this.color});

  @override
  Widget build(BuildContext context) {
    final isDark = Provider.of<ThemeProvider>(context).isDark;
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            padding: EdgeInsets.all(padding),
            decoration: BoxDecoration(
              color: color ??
                  (isDark
                      ? Colors.white.withOpacity(0.05)
                      : Colors.white.withOpacity(0.85)),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                  color: isDark
                      ? Colors.white.withOpacity(0.1)
                      : Colors.grey.withOpacity(0.2)),
              boxShadow: isDark
                  ? []
                  : [
                      BoxShadow(
                          color: Colors.black12,
                          blurRadius: 10,
                          offset: const Offset(0, 5))
                    ],
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

class PrivacyBlur extends StatelessWidget {
  final Widget child;
  const PrivacyBlur({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final active = Provider.of<AppProvider>(context).isPrivacyMode;
    return ImageFiltered(
      imageFilter:
          ImageFilter.blur(sigmaX: active ? 8 : 0, sigmaY: active ? 8 : 0),
      child: child,
    );
  }
}

// PARTICLE BACKGROUND
class ParticleBackground extends StatefulWidget {
  final Widget child;
  const ParticleBackground({super.key, required this.child});
  @override
  State<ParticleBackground> createState() => _ParticleBackgroundState();
}

class _ParticleBackgroundState extends State<ParticleBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final List<Particle> _particles = [];

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(vsync: this, duration: const Duration(seconds: 15))
          ..repeat();
    for (int i = 0; i < 15; i++) _particles.add(Particle(Random()));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Provider.of<ThemeProvider>(context).isDark;
    return Stack(
      children: [
        Container(color: isDark ? AppColors.bgDark : AppColors.bgLight),
        Positioned.fill(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) => CustomPaint(
                painter:
                    ParticlePainter(_particles, _controller.value, isDark)),
          ),
        ),
        widget.child,
      ],
    );
  }
}

class Particle {
  late double x, y, size, speed;
  late Color color;
  Particle(Random r) {
    x = r.nextDouble();
    y = r.nextDouble();
    size = r.nextDouble() * 3 + 1;
    speed = r.nextDouble() * 0.001 + 0.0005;
    color = [AppColors.primary, AppColors.secondary, Colors.purple]
        .elementAt(r.nextInt(3));
  }
  void update() {
    y -= speed;
    if (y < 0) y = 1.0;
  }
}

class ParticlePainter extends CustomPainter {
  final List<Particle> particles;
  final double progress;
  final bool isDark;
  ParticlePainter(this.particles, this.progress, this.isDark);
  @override
  void paint(Canvas canvas, Size size) {
    for (var p in particles) {
      p.update();
      final paint = Paint()..color = p.color.withOpacity(isDark ? 0.2 : 0.1);
      canvas.drawCircle(
          Offset(p.x * size.width, p.y * size.height), p.size, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => true;
}

// =============================================================================
// 5. MAIN ENTRY & NAVIGATION
// =============================================================================

void main() {
  SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(statusBarColor: Colors.transparent));
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => AppProvider()),
      ],
      child: const ParallaxApp(),
    ),
  );
}

class ParallaxApp extends StatelessWidget {
  const ParallaxApp({super.key});
  @override
  Widget build(BuildContext context) {
    final theme = Provider.of<ThemeProvider>(context).currentTheme;
    return MaterialApp(
      title: 'Parallax AI',
      debugShowCheckedModeBanner: false,
      theme: theme,
      home: const SplashScreen(),
    );
  }
}

// --- SPLASH ---
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Timer(
        const Duration(seconds: 3),
        () => Navigator.pushReplacement(
            context, MaterialPageRoute(builder: (_) => const AuthScreen())));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ParticleBackground(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ZoomIn(
                  child: Container(
                      height: 120,
                      width: 120,
                      decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                              colors: [AppColors.primary, AppColors.secondary]),
                          boxShadow: [
                            BoxShadow(
                                color: AppColors.primary.withOpacity(0.5),
                                blurRadius: 40)
                          ]),
                      child: const Icon(FontAwesomeIcons.fingerprint,
                          size: 60, color: Colors.white))),
              const SizedBox(height: 20),
              FadeInUp(
                  child: Text("PARALLAX",
                      style: GoogleFonts.audiowide(
                          fontSize: 40, letterSpacing: 5))),
            ],
          ),
        ),
      ),
    );
  }
}

// --- AUTH ---
class AuthScreen extends StatelessWidget {
  const AuthScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ParticleBackground(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text("Welcome Back",
                  style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
              const SizedBox(height: 40),
              GlassCard(
                  child: const TextField(
                      decoration: InputDecoration(
                          prefixIcon: Icon(Icons.email),
                          hintText: "Email",
                          border: InputBorder.none))),
              const SizedBox(height: 16),
              GlassCard(
                  child: const TextField(
                      obscureText: true,
                      decoration: InputDecoration(
                          prefixIcon: Icon(Icons.lock),
                          hintText: "Password",
                          border: InputBorder.none))),
              const SizedBox(height: 30),
              GestureDetector(
                onTap: () => Navigator.pushReplacement(context,
                    MaterialPageRoute(builder: (_) => const MainNavWrapper())),
                child: Container(
                    height: 55,
                    decoration: BoxDecoration(
                        gradient: const LinearGradient(
                            colors: [AppColors.primary, AppColors.secondary]),
                        borderRadius: BorderRadius.circular(15)),
                    child: const Center(
                        child: Text("Secure Login",
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 16)))),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- NAV WRAPPER ---
class MainNavWrapper extends StatefulWidget {
  const MainNavWrapper({super.key});
  @override
  State<MainNavWrapper> createState() => _MainNavWrapperState();
}

class _MainNavWrapperState extends State<MainNavWrapper> {
  int _idx = 0;
  final List<Widget> _screens = [
    const HomeScreen(),
    const AIAssistantScreen(),
    const UploadScreen(),
    const AnalyticsScreen(),
    const SubscriptionScreen()
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: ParticleBackground(child: _screens[_idx]),
      bottomNavigationBar: GlassCard(
        padding: 0,
        child: BottomNavigationBar(
          currentIndex: _idx,
          onTap: (i) => setState(() => _idx = i),
          backgroundColor: Colors.transparent,
          elevation: 0,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: AppColors.secondary,
          unselectedItemColor: Colors.grey,
          showUnselectedLabels: false,
          items: const [
            BottomNavigationBarItem(
                icon: Icon(Icons.dashboard_rounded), label: 'Home'),
            BottomNavigationBarItem(
                icon: Icon(FontAwesomeIcons.robot), label: 'AI'),
            BottomNavigationBarItem(
                icon: Icon(Icons.add_circle, size: 40), label: 'Add'),
            BottomNavigationBarItem(
                icon: Icon(Icons.timelapse), label: 'Future'),
            BottomNavigationBarItem(
                icon: Icon(Icons.subscriptions), label: 'Subs'),
          ],
        ),
      ),
    );
  }
}

// =============================================================================
// 6. FEATURES
// =============================================================================

// --- HOME ---
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text("Hello, ${provider.userName}",
                      style: const TextStyle(color: Colors.grey)),
                  const Text("Financial Health",
                      style:
                          TextStyle(fontSize: 24, fontWeight: FontWeight.bold))
                ]),
                IconButton(
                    icon: Icon(provider.isPrivacyMode
                        ? Icons.visibility_off
                        : Icons.visibility),
                    onPressed: () => provider.togglePrivacy()),
              ],
            ),
            const SizedBox(height: 20),

            // Health Score Gauge
            PrivacyBlur(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    height: 150,
                    width: 150,
                    child: PieChart(PieChartData(
                      sections: [
                        PieChartSectionData(
                            value: provider.healthScore.toDouble(),
                            color: provider.healthScore > 700
                                ? Colors.greenAccent
                                : Colors.orange,
                            radius: 15,
                            showTitle: false),
                        PieChartSectionData(
                            value: 850 - provider.healthScore.toDouble(),
                            color: Colors.grey.withOpacity(0.2),
                            radius: 15,
                            showTitle: false),
                      ],
                      startDegreeOffset: 270,
                      sectionsSpace: 0,
                      centerSpaceRadius: 60,
                    )),
                  ),
                  Column(children: [
                    Text("${provider.healthScore}",
                        style: const TextStyle(
                            fontSize: 32, fontWeight: FontWeight.bold)),
                    const Text("Excellent",
                        style:
                            TextStyle(color: Colors.greenAccent, fontSize: 12))
                  ]),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Balance Card
            FadeInDown(
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                    gradient: const LinearGradient(
                        colors: [AppColors.primary, Color(0xFF4527A0)]),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                          color: AppColors.primary.withOpacity(0.4),
                          blurRadius: 20)
                    ]),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Total Balance",
                          style: TextStyle(color: Colors.white70)),
                      const SizedBox(height: 8),
                      PrivacyBlur(
                          child: Text(
                              "\$${NumberFormat("#,##0.00").format(provider.totalBalance)}",
                              style: const TextStyle(
                                  fontSize: 36,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white)))
                    ]),
              ),
            ),
            const SizedBox(height: 20),

            // Actions
            SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(children: [
                  _actionButton(
                      "Scan Receipt",
                      Icons.camera_alt,
                      Colors.blue,
                      () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const ScanReceiptScreen()))),
                  _actionButton(
                      "Fraud Check",
                      Icons.shield,
                      Colors.red,
                      () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const FraudCheckScreen()))),
                  _actionButton(
                      "Theme",
                      Icons.palette,
                      Colors.purple,
                      () => Provider.of<ThemeProvider>(context, listen: false)
                          .toggleTheme()),
                ])),
            const SizedBox(height: 20),

            // Transactions
            const Align(
                alignment: Alignment.centerLeft,
                child: Text("Recent Activity",
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
            const SizedBox(height: 10),
            PrivacyBlur(
                child: Column(
                    children: provider.transactions
                        .map((t) => _txTile(context, t))
                        .toList())),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  Widget _actionButton(
      String label, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
          margin: const EdgeInsets.only(right: 12),
          width: 100,
          height: 90,
          decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: color.withOpacity(0.3))),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(icon, color: color),
            const SizedBox(height: 8),
            Text(label,
                style: TextStyle(
                    color: color, fontSize: 11, fontWeight: FontWeight.bold))
          ])),
    );
  }

  Widget _txTile(BuildContext context, Transaction t) {
    return Container(
        margin: const EdgeInsets.only(bottom: 10),
        child: GlassCard(
            padding: 12,
            child: Row(children: [
              CircleAvatar(
                  backgroundColor: t.riskLevel == RiskLevel.high
                      ? Colors.red.withOpacity(0.2)
                      : Colors.white10,
                  child: Icon(
                      t.riskLevel == RiskLevel.high
                          ? Icons.warning
                          : Icons.shopping_bag,
                      color: t.riskLevel == RiskLevel.high
                          ? Colors.red
                          : Colors.grey)),
              const SizedBox(width: 12),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text(t.description,
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    Text(t.date,
                        style:
                            const TextStyle(fontSize: 12, color: Colors.grey))
                  ])),
              Text("-\$${t.amount.toStringAsFixed(2)}",
                  style: const TextStyle(fontWeight: FontWeight.bold))
            ])));
  }
}

// --- REAL UPLOAD SCREEN ---
class UploadScreen extends StatelessWidget {
  const UploadScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Text("Upload Statement",
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            const Text(
                "Upload PDF/Images from Gallery. AI will parse & detect fraud.",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey)),
            const Spacer(),
            if (provider.isUploading)
              Column(children: [
                CircularProgressIndicator(
                    value: provider.uploadProgress, color: AppColors.secondary),
                const SizedBox(height: 20),
                Text(
                    "Parsing Intelligence... ${(provider.uploadProgress * 100).toInt()}%")
              ])
            else
              GestureDetector(
                onTap: () => provider.pickAndUploadFile(),
                child: GlassCard(
                  child: Container(
                    height: 300,
                    width: double.infinity,
                    alignment: Alignment.center,
                    child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Icon(Icons.cloud_upload_outlined,
                              size: 60, color: AppColors.secondary),
                          SizedBox(height: 20),
                          Text("Tap to Open Gallery",
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 18))
                        ]),
                  ),
                ),
              ),
            if (provider.uploadedFileName != null && !provider.isUploading)
              Padding(
                  padding: const EdgeInsets.only(top: 20),
                  child: GlassCard(
                      color: Colors.green.withOpacity(0.1),
                      child: Row(children: [
                        const Icon(Icons.check_circle, color: Colors.green),
                        const SizedBox(width: 10),
                        Expanded(
                            child: Text(
                                "Successfully parsed: ${provider.uploadedFileName}"))
                      ]))),
            const Spacer(),
          ],
        ),
      ),
    );
  }
}

// --- SUBSCRIPTIONS (NEW FEATURE) ---
class SubscriptionScreen extends StatelessWidget {
  const SubscriptionScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text("Subscription Tracker",
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            GlassCard(
                child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: const [
                  Text("Monthly Recurring"),
                  Text("\$134.99",
                      style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.redAccent))
                ])),
            const SizedBox(height: 20),
            _subItem(
                "Netflix Premium", "Next bill: Jan 14", "\$19.99", Colors.red),
            _subItem(
                "Spotify Duo", "Next bill: Jan 20", "\$14.99", Colors.green),
            _subItem("Adobe Creative Cloud", "Next bill: Feb 01", "\$59.99",
                Colors.blue),
            _subItem("OpenAI ChatGPT Plus", "Next bill: Feb 05", "\$20.00",
                Colors.teal),
          ],
        ),
      ),
    );
  }

  Widget _subItem(String name, String date, String cost, Color color) {
    return Container(
        margin: const EdgeInsets.only(bottom: 12),
        child: GlassCard(
            child: Row(children: [
          Container(
              height: 40,
              width: 40,
              decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8)),
              child: Icon(Icons.subscriptions, color: color)),
          const SizedBox(width: 15),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(date,
                    style: const TextStyle(fontSize: 12, color: Colors.grey))
              ])),
          Text(cost, style: const TextStyle(fontWeight: FontWeight.bold))
        ])));
  }
}

// --- FRAUD CHECK ---
class FraudCheckScreen extends StatelessWidget {
  const FraudCheckScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context, listen: false);
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: StreamBuilder<String>(
          stream: provider.runFraudCheck(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.done) {
              return Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ZoomIn(
                        child: const Icon(Icons.warning_amber_rounded,
                            size: 80, color: Colors.orange)),
                    const SizedBox(height: 20),
                    const Text("Risk Detected",
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold)),
                    const Padding(
                        padding: EdgeInsets.all(20),
                        child: Text(
                            "Transaction #2 matches geolocation patterns of known phishing schemes.",
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.grey))),
                    const SizedBox(height: 40),
                    GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 30, vertical: 15),
                            decoration: BoxDecoration(
                                border: Border.all(color: Colors.white),
                                borderRadius: BorderRadius.circular(30)),
                            child: const Text("Acknowledge Risk",
                                style: TextStyle(color: Colors.white))))
                  ]);
            }
            return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(color: AppColors.secondary),
                  const SizedBox(height: 30),
                  Text(snapshot.data ?? "Initializing...",
                      style:
                          GoogleFonts.sourceCodePro(color: AppColors.secondary))
                ]);
          },
        ),
      ),
    );
  }
}

// --- SCAN RECEIPT ---
class ScanReceiptScreen extends StatefulWidget {
  const ScanReceiptScreen({super.key});
  @override
  State<ScanReceiptScreen> createState() => _ScanReceiptScreenState();
}

class _ScanReceiptScreenState extends State<ScanReceiptScreen> {
  bool scanning = false;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Center(
              child:
                  Icon(Icons.camera_alt, size: 100, color: Colors.grey[800])),
          Center(
              child: Container(
                  width: 300,
                  height: 500,
                  decoration: BoxDecoration(
                      border: Border.all(color: AppColors.secondary, width: 2),
                      borderRadius: BorderRadius.circular(20)))),
          if (scanning)
            Center(
                child: FadeInDown(
                    duration: const Duration(seconds: 2),
                    child: Container(
                        width: 280,
                        height: 2,
                        decoration: BoxDecoration(
                            color: Colors.red,
                            boxShadow: [
                              BoxShadow(color: Colors.red, blurRadius: 10)
                            ])))),
          Positioned(
              bottom: 50,
              left: 0,
              right: 0,
              child: Center(
                  child: GestureDetector(
                      onTap: () async {
                        setState(() => scanning = true);
                        await Future.delayed(const Duration(seconds: 3));
                        if (mounted) Navigator.pop(context);
                      },
                      child: Container(
                          width: 70,
                          height: 70,
                          decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 4),
                              color: Colors.white24))))),
          Positioned(
              top: 50,
              left: 20,
              child: IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.pop(context))),
        ],
      ),
    );
  }
}

// --- AI CHAT ---
class AIAssistantScreen extends StatefulWidget {
  const AIAssistantScreen({super.key});
  @override
  State<AIAssistantScreen> createState() => _AIAssistantScreenState();
}

class _AIAssistantScreenState extends State<AIAssistantScreen> {
  final TextEditingController _ctrl = TextEditingController();
  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    return SafeArea(
      child: Column(
        children: [
          Padding(
              padding: const EdgeInsets.all(16),
              child: Text("Parallax AI",
                  style: GoogleFonts.outfit(
                      fontSize: 20, fontWeight: FontWeight.bold))),
          Expanded(
              child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: provider.messages.length,
                  itemBuilder: (context, index) {
                    final msg = provider.messages[index];
                    final isUser = msg.sender == Sender.user;
                    return Align(
                        alignment: isUser
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(16),
                            constraints: const BoxConstraints(maxWidth: 280),
                            decoration: BoxDecoration(
                                color: isUser
                                    ? AppColors.primary
                                    : AppColors.surfaceDark,
                                borderRadius: BorderRadius.circular(20)),
                            child: Text(msg.text,
                                style: const TextStyle(color: Colors.white))));
                  })),
          GlassCard(
              padding: 8,
              child: Row(children: [
                Expanded(
                    child: TextField(
                        controller: _ctrl,
                        decoration: const InputDecoration(
                            hintText: "Ask financial questions...",
                            border: InputBorder.none,
                            contentPadding:
                                EdgeInsets.symmetric(horizontal: 16)))),
                IconButton(
                    icon: const Icon(Icons.send, color: AppColors.primary),
                    onPressed: () {
                      if (_ctrl.text.isNotEmpty) {
                        provider.sendMessage(_ctrl.text);
                        _ctrl.clear();
                      }
                    })
              ])),
          const SizedBox(height: 10),
        ],
      ),
    );
  }
}

// --- ANALYTICS (Time Travel) ---
class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});
  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  double _months = 0;
  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    double futureVal = provider.totalBalance + (_months * 1200);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text("Time Travel",
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 40),
            Text(_months == 0 ? "Today" : "+${_months.toInt()} Months",
                style: const TextStyle(color: AppColors.secondary)),
            PrivacyBlur(
                child: Text("\$${NumberFormat("#,##0").format(futureVal)}",
                    style: const TextStyle(
                        fontSize: 48, fontWeight: FontWeight.bold))),
            const SizedBox(height: 40),
            SizedBox(
                height: 200,
                child: LineChart(LineChartData(
                    gridData: const FlGridData(show: false),
                    titlesData: const FlTitlesData(show: false),
                    borderData: FlBorderData(show: false),
                    lineBarsData: [
                      LineChartBarData(
                          spots: List.generate(
                              13,
                              (i) => FlSpot(i.toDouble(),
                                  provider.totalBalance + (i * 1200))),
                          isCurved: true,
                          color: AppColors.primary,
                          barWidth: 4,
                          dotData: FlDotData(
                              show: true,
                              checkToShowDot: (spot, bar) => spot.x == _months))
                    ]))),
            const Spacer(),
            GlassCard(
                child: Column(children: [
              const Text("Slide to predict future wealth"),
              Slider(
                  value: _months,
                  min: 0,
                  max: 12,
                  divisions: 12,
                  activeColor: AppColors.secondary,
                  onChanged: (val) => setState(() => _months = val))
            ])),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }
}
