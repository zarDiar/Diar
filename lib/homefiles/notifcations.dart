import 'package:flutter/material.dart';

class Notifcations extends StatefulWidget {
  const Notifcations({super.key});

  @override
  State<Notifcations> createState() => _NotifcationsState();
}

class _NotifcationsState extends State<Notifcations>{
  final List<Map<String, dynamic>> notifications = [];

  // بيانات الإشعار حسب نوعه
  Map<String, dynamic> getNotificationData(String type) {
    switch (type) {
      case 'property_new':
        return {
          'icon': Icons.home_outlined,
          'title': 'عقار جديد',
          'description': 'تم إضافة عقار جديد يناسب اهتماماتك',
        };

      case 'favorite_update':
        return {
          'icon': Icons.favorite_border,
          'title': 'تحديث المفضلة',
          'description': 'تم تحديث أحد العقارات المفضلة لديك',
        };


      case 'new_message':
        return {
          'icon': Icons.chat_outlined,
          'title': 'رسالة جديدة',
          'description': 'لديك رسالة جديدة',
        };

      default:
        return {
          'icon': Icons.notifications_none,
          'title': 'إشعار جديد',
          'description': 'لديك إشعار جديد',
        };
    }
  }

  // حساب الوقت من وقت الإرسال
  String getTimeAgo(dynamic createdAt) {
    if (createdAt == null) return '';

    final date = DateTime.tryParse(createdAt.toString());
    if (date == null) return '';

    final difference = DateTime.now().difference(date.toLocal());

    if (difference.isNegative || difference.inMinutes == 0) {
      return 'الآن';
    }
    if (difference.inMinutes < 60) {
      return 'منذ ${difference.inMinutes} دقيقة';
    }
    if (difference.inHours < 24) {
      return 'منذ ${difference.inHours} ساعة';
    }
    if (difference.inDays < 30) {
      return 'منذ ${difference.inDays} يوم';
    }

    return 'منذ ${(difference.inDays / 30).floor()} شهر';
  }

  // بطاقة الإشعار
  Widget notificationCard(
      Map<String, dynamic> notification, int index) {
    final data = getNotificationData(
      notification['type']?.toString() ?? '',
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(10),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
        Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: const Color(0xFF26000B),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(
          data['icon'] as IconData,
          color: Colors.white,
          size: 25,
        ),
      ),

      const SizedBox(width: 12),

      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              data['title'],
              style: const TextStyle(
                fontFamily: 'Cairo',
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              data['description'],
              style: const TextStyle(
                fontFamily: 'Cairo',
                fontSize: 13,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              getTimeAgo(notification['created_at']),
              style: const TextStyle(
                fontFamily: 'Cairo',
                fontSize: 11,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
          IconButton(
            onPressed: () {
              setState(() {
                notifications.removeAt(index);
              });
            },
            icon: const Icon(
              Icons.delete_outline,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Color(0xFF26000B),
        elevation: 0,
        iconTheme: const IconThemeData(
          color: Colors.white
        ),
        centerTitle: true,
        automaticallyImplyLeading: true,
        title: const Text(
          'الإشعارات',
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),

      body: Directionality(
        textDirection: TextDirection.rtl,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: notifications.isEmpty
              ? const Center(
            child: Text(
              'لا توجد إشعارات حالياً',
              style: TextStyle(
                fontFamily: 'Cairo',
                color: Colors.grey,
                fontSize: 14,
              ),
            ),
          )
              : ListView.builder(
            itemCount: notifications.length,
            itemBuilder: (context, index) {
              return notificationCard(
                notifications[index],
                index,
              );
            },
          ),
        ),
      ),
    );
  }
}