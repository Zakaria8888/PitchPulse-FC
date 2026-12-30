import 'package:flutter/material.dart';

const gold = Color(0xFFD6AD50);
const dark = Color(0xFF090909);

void main() {
  runApp(const PitchPulseApp());
}

class PitchPulseApp extends StatelessWidget {
  const PitchPulseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: gold,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int selected = 0;

  final pages = const [
    Dashboard(),
    LibraryPage(),
    SettingsPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: pages[selected]),
      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFF151515),
        indicatorColor: gold.withOpacity(.18),
        selectedIndex: selected,
        onDestinationSelected: (i) => setState(() => selected = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard, color: gold),
            label: 'الرئيسية',
          ),
          NavigationDestination(
            icon: Icon(Icons.video_library_outlined),
            selectedIcon: Icon(Icons.video_library, color: gold),
            label: 'الفيديوهات',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings, color: gold),
            label: 'الإعدادات',
          ),
        ],
      ),
    );
  }
}

class Dashboard extends StatelessWidget {
  const Dashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('PITCHPULSE FC',
              style: TextStyle(
                color: gold,
                fontSize: 25,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              )),
          const SizedBox(height: 8),
          const Text('لوحة التحكم',
              style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold)),
          const SizedBox(height: 25),
          const StatCard(
            title: 'الفيديوهات المنشورة',
            value: '0',
            icon: Icons.play_circle_outline,
          ),
          const SizedBox(height: 14),
          const StatCard(
            title: 'الفيديوهات قيد التجهيز',
            value: '0',
            icon: Icons.video_collection_outlined,
          ),
          const SizedBox(height: 14),
          const StatCard(
            title: 'حالة القناة',
            value: 'غير مرتبطة',
            icon: Icons.link,
          ),
          const Spacer(),
          const Center(
            child: Text('YOUR SPORTS. YOUR CHANNEL.',
                style: TextStyle(color: gold, letterSpacing: 2)),
          ),
        ],
      ),
    );
  }
}

class StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const StatCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF171717),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: gold.withOpacity(.25)),
      ),
      child: Row(
        children: [
          Icon(icon, color: gold, size: 30),
          const SizedBox(width: 15),
          Expanded(child: Text(title)),
          Text(value,
              style: const TextStyle(
                  color: gold, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

class LibraryPage extends StatelessWidget {
  const LibraryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('VIDEO LIBRARY',
              style: TextStyle(
                  color: gold, fontSize: 23, fontWeight: FontWeight.bold)),
          const SizedBox(height: 25),
          TextField(
            decoration: InputDecoration(
              hintText: 'ابحث عن فيديو...',
              prefixIcon: const Icon(Icons.search, color: gold),
              filled: true,
              fillColor: const Color(0xFF191919),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 35),
          const Expanded(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.video_library_outlined,
                      color: gold, size: 65),
                  SizedBox(height: 15),
                  Text('لا توجد فيديوهات حتى الآن'),
                  SizedBox(height: 8),
                  Text('ستظهر مقاطعك هنا',
                      style: TextStyle(color: Colors.grey)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('الإعدادات',
              style: TextStyle(
                  color: gold, fontSize: 25, fontWeight: FontWeight.bold)),
          const SizedBox(height: 25),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: const Color(0xFF171717),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: gold.withOpacity(.3)),
            ),
            child: const Column(
              children: [
                Icon(Icons.smart_display, color: Colors.red, size: 55),
                SizedBox(height: 12),
                Text('قناة YouTube',
                    style: TextStyle(
                        fontSize: 19, fontWeight: FontWeight.bold)),
                SizedBox(height: 8),
                Text('لا توجد قناة YouTube مرتبطة',
                    style: TextStyle(color: Colors.grey)),
                SizedBox(height: 20),
                Text('سيتم تفعيل الربط بعد إعداد Google OAuth',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: gold)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
