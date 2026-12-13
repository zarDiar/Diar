import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'ads_Section.dart';
import 'package:diar/profil//EditProfileScreen.dart';
import 'package:diar/homefiles/notifcations.dart';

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFF26000B),
        elevation: 0,
        automaticallyImplyLeading: false,
        toolbarHeight: 75,
        leading: IconButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const EditProfileScreen(),
              ),
            );
          },
          icon: const Icon(
            Icons.account_circle_outlined,
            color: Colors.white,
            size: 35,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const Notifcations(),),);
            },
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
            const AdsSection(),
            const SizedBox(width: 20, height: 20),

            Container(
              height: 60,
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.symmetric(horizontal: 15),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: TextField(
                textDirection: TextDirection.rtl,
                textAlign: TextAlign.right,
                decoration: InputDecoration(
                  hintText: 'بحث متقدم',
                  prefixIcon: Icon(Icons.search),
                  border: InputBorder.none,
                ),
              ),
            ),
            const SizedBox(width: 20, height: 20),
            Center(
              child: FractionallySizedBox(
                widthFactor: 0.90,
                child: Container(
                  width: 350,
                  height: 280,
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
                      const SizedBox(width: 20, height: 20),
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
                                  child: Text(
                                    item,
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
                      const SizedBox(width: 20, height: 20),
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
                                  child: Text(
                                    item,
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
                      const SizedBox(height: 30),
                      SizedBox(
                        width: 220,
                        height: 55,

                        child: ElevatedButton(
                          onPressed: () {
                            if (selectedCategory == null ||
                                selectedPurpose == null) {}
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF4A001B),
                            foregroundColor: Colors.white,
                            elevation: 3,
                          ),
                          child: const Text(
                            'بحث',
                            style: TextStyle(fontSize: 30, fontFamily: 'ca'),
                          ),
                        ),
                      ),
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
              activeIcon: Icon(Icons.home),
              label: 'الرئيسية',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.map_outlined),
              activeIcon: Icon(Icons.map),
              label: 'الخريطة',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.groups_2_outlined),
              activeIcon: Icon(Icons.groups),
              label: 'خدمات مساندة',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.favorite_border),
              activeIcon: Icon(Icons.favorite),
              label: 'المفضلة',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.chat),
              activeIcon: Icon(Icons.chat),
              label: 'الدردشة',
            ),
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