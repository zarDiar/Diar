import 'package:supabase_flutter/supabase_flutter.dart';

class AdsService {
  final client = Supabase.instance.client;

  // تنظيف روابط الصور
  String cleanUrl(String? url) {
    if (url == null) {
      return ' ';
    }
    return url.trim();
  }

  // جلب الإعلانات النشطة
  Future<List<Map<String, dynamic>>> getAds() async {
    final response = await client
        .from('advertisements')
        .select()
        .eq('is_active', true)
        .order('created_at', ascending: false)
        .timeout(const Duration(seconds: 15));

    final List<Map<String, dynamic>> ads = [];

    for (final ad in response) {
      final videoUrl = cleanUrl(ad['video_url'] as String?);

      final imageUrl = cleanUrl(ad['image_url'] as String?);

      if (videoUrl.isNotEmpty) {
        ads.add({...ad, 'media_type': 'video', 'media_url': videoUrl});
      } else if (imageUrl.isNotEmpty) {
        ads.add({...ad, 'media_type': 'image', 'media_url': imageUrl});
      }
    }

    return ads;
  }
}