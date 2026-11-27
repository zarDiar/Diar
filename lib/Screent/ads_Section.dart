import 'dart:async';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class AdsSection extends StatefulWidget {
  const AdsSection({super.key});

  @override
  State<AdsSection> createState() => _AdsSectionState();
}

class _AdsSectionState extends State<AdsSection> {
  VideoPlayerController?_videoController;
  List<Map<String,dynamic>>ads=[];
  final PageController pc=PageController();
  int adIndex=0;
  Timer?adTimer;

  @override
  void initState() {
    super.initState();
    startAdTimer();

  }
  void updateAds(List<Map<String,dynamic>>newAds){
    if(!mounted) return;
    setState(() {
      ads=newAds;
      adIndex=0;
    });
    if(pc.hasClients&&ads.isNotEmpty){
      pc.jumpToPage(0);
    }
  }
  //دالة عرض الاعلانات
  Widget buildAdCard(Map<String,dynamic>ad){
    if(ad['media_type']=='image'){
      return Image.network(ad['media_url'],
      width: double.infinity,
      height: 180,
      fit:BoxFit.cover,);
    }
    if(ad['media_type']=='video'){
      if(_videoController!=null&&_videoController!.value.isInitialized){
        return AspectRatio(aspectRatio: _videoController!.value.aspectRatio,
        child: VideoPlayer(_videoController!),);
      }
      return const Center(
        child: CircularProgressIndicator(),
      );
    }
   return const Center(
     child: Text('نوع الإعلان غير مدعوم'),
   ) ;
  }
  //دالة تشغيل الفيديوة
  Future<void>initVideo(String videoUrl)async{
    await _videoController?.dispose();
    final controllr=VideoPlayerController.networkUrl(
        Uri.parse(videoUrl));
    _videoController=controllr;
    try{
      await controllr.initialize();
      if(!mounted) return;
      await controllr.setLooping(true);
      await controllr.play();
      setState(() {});
    }
    catch(e){
      debugPrint('Video error: $e');

    }
  }
  void starAdTimer(){
    adTimer?.cancel();
   if ()
  }

  @override
  void dispose() {

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(


      body: Column(
        children: [
          Container(

           height: 180,
            margin: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.white,
            borderRadius: BorderRadiusGeometry.circular(15),
            border: Border.all(
             color:Colors.grey.shade200,
              width: 1,
            ),
              boxShadow: [
                BoxShadow(color: Colors.black12.withValues(alpha: 0.10),
                blurRadius: 12,
                spreadRadius: 1,
                offset: const Offset(0, 4))
              ],

            ),),

        ],

      ),
    );
  }
}
