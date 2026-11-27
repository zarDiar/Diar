import 'dart:async';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State createState() => _HomeState();
}

class _HomeState extends State<Home> {
  VideoPlayerController? _videoController;

  List<Map<String, dynamic>> ads = [];
  List<String> categories = ['أراضي', 'تجاري', 'سكني'];
  List<String> purposes = ['للبيع', 'للإيجار'];
  String? selectedCategory;
  String? selectedPurpose;
  int currentIndex = 0;
  final PageController pc = PageController();

  int adIndex = 0;

  Timer? adTimer;

  // إضافة: جلب الإعلانات من Supabase
  Future<void> loadAds() async {
    try {
      final data = await Supabase.instance.client
          .from('advertisements')
          .select()
          .eq('is_active', true)
          .order('created_at', ascending: false);

      final now = DateTime.now();

      final activeAds = data
          .where((ad) {
        final start = ad['start_date'] == null
            ? null
            : DateTime.tryParse(ad['start_date'].toString());

        final end = ad['end_date'] == null
            ? null
            : DateTime.tryParse(ad['end_date'].toString());

        return (start == null || !start.isAfter(now)) &&
            (end == null || !end.isBefore(now));
      })
          .map<Map<String, dynamic>>((ad) {
        final imageUrl = ad['image_url']?.toString() ?? '';

        return {...ad, 'media_type': 'image', 'media_url': imageUrl};
      })
          .where((ad) {
        return (ad['media_url'] as String).isNotEmpty;
      })
          .toList();

      if (!mounted) return;

      setState(() {
        ads = activeAds;
        adIndex = 0;
      });

      if (pc.hasClients && ads.isNotEmpty) {
        pc.jumpToPage(0);
      }
    } catch (e) {
      debugPrint('Error loading ads: $e');
    }
  }

  @override
  void initState() {
    super.initState();
    startAdTimer();
    loadAds(); // إضافة: تحميل الإعلانات
  }

  // تهيئة الفيديو وتشغيله
  Future initializeAdvideo(String videoUrl) async {
    await _videoController?.dispose();

    _videoController = VideoPlayerController.networkUrl(Uri.parse(videoUrl));

    if (mounted) {
      setState(() {});
    }

    try {
      await _videoController!.initialize();

      if (!mounted) return;

      await _videoController!.setLooping(true);
      await _videoController!.play();

      setState(() {});
    } catch (e) {
      debugPrint('Video error: $e');
    }
  }

  // التقليب التلقائي
  void startAdTimer() {
    adTimer?.cancel();

    adTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (!mounted || ads.length <= 1) return;

      int nextIndex = (adIndex + 1) % ads.length;

      pc.animateToPage(
        nextIndex,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    });
  }

  // تنظيف المتحكمات
  @override
  void dispose() {
    adTimer?.cancel();
    pc.dispose();
    _videoController?.dispose();

    super.dispose();
  }

  // بطاقة الإعلان
  Widget buildAdCard(Map<String, dynamic> ad) {
    return Container(
      width: double.infinity,
      height: 180,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(15)),
      child: ad['media_type'] == 'image'
          ? Image.network(ad['media_url'], fit: BoxFit.cover)
          : (_videoController != null && _videoController!.value.isInitialized)
          ? FittedBox(
        fit: BoxFit.cover,
        child: SizedBox(
          width: _videoController!.value.size.width,
          height: _videoController!.value.size.height,
          child: VideoPlayer(_videoController!),
        ),
      )
          : const Center(child: CircularProgressIndicator()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFF4A001B),
        elevation: 0,
        automaticallyImplyLeading: false,
        toolbarHeight: 75,
        leading: IconButton(
          onPressed: () {},
          icon: const Icon(
            Icons.account_circle_outlined,
            color: Colors.white,
            size: 35,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(
              Icons.notifications_none,
              color: Colors.white,
              size: 28,
            ),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.menu, color: Colors.white, size: 35),
          ),
        ],
      ),

      body: SingleChildScrollView(
        child: Column(
          children: [
            // سلايدر الإعلانات
            Column(
              children: [
                SizedBox(
                  height: 180,
                  child: PageView.builder(
                    controller: pc,
                    itemCount: ads.length,

                    onPageChanged: (index) {
                      final ad = ads[index];

                      setState(() {
                        adIndex = index;
                      });

                      if (ad['media_type'] == 'video') {
                        initializeAdvideo(ad['media_url']);
                      } else {
                        _videoController?.pause();
                      }
                    },

                    itemBuilder: (context, index) {
                      return buildAdCard(ads[index]);
                    },
                  ),
                ),

                // مؤشر الإعلانات
                if (ads.isNotEmpty)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      ads.length,
                          (index) =>
                          Container(
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            width: adIndex == index ? 18 : 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: adIndex == index
                                  ? const Color(0xFF4A001B)
                                  : Colors.grey,
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height:30,),
            Container(
              height: 60,
              margin: const EdgeInsets.symmetric(
                  horizontal: 20
              ),
              padding: const EdgeInsets.symmetric(horizontal: 15),
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(
                    color: Colors.grey.shade300,
                  )
              ),
              child: TextField(
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.right,
                  decoration: InputDecoration(
                    hintText: 'بحث متقدم',
                    prefixIcon: Icon(Icons.search),
                    border: InputBorder.none,

                  )

              ),

            ),
            SizedBox(height: 20),
            Center(
              child: FractionallySizedBox(
                widthFactor: 0.90,
                child: Container(
                  width: 350,
                  height: 270,
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Color(0xFFF3E8E8),
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 4,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      const SizedBox(width: 10, height: 10,),
                      Row(
                        children: categories.map((item) {
                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 2,
                                horizontal: 4,
                              ),
                              child: ChoiceChip(
                                showCheckmark: false,
                                label: SizedBox(
                                  width: double.infinity,
                                  child: Text(item,
                                    textAlign: TextAlign.center,
                                    maxLines: 1,
                                    softWrap: false,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),


                                selected: selectedCategory == item,

                                onSelected: (selected) {
                                  setState(() {
                                    selectedCategory = selected ? item : null;
                                  });
                                },

                                selectedColor: const Color(0xFF4A001B),

                                backgroundColor: Colors.white.withValues(
                                  alpha: 0.35,
                                ),

                                labelStyle: TextStyle(
                                  color: selectedCategory == item
                                      ? Colors.white
                                      : const Color(0xFF4A001B),
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadiusGeometry.circular(
                                    10,
                                  ),
                                  side: BorderSide(
                                    color: Colors.white.withValues(alpha: 0.8),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(width: 20, height: 20,),
                      Row(
                        children: purposes.map((item) {
                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 2,
                                horizontal: 4,
                              ),
                              child: ChoiceChip(
                                showCheckmark: false,
                                label: SizedBox(
                                  width: double.infinity,
                                  child: Text(item,
                                    textAlign: TextAlign.center,
                                    maxLines: 1,
                                    softWrap: false,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),


                                selected: selectedPurpose == item,

                                onSelected: (selected) {
                                  setState(() {
                                    selectedPurpose = selected ? item : null;
                                  });
                                },

                                selectedColor: const Color(0xFF4A001B),

                                backgroundColor: Colors.white.withValues(
                                  alpha: 0.35,
                                ),

                                labelStyle: TextStyle(
                                  color: selectedPurpose == item
                                      ? Colors.white
                                      : const Color(0xFF4A001B),
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadiusGeometry.circular(
                                    10,
                                  ),
                                  side: BorderSide(
                                    color: Colors.white.withValues(alpha: 0.8),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 30,),
                      SizedBox(
                        width: 220,
                        height: 55,

                        child: ElevatedButton(onPressed: () {
                          if (selectedCategory == null ||
                              selectedPurpose == null) {

                          }
                        },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF4A001B),
                              foregroundColor: Colors.white,
                              elevation: 3,

                            ),
                            child: const Text('بحث',
                              style: TextStyle(fontSize: 30, fontFamily: 'ca'),)

                        ),
                      )

                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Directionality(
        textDirection: TextDirection.rtl,
        child: BottomNavigationBar(

          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home), label: 'الرئيسية',),
            BottomNavigationBarItem(
                icon: Icon(Icons.map_outlined),
            activeIcon:
            Icon(Icons.map),
            label: 'الخريطة'),
            BottomNavigationBarItem(
                icon: Icon(Icons.groups_2_outlined),
                activeIcon:
                Icon(Icons.groups),
                label: 'خدمات مساندة'),
            BottomNavigationBarItem(
                icon: Icon(Icons.favorite_border),
                activeIcon:
                Icon(Icons.favorite),
                label: 'المفضلة'),
            BottomNavigationBarItem(
                icon: Icon(Icons.chat_bubble_outline),
                activeIcon:
                Icon(Icons.chat),
                label: 'الخريطة')
          ],
          currentIndex: 0,
          onTap: (index) {
            setState(() {
              currentIndex = index;
            });
          },
          type: BottomNavigationBarType.fixed,

          backgroundColor: Colors.white,
          selectedItemColor: const Color(0xFF4A001B),
          unselectedItemColor: Colors.grey,
          selectedIconTheme: const IconThemeData(size: 26),
          unselectedIconTheme: const IconThemeData(size: 24),
          selectedLabelStyle: const TextStyle(
            fontFamily: 'cairo',
            fontSize: 11,
            fontWeight: FontWeight.bold,
          ),
          unselectedLabelStyle: const TextStyle(
            fontFamily: 'cairo',
            fontSize: 10,
          ),
        ),
      ),


    );
  }
}
