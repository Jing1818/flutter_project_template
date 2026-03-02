import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared/shared.dart';
import 'widgets/healing_illustrations.dart';
import 'home_page.dart';

class IllustrationGalleryPage extends StatefulWidget {
  const IllustrationGalleryPage({super.key});

  @override
  State<IllustrationGalleryPage> createState() => _IllustrationGalleryPageState();
}

class _IllustrationGalleryPageState extends State<IllustrationGalleryPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  String _selectedId = 'original'; // Default

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
    _loadSelection();
  }

  Future<void> _loadSelection() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _selectedId = prefs.getString('home_illustration_id') ?? 'original';
    });
  }

  Future<void> _selectIllustration(String id) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('home_illustration_id', id);
    setState(() {
      _selectedId = id;
    });
    
    if (mounted) {
      ToastUtils.showSuccess(context, "已更换首页插图");
      // Optionally pop with result to notify caller
      // Navigator.pop(context, true); 
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.primaryColor;
    final isDark = theme.brightness == Brightness.dark;

    final illustrations = [
      _IllustrationItem(
        id: 'original',
        title: "首页原作 (Original)",
        widgetBuilder: (context, anim) => TreeHoleIllustration(
          primaryColor: primaryColor,
          isDark: isDark,
        ),
      ),
      _IllustrationItem(
        id: 'starry_night',
        title: "静谧星空 (Starry Night)",
        widgetBuilder: (context, anim) => CustomPaint(
          painter: StarryNightPainter(
            animationValue: anim,
            primaryColor: primaryColor,
            isDark: isDark,
          ),
          size: Size.infinite,
        ),
      ),
      _IllustrationItem(
        id: 'floating_island',
        title: "悬浮岛 (Floating Island)",
        widgetBuilder: (context, anim) => CustomPaint(
          painter: FloatingIslandPainter(
            animationValue: anim,
            primaryColor: primaryColor,
            isDark: isDark,
          ),
          size: Size.infinite,
        ),
      ),
      _IllustrationItem(
        id: 'rainy_umbrella',
        title: "听雨 (Rainy Umbrella)",
        widgetBuilder: (context, anim) => CustomPaint(
          painter: RainyUmbrellaPainter(
            animationValue: anim,
            primaryColor: primaryColor,
            isDark: isDark,
          ),
          size: Size.infinite,
        ),
      ),
      _IllustrationItem(
        id: 'campfire',
        title: "篝火 (Campfire)",
        widgetBuilder: (context, anim) => CustomPaint(
          painter: CampfirePainter(
            animationValue: anim,
            primaryColor: primaryColor,
            isDark: isDark,
          ),
          size: Size.infinite,
        ),
      ),
      _IllustrationItem(
        id: 'paper_plane',
        title: "纸飞机 (Paper Plane)",
        widgetBuilder: (context, anim) => CustomPaint(
          painter: PaperPlanePainter(
            animationValue: anim,
            primaryColor: primaryColor,
            isDark: isDark,
          ),
          size: Size.infinite,
        ),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text("插图画廊"),
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        iconTheme: IconThemeData(color: theme.textTheme.bodyLarge?.color),
        titleTextStyle: TextStyle(
          color: theme.textTheme.bodyLarge?.color,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            // Return true if changed, or handle via route pop
             Navigator.pop(context, true);
          },
        ),
      ),
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.75, // Taller for button
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
            ),
            itemCount: illustrations.length,
            itemBuilder: (context, index) {
              final item = illustrations[index];
              final isSelected = item.id == _selectedId;

              return GestureDetector(
                onTap: () => _selectIllustration(item.id),
                child: Card(
                  elevation: isSelected ? 8 : 4,
                  shadowColor: isSelected ? primaryColor.withOpacity(0.4) : null,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: isSelected 
                        ? BorderSide(color: primaryColor, width: 2) 
                        : BorderSide.none,
                  ),
                  child: Column(
                    children: [
                      Expanded(
                        child: Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: theme.cardColor,
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                          ),
                          child: ClipRRect(
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                            child: item.widgetBuilder(context, _controller.value),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Column(
                          children: [
                            Text(
                              item.title,
                              style: TextStyle(
                                fontWeight: FontWeight.bold, 
                                fontSize: 12,
                                color: isSelected ? primaryColor : null,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 8),
                            if (isSelected)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                decoration: BoxDecoration(
                                  color: primaryColor.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  "当前使用",
                                  style: TextStyle(
                                    color: primaryColor,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              )
                            else
                              Text(
                                "点击使用",
                                style: TextStyle(
                                  color: theme.textTheme.bodySmall?.color,
                                  fontSize: 10,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _IllustrationItem {
  final String id;
  final String title;
  final Widget Function(BuildContext context, double animationValue) widgetBuilder;

  _IllustrationItem({
    required this.id, 
    required this.title, 
    required this.widgetBuilder
  });
}
