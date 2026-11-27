import 'package:diar/Screent/signupSearch.dart';
import 'package:diar/Screent/signup.dart';
import 'package:flutter/material.dart';

class Typetall extends StatefulWidget {
  const Typetall({super.key});

  @override
  State<Typetall> createState() => _TypetallState();
}

class _TypetallState extends State<Typetall> {

  String? selectedType;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        backgroundColor: const Color(0xFF26000B),
        automaticallyImplyLeading: false,
        toolbarHeight: 75,

        title: Row(
          textDirection: TextDirection.rtl,
          children: [
            const Expanded(
              child: Text(
                'نوع الحساب',
                textAlign: TextAlign.right,
                style: TextStyle(
                  color: Colors.white,
                  fontFamily: 'Cairo',
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            IconButton(
              onPressed: () {
                Navigator.pop(context);
              },
              icon: const Icon(
                Icons.arrow_back,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [

              const SizedBox(height: 5),


              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.30),
                      blurRadius: 20,
                      spreadRadius: 1,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),

                child: Image.asset(
                  'assets/images/تسجيل الدخول.png',
                  fit: BoxFit.cover,
                ),
              ),

              const SizedBox(
                width: 20,
                height: 20,
              ),


              Container(
                width: 300,
                height: 100,

                decoration: BoxDecoration(

                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.20),
                      blurRadius: 3,
                      spreadRadius: 1,
                      offset: const Offset(0, 8),
                    ),
                  ],

                ),

                alignment: Alignment.center,

                child: const Text(
                  'يمكنك أختيار نوع الحساب لتلبية\n'
                      'متطلباتك في التطبيق',
                  textAlign: TextAlign.center,

                  style: TextStyle(
                    color: Colors.black,
                    fontFamily: 'Cairo',
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),

              const SizedBox(height: 35),

              // خيار مالك عقار
              GestureDetector(
                onTap: () {
                  setState(() {
                    selectedType = 'owner';
                  });
                },

                child: Container(
                  width: double.infinity,
                  height: 65,
                  padding: const EdgeInsets.symmetric(horizontal: 15),

                  decoration: BoxDecoration(
                    color: selectedType == 'owner'
                        ? const Color(0xFFF5E9ED)
                        : Colors.white,

                    borderRadius: BorderRadius.circular(15),

                    border: Border.all(
                      color: selectedType == 'owner'
                          ? const Color(0xFF800020)
                          : Colors.grey.shade400,
                      width: 1.5,
                    ),
                  ),

                  child: Row(
                    children: [

                      const Icon(
                        Icons.home_work_outlined,
                        color: Colors.black,
                        size: 30,
                      ),

                      const Spacer(),

                      const Text(
                        'مالك عقار',
                        textAlign: TextAlign.right,

                        style: TextStyle(
                          fontSize: 17,
                          color: Colors.black,

                        ),
                      ),


                      const SizedBox(width: 22),

                      Icon(
                        selectedType == 'owner'
                            ? Icons.radio_button_checked
                            : Icons.radio_button_unchecked,

                        color: selectedType == 'owner'
                            ? const Color(0xFF800020)
                            : Colors.black,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 25),

              // خيار باحث عن عقار
              GestureDetector(
                onTap: () {
                  setState(() {
                    selectedType = 'seeker';
                  });
                },

                child: Container(
                  width: double.infinity,
                  height: 65,
                  padding: const EdgeInsets.symmetric(horizontal: 15),

                  decoration: BoxDecoration(
                    color: selectedType == 'seeker'
                        ? const Color(0xFFF5E9ED)
                        : Colors.white,

                    borderRadius: BorderRadius.circular(15),

                    border: Border.all(
                      color: selectedType == 'seeker'
                          ? const Color(0xFF800020)
                          : Colors.grey.shade400,
                      width: 1.5,
                    ),
                  ), 

                  child: Row(
                    children: [

                      const Icon(
                        Icons.search,
                        color: Colors.black,
                        size: 30,
                      ),
                      const Spacer(),



                      const Text(
                        'باحث عن عقار',
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          fontSize: 17,
                          color: Colors.black,
                        ),
                      ),


                      const SizedBox(width: 22),

                      Icon(
                        selectedType == 'seeker'
                            ? Icons.radio_button_checked
                            : Icons.radio_button_unchecked,

                        color: selectedType == 'seeker'
                            ? const Color(0xFF800020)
                            : Colors.black,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height:25),

              // زر التالي
              Container(

                child: SizedBox(
                  width: 240,
                  height: 55,

                  child: ElevatedButton(
                    onPressed: selectedType == null
                        ? null
                        : () {

                      if (selectedType == 'owner') {
                        Navigator.push(context, MaterialPageRoute(builder: (context)=>Signup(),));
                      } else {
                        Navigator.push(context, MaterialPageRoute(builder:(context)=>Signupsearch(),));
                      }

                    },

                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF26000B),
                      disabledBackgroundColor: Colors.grey.shade300,
                      foregroundColor: Colors.white,

                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),

                    child: const Text(
                      'التالي',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),

            ],
          ),
        ),
      ),
    );
  }
}

