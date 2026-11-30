import 'dart:async';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AdsSection extends StatefulWidget {
  const AdsSection({super.key});

  @override
  State<AdsSection> createState() => _AdsSectionState();
}

class _AdsSectionState extends State<AdsSection> {
  VideoPlayerController? _videoController;
  List<Map<String, dynamic>> ads = [];
  final PageController pc = PageController();
  int adIndex = 0;
  Timer? adTimer;

  final supabase = Supabase.instance.client;

  @override
  void initState() {
    super.initState();
    starAdTimer();
    loadAds();
  }

  // جلب الإعلانات من قاعدة البيانات
  Future<void> loadAds() async {
    try {
      final response = await supabase
          .from('advertisements')
          .select()
          .eq('is_active', true)
          .order('created_at', ascending: false);

      final List<Map<String, dynamic>> newAds = [];

      for (final ad in response) {
        final videoUrl = ad['video_url'] as String?;
        final imageUrl = ad['image_url'] as String?;

        if (videoUrl != null && videoUrl.isNotEmpty) {
          newAds.add({
            ...ad,
            'media_type': 'video',
            'media_url': videoUrl,
          });
        } else if (imageUrl != null && imageUrl.isNotEmpty) {
          newAds.add({
            ...ad,
            'media_type': 'image',
            'media_url': imageUrl,
          });
        }
      }

      if (!mounted) return;

      updateAds(newAds);

      if (ads.isNotEmpty) {
        if (ads[0]['media_type'] == 'video') {
          await initVideo(ads[0]['media_url']);
        }
      }

      if (!mounted) return;

      starAdTimer();
    } catch (e) {
      debugPrint('Ads error: $e');
    }
  }

  //تحديث قائمه الاعلانات
  void updateAds(List<Map<String, dynamic>> newAds) {
    if (!mounted) return;
    setState(() {
      ads = newAds;
      adIndex = 0;
    });
    if (pc.hasClients && ads.isNotEmpty) {
      pc.jumpToPage(0);
    }
  }

  //دالة عرض الاعلانات
  Widget buildAdCard(Map<String, dynamic> ad) {
    if (ad['media_type'] == 'image') {
      return Image.network(
        ad['media_url'],
        width: double.infinity,
        height: 180,
        fit: BoxFit.cover,
      );
    }
    if (ad['media_type'] == 'video') {
      if (_videoController != null &&
          _videoController!.value.isInitialized) {
        return AspectRatio(
          aspectRatio: _videoController!.value.aspectRatio,
          child: VideoPlayer(_videoController!),
        );
      }
      return const Center(
        child: CircularProgressIndicator(),
      );
    }
    return const Center(
      child: Text('نوع الإعلان غير مدعوم'),
    );
  }

  //دالة تشغيل الفيديوة
  Future<void> initVideo(String videoUrl) async {
    await _videoController?.dispose();

    final controllr = VideoPlayerController.networkUrl(
      Uri.parse(videoUrl),
    );

    _videoController = controllr;

    try {
      await controllr.initialize();

      if (!mounted) return;

      await controllr.setLooping(true);
      await controllr.play();

      if (!mounted) return;

      setState(() {});
    } catch (e) {
      debugPrint('Video error: $e');
    }
  }

  //تحديد مده الاعلانات
  void starAdTimer() {
    adTimer?.cancel();

    if (ads.length <= 1) return;

    const durationSeconds = 5;

    adTimer = Timer(
      Duration(seconds: durationSeconds),
          () {
        if (!mounted || !pc.hasClients || ads.isEmpty) return;

        final nextIndex = (adIndex + 1) % ads.length;

        pc.animateToPage(
          nextIndex,
          duration: const Duration(microseconds: 500),
          curve: Curves.easeInOut,
        );
      },
    );
  }

  @override
  void dispose() {
    adTimer?.cancel();
    pc.dispose();
    _videoController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      child: Column(
        children: [
          Container(
            height: 180,
            margin: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadiusGeometry.circular(15),
              border: Border.all(
                color: Colors.grey.shade200,
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black12.withValues(alpha: 0.10),
                  blurRadius: 12,
                  spreadRadius: 1,
                  offset: const Offset(0, 4),
                )
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadiusGeometry.circular(15),
              child: Column(
                children: [
                  Expanded(
                    child: ads.isEmpty
                        ? const Center(
                      child: Text('الإعلانات'),
                    )
                        : PageView.builder(
                      controller: pc,
                      itemCount: ads.length,
                      onPageChanged: (index) {
                        setState(() {
                          adIndex = index;
                        });

                        final ad = ads[index];

                        if (ad['media_type'] == 'video') {
                          initVideo(ad['media_url']);
                        } else {
                          _videoController?.pause();
                        }

                        starAdTimer();
                      },
                      itemBuilder: (context, index) {
                        return buildAdCard(ads[index]);
                      },
                    ),
                  ),

                  if (ads.isNotEmpty)
                    Padding(
                      padding:
                      const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          ads.length,
                              (index) => Container(
                            margin: const EdgeInsets.symmetric(
                              horizontal: 3,
                            ),
                            width: adIndex == index ? 18 : 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: adIndex == index
                                  ? Color(0xFF4A001B)
                                  : Colors.grey,
                              borderRadius:
                              BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}