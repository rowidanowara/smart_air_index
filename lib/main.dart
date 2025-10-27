// ================== استيرادات ==================
import 'firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'Rang.dart';
import 'Device.dart';
import 'login_page.dart';

// ================== الدالة الرئيسية ==================
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  final prefs = await SharedPreferences.getInstance();
  final isDark = prefs.getBool('isDarkMode') ?? false;

  runApp(MyApp(initialDarkMode: isDark));
}

// ================== ألوان التطبيق ==================
class AppColors {
  // Light Mode
  static const Color lightPrimary = Color(0xFF1565C0);
  static const Color lightBackground = Color(0xFFE3F2FD);
  static const Color lightCard = Color(0xFFBBDEFB);
  static const Color lightText = Colors.black87;
  static const Color lightAccent = Color(0xFF64B5F6);

  // Dark Mode
  static const Color darkPrimary = Color(0xFF1E1E1E);
  static const Color darkBackground = Color(0xFF121212);
  static const Color darkCard = Color(0xFF1E1E1E);
  static const Color darkText = Colors.white70;
  static const Color darkAccent = Color(0xFF4CAF50);
}

// ================== تطبيق MyApp ==================
class MyApp extends StatefulWidget {
  final bool initialDarkMode;

  const MyApp({super.key, required this.initialDarkMode});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late bool _isDarkMode;

  @override
  void initState() {
    super.initState();
    _isDarkMode = widget.initialDarkMode;
  }

  void toggleTheme(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDarkMode', value);
    setState(() {
      _isDarkMode = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: _isDarkMode ? Brightness.dark : Brightness.light,
        primaryColor: _isDarkMode ? AppColors.darkPrimary : AppColors.lightPrimary,
        scaffoldBackgroundColor: _isDarkMode ? AppColors.darkBackground : AppColors.lightBackground,
        appBarTheme: AppBarTheme(
          backgroundColor: _isDarkMode ? AppColors.darkPrimary : AppColors.lightPrimary,
          foregroundColor: Colors.white,
          elevation: 4,
        ),
        cardColor: _isDarkMode ? AppColors.darkCard : AppColors.lightCard,
        textTheme: TextTheme(
          bodyLarge: TextStyle(color: _isDarkMode ? AppColors.darkText : AppColors.lightText),
          bodyMedium: TextStyle(color: _isDarkMode ? AppColors.darkText : AppColors.lightText),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: _isDarkMode ? AppColors.darkAccent : AppColors.lightAccent,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
        ),
        floatingActionButtonTheme: FloatingActionButtonThemeData(
          backgroundColor: _isDarkMode ? AppColors.darkAccent : AppColors.lightAccent,
        ),
      ),
      home: SplashScreen(toggleTheme: toggleTheme, isDarkMode: _isDarkMode),
    );
  }
}

// ================== شاشة البداية ==================
class SplashScreen extends StatefulWidget {
  final Function(bool) toggleTheme;
  final bool isDarkMode;

  const SplashScreen({super.key, required this.toggleTheme, required this.isDarkMode});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late final List<AnimationController> _cloudControllers;
  late final List<Animation<double>> _cloudAnimations;
  late final AnimationController _logoController;
  late final Animation<double> _logoAnimation;
  Timer? _textTimer;
  Timer? _navTimer;

  final List<String> _motivationalTexts = [
    "💨 جودة الهواء مهمة لصحتك اليومية",
    "🏞️ الهواء النظيف يجعل يومك أفضل",
    "🌿 تنفس هواء نقي يحافظ على صحتك",
    "🌬️ متابعة جودة الهواء تحمي عائلتك",
    "☀️ الهواء النقي يزيد نشاطك وحيويتك",
  ];

  int _currentTextIndex = 0;

  final List<double> _cloudWidths = [220, 180, 150, 200, 130];
  final List<double> _cloudTopPositions = [50, 120, 80, 160, 40];
  final List<double> _cloudOpacities = [0.5, 0.6, 0.7, 0.55, 0.65];
  final List<int> _cloudDurations = [12, 10, 14, 16, 8];

  bool _animationsInitialized = false;

  @override
  void initState() {
    super.initState();

    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _logoAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.easeInOut),
    );

    _textTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (!mounted) return;
      setState(() {
        _currentTextIndex = (_currentTextIndex + 1) % _motivationalTexts.length;
      });
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initCloudAnimations();
      _navTimer = Timer(const Duration(seconds: 8), _goToHome);
    });
  }

  void _initCloudAnimations() {
    final screenWidth = MediaQuery.of(context).size.width;

    _cloudControllers = List.generate(
      5,
          (index) => AnimationController(
        vsync: this,
        duration: Duration(seconds: _cloudDurations[index]),
      )..repeat(),
    );

    _cloudAnimations = _cloudControllers
        .map((controller) => Tween<double>(begin: -300, end: screenWidth + 100)
        .animate(CurvedAnimation(parent: controller, curve: Curves.linear)))
        .toList();

    setState(() {
      _animationsInitialized = true;
    });
  }

  void _goToHome() {
    if (!mounted) return;
    _navTimer?.cancel();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => HomePage(
          toggleTheme: widget.toggleTheme,
          isDarkMode: widget.isDarkMode,
        ),
      ),
    );
  }

  @override
  void dispose() {
    if (_animationsInitialized) {
      for (var controller in _cloudControllers) {
        controller.dispose();
      }
    }
    _logoController.dispose();
    _textTimer?.cancel();
    _navTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        onTap: _goToHome,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: widget.isDarkMode
                  ? [Color(0xFF121212), Color(0xFF1E1E1E)]
                  : [Color(0xFFB3E5FC), Color(0xFFE1F5FE)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: _animationsInitialized
              ? Stack(
            children: [
              for (int i = 0; i < _cloudAnimations.length; i++)
                AnimatedBuilder(
                  animation: _cloudAnimations[i],
                  builder: (context, child) {
                    return Positioned(
                      top: _cloudTopPositions[i],
                      left: _cloudAnimations[i].value,
                      child: Opacity(
                        opacity: _cloudOpacities[i],
                        child: Image.asset(
                          'images/cloud2.png',
                          width: _cloudWidths[i],
                          fit: BoxFit.contain,
                        ),
                      ),
                    );
                  },
                ),
              Center(
                child: ScaleTransition(
                  scale: _logoAnimation,
                  child: Image.asset(
                    'images/logo.png',
                    width: 240,
                    height: 240,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              Positioned(
                bottom: 50,
                left: 0,
                right: 0,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 700),
                  transitionBuilder: (child, anim) =>
                      FadeTransition(opacity: anim, child: child),
                  child: Text(
                    _motivationalTexts[_currentTextIndex],
                    key: ValueKey<int>(_currentTextIndex),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 18,
                      color: widget.isDarkMode
                          ? AppColors.darkText
                          : AppColors.lightText,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          )
              : const Center(child: CircularProgressIndicator()),
        ),
      ),
    );
  }
}

// ================== الصفحة الرئيسية ==================
// ================== الصفحة الرئيسية ==================
class HomePage extends StatefulWidget {
  final Function(bool) toggleTheme;
  final bool isDarkMode;

  const HomePage({super.key, required this.toggleTheme, required this.isDarkMode});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;
  late final List<Widget> _pages;
  bool _isDark = false;

  @override
  void initState() {
    super.initState();
    _isDark = widget.isDarkMode;
    _pages = const [
      HomeContentPage(),
      DevicePage(),
      RangePage(),
    ];
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _toggleDarkMode(bool val) {
    setState(() {
      _isDark = val;
    });
    widget.toggleTheme(val);
    _showMessage(val ? "🌙 تم تفعيل الوضع الليلي" : "☀️ تم تفعيل الوضع النهاري");
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, textAlign: TextAlign.center),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('مؤشر جودة الهواء'),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.notifications),
          onPressed: () => _showMessage("🔔 تم الضغط على زر الإشعارات"),
        ),
        actions: [
          Builder(
            builder: (context) => IconButton(
              icon: const Icon(Icons.menu),
              onPressed: () => Scaffold.of(context).openEndDrawer(),
            ),
          ),
        ],
      ),

      // ================== Drawer (القائمة الجانبية) ==================
      endDrawer: Drawer(
        child: Column(
          children: [
            UserAccountsDrawerHeader(
              decoration: BoxDecoration(
                color: _isDark ? AppColors.darkPrimary : AppColors.lightPrimary,
              ),
              currentAccountPicture: CircleAvatar(
                backgroundImage: user?.photoURL != null
                    ? NetworkImage(user!.photoURL!)
                    : const AssetImage('images/default_user.png') as ImageProvider,
              ),
              accountName: Text(
                user?.displayName ?? 'مستخدم مجهول',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              accountEmail: Text(user?.email ?? 'example@email.com'),
            ),

            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  ListTile(
                    leading: const Icon(Icons.account_circle),
                    title: const Text('الحساب'),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const LoginPage()),
                      );
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.home),
                    title: const Text('الرئيسية'),
                    onTap: () {
                      Navigator.pop(context);
                      setState(() => _selectedIndex = 0);
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.devices),
                    title: const Text('الأجهزة'),
                    onTap: () {
                      Navigator.pop(context);
                      setState(() => _selectedIndex = 1);
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.wifi_tethering),
                    title: const Text('النطاق'),
                    onTap: () {
                      Navigator.pop(context);
                      setState(() => _selectedIndex = 2);
                    },
                  ),

                  const Divider(),

                  // ✅ مفتاح الوضع الليلي
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.dark_mode, color: Colors.black54),
                            SizedBox(width: 12),
                            Text(
                              'الوضع الليلي',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                        GestureDetector(
                          onTap: () => _toggleDarkMode(!_isDark),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            width: 60,
                            height: 30,
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              color: _isDark
                                  ? AppColors.darkAccent
                                  : Colors.grey.shade400,
                            ),
                            alignment: _isDark
                                ? Alignment.centerRight
                                : Alignment.centerLeft,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              width: 22,
                              height: 22,
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black26,
                                    blurRadius: 3,
                                    offset: Offset(0, 2),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const Divider(),

                  ListTile(
                    leading: const Icon(Icons.settings),
                    title: const Text('الإعدادات'),
                    onTap: () {
                      Navigator.pop(context);
                      _showMessage("⚙️ الإعدادات قيد التطوير");
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.logout),
                    title: const Text('تسجيل الخروج'),
                    onTap: () async {
                      Navigator.pop(context);
                      await FirebaseAuth.instance.signOut();
                      _showMessage("🚪 تم تسجيل الخروج");
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),

      // ================== محتوى الصفحة ==================
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 500),
        transitionBuilder: (child, animation) {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.2, 0.0),
              end: Offset.zero,
            ).animate(CurvedAnimation(parent: animation, curve: Curves.easeInOut)),
            child: FadeTransition(opacity: animation, child: child),
          );
        },
        child: _pages[_selectedIndex],
      ),

      // ================== شريط التنقل السفلي ==================
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'الرئيسية'),
          BottomNavigationBarItem(icon: Icon(Icons.devices), label: 'الأجهزة'),
          BottomNavigationBarItem(icon: Icon(Icons.wifi_tethering), label: 'النطاق'),
        ],
      ),
    );
  }
}


// ================== محتوى الصفحة الرئيسية ==================
class HomeContentPage extends StatefulWidget {
  const HomeContentPage({super.key});

  @override
  State<HomeContentPage> createState() => _HomeContentPageState();
}

class _HomeContentPageState extends State<HomeContentPage> {
  String? _fullAddress;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _getUserLocation();
  }

  Future<void> _getUserLocation() async {
    setState(() {
      _loading = true;
      _fullAddress = null;
    });

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() {
          _fullAddress = "⚠️ خدمة الموقع غير مفعّلة";
          _loading = false;
        });
        await Geolocator.openLocationSettings();
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() {
            _fullAddress = "🚫 تم رفض إذن الوصول للموقع";
            _loading = false;
          });
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        setState(() {
          _fullAddress = "🚷 إذن الموقع مرفوض نهائيًا";
          _loading = false;
        });
        _showSettingsDialog();
        return;
      }

      Position position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      List<Placemark> placemarks = await placemarkFromCoordinates(position.latitude, position.longitude);

      String address = "📍 لم نتمكن من تحديد الموقع";
      if (placemarks.isNotEmpty) {
        Placemark place = placemarks.first;
        address = "${place.subAdministrativeArea ?? ''}, ${place.locality ?? ''}, ${place.country ?? ''}";
      }

      setState(() {
        _fullAddress = address;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _fullAddress = "⚠️ حدث خطأ أثناء تحديد الموقع";
        _loading = false;
      });
    }
  }

  void _showSettingsDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("إذن الموقع"),
        content: const Text(
            "للحصول على بيانات جودة الهواء، الرجاء تفعيل الموقع من إعدادات الهاتف."),
        actions: [
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await Geolocator.openAppSettings();
            },
            child: const Text("فتح الإعدادات"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final _isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        // بطاقة تحديد الموقع
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            color: _isDark ? AppColors.darkCard : AppColors.lightCard,
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: _getUserLocation,
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: _isDark ? AppColors.darkAccent : AppColors.lightAccent,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                              color: _isDark ? Colors.black54 : Colors.blue.shade100,
                              blurRadius: 8,
                              offset: const Offset(0, 4))
                        ],
                      ),
                      child: const Icon(Icons.location_on, size: 30, color: Colors.white),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _loading
                        ? const Center(child: Text("جاري تحديد موقعك..."))
                        : Text(
                      _fullAddress ?? "",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: _isDark ? AppColors.darkText : AppColors.lightText,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        // زر اختبار Firebase
        Expanded(
          child: Center(
            child: ElevatedButton(
              onPressed: () async {
                try {
                  final db = FirebaseDatabase.instance.ref();
                  await db.child("test").set({"message": "Hello from Flutter!"});
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("✅ تم إرسال البيانات إلى Firebase بنجاح")),
                  );
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("❌ خطأ في الاتصال: $e")),
                  );
                }
              },
              child: const Text("اختبار الاتصال بـ Firebase"),
            ),
          ),
        ),
      ],
    );
  }
}
