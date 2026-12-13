import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:country_picker/country_picker.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() {
    return _EditProfileScreenState();
  }
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final ImagePicker picker = ImagePicker();
  File? profileImage;
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  Country? selectedCountry;

  void deleteProfileImage() {
    setState(() {
      profileImage = null;
    });
  }

  Future<void> changeprofileImage() async {
    final XFile? selectedImage = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 83,
      maxWidth: 1000,
    );
    if (selectedImage != null) {
      setState(() {
        profileImage = File(selectedImage.path);
      });
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
  }

  Widget buildNameField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: Text(
            'الاسم المستخدم',
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: 15,
              fontFamily: 'Cairo',
              fontWeight: FontWeight.bold,
              color: Color(0xFF26000B),
            ),
          ),
        ),
        SizedBox(height: 8),
        TextField(
          controller: nameController,
          keyboardType: TextInputType.name,
          textAlign: TextAlign.right,
          decoration: InputDecoration(
            hintText: 'الاسم الكامل',
            prefixIcon: const Icon(
              Icons.person_outlined,
              color: Color(0xFF6A0D2E),
            ),
            filled: true,
            fillColor:  Colors.white,
            contentPadding: EdgeInsets.symmetric(horizontal: 15, vertical: 16),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: const BorderSide(color: Colors.black12),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: BorderSide(color: Color(0xFF6A0D2E), width: 1.5),
            ),
          ),
        ),
      ],
    );
  }

  Widget buildEmailField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Align(
          alignment: Alignment.centerRight,

          child: const Text(
            'البريد الإلكتروني',
            style: TextStyle(
              fontSize: 15,
              fontFamily: 'Cairo',
              fontWeight: FontWeight.bold,
              color: Color(0xFF26000B),
            ),
          ),
        ),
        SizedBox(height: 8),
        TextField(
          controller: emailController,
          keyboardType: TextInputType.emailAddress,
          textAlign: TextAlign.left,
          textDirection: TextDirection.ltr,
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 15,
            color: Colors.black54,
          ),
          decoration: InputDecoration(
            hintText: 'example@gmail.com ',
            prefixIcon: const Icon(
              Icons.alternate_email,
              color: Color(0xFF6A0D2E),
            ),
            filled: true,
            fillColor:  Colors.white,
            contentPadding: EdgeInsets.symmetric(horizontal: 15, vertical: 16),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: const BorderSide(color: Colors.black12),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: BorderSide(color: Color(0xFF6A0D2E), width: 1.5),
            ),
          ),
        ),
      ],
    );
  }

  Widget buildPhonelField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: const Text(
            'رقم الهاتف',
            style: TextStyle(
              fontSize: 15,
              fontFamily: 'Cairo',
              fontWeight: FontWeight.bold,
              color: Color(0xFF26000B),
            ),
          ),
        ),
        SizedBox(height: 8),
        TextField(
          controller: phoneController,
          keyboardType: TextInputType.phone,
          textAlign: TextAlign.left,
          textDirection: TextDirection.ltr,
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 15,
            color: Colors.black54,
          ),
          decoration: InputDecoration(
            hintText: 'أدخل رقم الهاتف ',
            prefixIcon: const Icon(
              Icons.phone_outlined,
              color: Color(0xFF6A0D2E),
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding: EdgeInsets.symmetric(horizontal: 15, vertical: 16),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: const BorderSide(color: Colors.black12),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: BorderSide(color: Color(0xFF6A0D2E), width: 1.5),
            ),
          ),
        ),
      ],
    );
  }

  Widget buildCountrylField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: const Text(
            'الدولة',
            style: TextStyle(
              fontSize: 15,
              fontFamily: 'Cairo',
              fontWeight: FontWeight.w600,
              color: Color(0xFF26000B),
            ),
          ),
        ),
        SizedBox(height: 8),
        InkWell(
          onTap: () {
            showCountryPicker(
              context: context,
              showPhoneCode: false,
              countryListTheme: CountryListThemeData(
                backgroundColor: Colors.white,
                textStyle: TextStyle(fontFamily: 'Cairo', fontSize: 14),
                searchTextStyle: const TextStyle(fontFamily: 'Cairo'),
                inputDecoration: InputDecoration(
                  hintText: 'ابحث عن الدولة',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              onSelect: (Country country) {
                setState(() {
                  selectedCountry = country;
                });
              },
            );
          },
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Color(0xFFE5DCE0)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    selectedCountry == null
                        ? 'اختار الدولة'
                        : '${selectedCountry!.flagEmoji}${selectedCountry!.name}',
                    style: TextStyle(
                      fontFamily: 'Caaairo',
                      fontSize: 14,
                      color: Color(0xFF26000B),
                    ),
                  ),
                ),
                const Icon(
                  Icons.keyboard_arrow_down_outlined,
                  color: Color(0xFF6A0D2E),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void updateProfile() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'تم حفظ التغييرات بنجاح',
          style: TextStyle(fontFamily: 'Cairo'),
        ),
        backgroundColor: Color(0xFF26000B),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          ' الملف الشخصي',
          style: TextStyle(
            fontSize: 20,
            fontFamily: 'Cairo',
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: Icon(Icons.arrow_back_ios_new, color: Colors.black, size: 20),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 30),
        child: Column(
          children: [
            Center(
              child: Column(
                children: [
                  Stack(
                    children: [
                      CircleAvatar(
                        radius: 55,
                        backgroundColor: Color(0xFFEAF1F8),
                        backgroundImage: profileImage != null
                            ? FileImage(profileImage!)
                            : null,
                        child: profileImage == null
                            ? const Icon(
                          Icons.person,
                          size: 65,
                          color: Color(0xFF26000B),
                        )
                            : null,
                      ),
                      Positioned(
                        bottom: 0,
                        left: 0,

                        child: GestureDetector(
                          onTap: changeprofileImage,

                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: Color(0xFF26000B),
                              shape: BoxShape.circle,
                              border: Border.fromBorderSide(
                                BorderSide(color: Colors.white, width: 2),
                              ),
                            ),
                            child: const Icon(
                              Icons.camera_alt,
                              color: Colors.white,
                              size: 19,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      TextButton.icon(
                        onPressed: changeprofileImage,
                        icon: const Icon(
                          Icons.camera_alt_outlined,
                          color: Color(0xFF6A0D2E),
                        ),
                        label: const Text(
                          'تغيير الصورة',
                          style: TextStyle(
                            fontSize: 14,
                            fontFamily: 'Cairo',
                            color: Color(0xFF6A0D2E),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      if (profileImage != null)
                        TextButton.icon(
                          onPressed: deleteProfileImage,
                          icon: const Icon(
                            Icons.dangerous_outlined,
                            color: Colors.red,
                          ),
                          label: const Text(
                            'حذف الصورة',
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              color: Colors.red,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: buildNameField(),
            ),
            const SizedBox(height: 15),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: buildEmailField(),
            ),
            const SizedBox(height: 15),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: buildPhonelField(),
            ),
            const SizedBox(height: 15),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: buildCountrylField(),
            ),

            const SizedBox(height: 30),

            // زر حفظ التغييرات
            SizedBox(
              width: 260,
              height: 52,
              child: ElevatedButton(
                onPressed: updateProfile,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF26000B),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  'حفظ التغييرات',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12),

            // زر إلغاء
            SizedBox(
              width: 280,
              height: 52,
              child: OutlinedButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF26000B),
                  side: const BorderSide(color: Color(0xFF6A0D2E)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                child: const Text(
                  'إلغاء',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}