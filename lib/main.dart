import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:video_player/video_player.dart';
import 'screens/cloud_studio_screen.dart';

const gold = Color(0xFFD6AD50);
const dark = Color(0xFF090909);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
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

  @override
  Widget build(BuildContext context) {
    final pages = [
      const Dashboard(),
      const LibraryPage(),
      const SettingsPage(),
    ];

    return Scaffold(
      body: SafeArea(child: pages[selected]),
      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFF151515),
        indicatorColor: gold.withOpacity(.2),
        selectedIndex: selected,
        onDestinationSelected: (i) => setState(() => selected = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            label: 'الرئيسية',
          ),
          NavigationDestination(
            icon: Icon(Icons.video_library_outlined),
            label: 'الفيديوهات',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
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
          const Text(
            'PITCHPULSE FC',
            style: TextStyle(
              color: gold,
              fontSize: 25,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'لوحة التحكم',
            style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 25),
          const StatCard(
            title: 'مكتبة الفيديوهات',
            value: 'إدارة المقاطع',
            icon: Icons.video_library,
          ),
          const SizedBox(height: 15),
          StatCard(
              title: 'مونتاج الفيديوهات',
              value: 'استوديو 30 ثانية',
              icon: Icons.movie_edit,
              onTap: () {
                Navigator.push(
                  context,
                      MaterialPageRoute(builder: (_) => const CloudStudioScreen()),
                );
              },
            ),
          const SizedBox(height: 15),
          const StatCard(
            title: 'قناة YouTube',
            value: 'غير مرتبطة',
            icon: Icons.smart_display,
          ),
          const Spacer(),
          const Center(
            child: Text(
              'YOUR SPORTS. YOUR CHANNEL.',
              style: TextStyle(color: gold, letterSpacing: 2),
            ),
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
    final VoidCallback? onTap;

    const StatCard({
      super.key,
      required this.title,
      required this.value,
      required this.icon,
      this.onTap,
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
          Text(value, style: const TextStyle(color: gold)),
        ],
      ));
}
  }

class LibraryPage extends StatefulWidget {
  const LibraryPage({super.key});

  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  final picker = ImagePicker();
  List<File> videos = [];
  bool loading = true;
  bool importing = false;

  @override
  void initState() {
    super.initState();
    loadVideos();
  }

  Future<Directory> getVideoDirectory() async {
    final appDir = await getApplicationDocumentsDirectory();
    final directory = Directory('${appDir.path}/videos');

    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }

    return directory;
  }

  Future<void> loadVideos() async {
    try {
      final directory = await getVideoDirectory();
      final files = directory
          .listSync()
          .whereType<File>()
          .where((file) {
            final name = file.path.toLowerCase();
            return name.endsWith('.mp4') ||
                name.endsWith('.mov') ||
                name.endsWith('.m4v') ||
                name.endsWith('.webm');
          })
          .toList();

      files.sort((a, b) =>
          b.lastModifiedSync().compareTo(a.lastModifiedSync()));

      if (mounted) {
        setState(() {
          videos = files;
          loading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> importVideo() async {
    if (importing) return;

    setState(() => importing = true);

    try {
      final selectedVideo = await picker.pickVideo(
        source: ImageSource.gallery,
      );

      if (selectedVideo == null) return;

      final directory = await getVideoDirectory();
      final extension = selectedVideo.path.contains('.')
          ? selectedVideo.path.split('.').last.toLowerCase()
          : 'mp4';

      final name =
          'video_${DateTime.now().millisecondsSinceEpoch}.$extension';

      await File(selectedVideo.path)
          .copy('${directory.path}/$name');

      await loadVideos();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم حفظ الفيديو في المكتبة')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('تعذر استيراد الفيديو: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => importing = false);
    }
  }

  Future<void> deleteVideo(File file) async {
    await file.delete();
    await loadVideos();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'VIDEO LIBRARY',
            style: TextStyle(
              color: gold,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'مكتبة مقاطعك الرياضية',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 22),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton.icon(
              onPressed: importing ? null : importVideo,
              icon: importing
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.add_to_photos),
              label: Text(importing ? 'جاري الاستيراد...' : 'استيراد فيديو من الهاتف'),
              style: ElevatedButton.styleFrom(
                backgroundColor: gold,
                foregroundColor: Colors.black,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              const Text(
                'الفيديوهات المحفوظة',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              Text('${videos.length} فيديو',
                  style: const TextStyle(color: gold)),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: loading
                ? const Center(child: CircularProgressIndicator(color: gold))
                : videos.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.video_library_outlined,
                                color: gold, size: 65),
                            SizedBox(height: 12),
                            Text('مكتبتك فارغة'),
                            Text(
                              'استورد أول فيديو من هاتفك',
                              style: TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        itemCount: videos.length,
                        itemBuilder: (context, index) {
                          final file = videos[index];
                          final name = file.path.split('/').last;

                          return Card(
                            color: const Color(0xFF191919),
                            child: ListTile(
                              leading: const CircleAvatar(
                                backgroundColor: Color(0xFF302719),
                                child: Icon(Icons.play_arrow, color: gold),
                              ),
                              title: Text(
                                name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              subtitle: const Text(
                                'محفوظ داخل التطبيق',
                                style: TextStyle(color: Colors.grey),
                              ),
                              trailing: PopupMenuButton<String>(
                                onSelected: (value) {
                                  if (value == 'delete') deleteVideo(file);
                                },
                                itemBuilder: (context) => const [
                                  PopupMenuItem(
                                    value: 'delete',
                                    child: Text('حذف الفيديو'),
                                  ),
                                ],
                              ),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        VideoPreview(file: file),
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}

class VideoPreview extends StatefulWidget {
  final File file;

  const VideoPreview({super.key, required this.file});

  @override
  State<VideoPreview> createState() => _VideoPreviewState();
}

class _VideoPreviewState extends State<VideoPreview> {
  late VideoPlayerController controller;
  bool ready = false;

  @override
  void initState() {
    super.initState();
    controller = VideoPlayerController.file(widget.file)
      ..initialize().then((_) {
        if (mounted) setState(() => ready = true);
      }).catchError((error) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('تعذر تشغيل الفيديو: $error')),
          );
        }
      });
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('معاينة الفيديو'),
        backgroundColor: dark,
      ),
      body: Center(
        child: ready
            ? Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AspectRatio(
                    aspectRatio: controller.value.aspectRatio,
                    child: VideoPlayer(controller),
                  ),
                  const SizedBox(height: 20),
                  IconButton.filled(
                    style: IconButton.styleFrom(
                      backgroundColor: gold,
                      foregroundColor: Colors.black,
                    ),
                    iconSize: 38,
                    onPressed: () {
                      setState(() {
                        controller.value.isPlaying
                            ? controller.pause()
                            : controller.play();
                      });
                    },
                    icon: Icon(
                      controller.value.isPlaying
                          ? Icons.pause
                          : Icons.play_arrow,
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const CloudStudioScreen()),
                        );
                      },
                      icon: const Icon(Icons.cloud_upload),
                      label: const Text('Cloud Studio'),
                    ),
                  ),
                ],
              )
            : const CircularProgressIndicator(color: gold),
      ),
    );
  }
}

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'الإعدادات',
            style: TextStyle(
              color: gold,
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 25),
          Card(
            color: Color(0xFF171717),
            child: ListTile(
              leading: Icon(Icons.smart_display, color: Colors.red, size: 35),
              title: Text('قناة YouTube'),
              subtitle: Text('لم يتم ربط قناة حتى الآن'),
            ),
          ),
        ],
      ),
    );
  }
}
