import 'dart:async';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

import '../Services/ads_service.dart';

class AdsSection extends StatefulWidget {
  const AdsSection({super.key});

  @override
  State<AdsSection> createState() => _AdsSectionState();
}

class _AdsSectionState extends State<AdsSection> {
  final service = AdsService();

  final PageController pc = PageController();

  final cacheManager = DefaultCacheManager();

  VideoPlayerController? _videoController;

  List<Map<String, dynamic>> ads = [];

  Timer? adTimer;

  int adIndex = 0;
  int videoRequestId = 0;

  bool isLoading = true;
  bool isVideoLoading = false;
  bool hasVideoError = false;
  bool hasAdsError = false;

  String? currentVideoUrl;

  @override
  void initState() {
    super.initState();

    loadAds();
  }

  // تحميل الإعلانات باستخدام الخدمة
  Future<void> loadAds() async {
    try {
      final newAds = await service.getAds();

      if (!mounted) return;

      updateAds(newAds);

      if (ads.isNotEmpty) {
        unawaited(playCurrentAd());
        unawaited(preloadAds(newAds));
      }
    } catch (e) {
      debugPrint('Ads error: $e');

      if (!mounted) return;

      setState(() {
        isLoading = false;
        hasAdsError = true;
      });
    }
  }

  // تحميل الإعلانات مسبقاً
  Future<void> preloadAds(List<Map<String, dynamic>> newAds) async {
    for (int i = 0; i < newAds.length; i++) {
      if (!mounted) return;

      final ad = newAds[i];

      final url = ad['media_url'] as String;

      try {
        if (ad['media_type'] == 'image') {
          await precacheImage(
            CachedNetworkImageProvider(url),
            context,

            onError: (error, stackTrace) {
              debugPrint('Image preload error: $error');
            },
          ).timeout(const Duration(seconds: 15));
        } else if (ad['media_type'] == 'video' && i != 0) {
          await cacheManager
              .getSingleFile(url)
              .timeout(const Duration(seconds: 30));
        }
      } catch (e) {
        debugPrint('Preload error: $e');
      }
    }
  }

  // تحديث قائمة الإعلانات
  void updateAds(List<Map<String, dynamic>> newAds) {
    if (!mounted) return;

    setState(() {
      ads = newAds;
      adIndex = 0;
      isLoading = false;
      hasAdsError = false;
    });

    if (pc.hasClients && ads.isNotEmpty) {
      pc.jumpToPage(0);
    }
  }

  // تشغيل الإعلان الحالي
  Future<void> playCurrentAd() async {
    adTimer?.cancel();

    if (!mounted || ads.isEmpty) return;

    final index = adIndex;
    final ad = ads[index];

    final expectedRequestId = videoRequestId + 1;

    if (ad['media_type'] == 'video') {
      await initVideo(ad['media_url'] as String);
    } else {
      await stopVideo();
    }

    if (!mounted || index != adIndex || expectedRequestId != videoRequestId) {
      return;
    }

    startAdTimer();
  }

  // تحرير متحكم الفيديو
  Future<void> disposeVideo(VideoPlayerController? controller) async {
    if (controller == null) return;

    try {
      await controller.dispose();
    } catch (e) {
      debugPrint('Video dispose error: $e');
    }
  }

  // إيقاف الفيديو السابق
  Future<void> stopVideo() async {
    videoRequestId++;

    final oldController = _videoController;

    _videoController = null;
    currentVideoUrl = null;

    if (mounted) {
      setState(() {
        isVideoLoading = false;
        hasVideoError = false;
      });
    }

    unawaited(disposeVideo(oldController));
  }

  // تشغيل الفيديو
  Future<void> initVideo(String videoUrl) async {
    if (!mounted) return;

    final requestId = ++videoRequestId;

    final oldController = _videoController;

    _videoController = null;

    currentVideoUrl = videoUrl;

    setState(() {
      isVideoLoading = true;
      hasVideoError = false;
    });

    unawaited(disposeVideo(oldController));

    VideoPlayerController? controller;

    try {
      // البحث عن الفيديو في التخزين المؤقت
      final cachedFile = await cacheManager.getFileFromCache(videoUrl);

      if (!mounted || requestId != videoRequestId) {
        return;
      }

      // تشغيل الفيديو من التخزين المؤقت
      if (cachedFile != null && await cachedFile.file.exists()) {
        controller = VideoPlayerController.file(cachedFile.file);
      } else {
        // تشغيل الفيديو من الإنترنت
        controller = VideoPlayerController.networkUrl(Uri.parse(videoUrl));
      }

      if (!mounted || requestId != videoRequestId) {
        await disposeVideo(controller);
        return;
      }

      _videoController = controller;

      await controller.initialize().timeout(const Duration(seconds: 15));

      if (!mounted || requestId != videoRequestId) {
        return;
      }

      await controller.setLooping(true);

      if (!mounted || requestId != videoRequestId) {
        return;
      }

      await controller.play();

      if (!mounted || requestId != videoRequestId) {
        return;
      }

      setState(() {
        isVideoLoading = false;
        hasVideoError = false;
      });

      // حفظ الفيديو للمرة القادمة
      if (cachedFile == null) {
        unawaited(cacheVideo(videoUrl));
      }
    } catch (e) {
      debugPrint('Video error: $e');

      if (!mounted || requestId != videoRequestId) {
        return;
      }

      _videoController = null;

      setState(() {
        isVideoLoading = false;
        hasVideoError = true;
      });

      unawaited(disposeVideo(controller));
    }
  }

  // تخزين الفيديو مؤقتاً
  Future<void> cacheVideo(String videoUrl) async {
    try {
      await cacheManager
          .getSingleFile(videoUrl)
          .timeout(const Duration(seconds: 30));
    } catch (e) {
      debugPrint('Video cache error: $e');
    }
  }

  // عرض الإعلان
  Widget buildAdCard(Map<String, dynamic> ad, int index) {
    final mediaUrl = ad['media_url'] as String;

    // عرض الصورة
    if (ad['media_type'] == 'image') {
      return CachedNetworkImage(
        imageUrl: mediaUrl,

        width: double.infinity,
        height: 180,

        fit: BoxFit.cover,

        fadeInDuration: Duration.zero,
        fadeOutDuration: Duration.zero,

        placeholder: (context, url) {
          return const SizedBox.expand();
        },

        errorWidget: (context, url, error) {
          debugPrint('Image error: $error');

          return const Center(
            child: Icon(
              Icons.broken_image_outlined,
              color: Colors.grey,
              size: 40,
            ),
          );
        },
      );
    }

    // عرض الفيديو
    if (ad['media_type'] == 'video') {
      if (index != adIndex || currentVideoUrl != mediaUrl) {
        return const SizedBox.expand();
      }

      if (hasVideoError) {
        return const Center(
          child: Icon(
            Icons.videocam_off_outlined,
            color: Colors.grey,
            size: 40,
          ),
        );
      }

      if (isVideoLoading) {
        return const SizedBox.expand();
      }

      final controller = _videoController;

      if (controller != null && controller.value.isInitialized) {
        final size = controller.value.size;

        if (size.width <= 0 || size.height <= 0) {
          return const SizedBox.expand();
        }

        return ClipRect(
          child: SizedBox.expand(
            child: FittedBox(
              fit: BoxFit.cover,
              alignment: Alignment.center,

              child: SizedBox(
                width: size.width,
                height: size.height,

                child: VideoPlayer(controller),
              ),
            ),
          ),
        );
      }

      return const SizedBox.expand();
    }

    return const Center(child: Text('نوع الإعلان غير مدعوم'));
  }

  // تحديد مدة عرض الإعلان
  void startAdTimer() {
    adTimer?.cancel();

    if (!mounted || ads.length <= 1) return;

    int durationSeconds = 5;

    final ad = ads[adIndex];

    final controller = _videoController;

    // تحديد مدة الفيديو
    if (ad['media_type'] == 'video' &&
        controller != null &&
        controller.value.isInitialized) {
      durationSeconds = controller.value.duration.inSeconds;

      if (durationSeconds < 5) {
        durationSeconds = 5;
      }
    }

    adTimer = Timer(Duration(seconds: durationSeconds), () {
      if (!mounted || !pc.hasClients || ads.isEmpty) {
        return;
      }

      final nextIndex = (adIndex + 1) % ads.length;

      pc.animateToPage(
        nextIndex,

        duration: const Duration(milliseconds: 500),

        curve: Curves.easeInOut,
      );
    });
  }

  // تحرير الموارد
  @override
  void dispose() {
    videoRequestId++;

    adTimer?.cancel();

    pc.dispose();

    final controller = _videoController;

    _videoController = null;

    unawaited(disposeVideo(controller));

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          height: 180,

          margin: const EdgeInsets.all(12),

          decoration: BoxDecoration(
            color: Colors.white,

            borderRadius: BorderRadius.circular(15),

            border: Border.all(color: Colors.grey.shade200, width: 1),

            boxShadow: [
              BoxShadow(
                color: Colors.black12.withValues(alpha: 0.10),

                blurRadius: 12,
                spreadRadius: 1,

                offset: const Offset(0, 4),
              ),
            ],
          ),

          child: ClipRRect(
            borderRadius: BorderRadius.circular(15),

            child: Column(
              children: [
                Expanded(
                  child: isLoading
                      ? const SizedBox.expand()
                      : hasAdsError
                      ? Center(
                    child: TextButton(
                      onPressed: () {
                        setState(() {
                          isLoading = true;
                          hasAdsError = false;
                        });

                        loadAds();
                      },

                      child: const Text(
                        'إعادة المحاولة',

                        style: TextStyle(
                          color: Color(0xFF4A001B),
                          fontFamily: 'Cairo',
                        ),
                      ),
                    ),
                  )
                      : ads.isEmpty
                      ? const Center(child: Text('الإعلانات'))
                      : PageView.builder(
                    controller: pc,

                    itemCount: ads.length,

                    onPageChanged: (index) {
                      adTimer?.cancel();

                      setState(() {
                        adIndex = index;
                      });

                      unawaited(playCurrentAd());
                    },

                    itemBuilder: (context, index) {
                      return buildAdCard(ads[index], index);
                    },
                  ),
                ),

                // مؤشرات التنقل بين الإعلانات
                if (ads.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),

                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,

                      children: List.generate(
                        ads.length,

                            (index) => Container(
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
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}