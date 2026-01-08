import 'package:get/get_navigation/src/routes/get_route.dart';
import 'package:trogontask/screens/video_list_screen.dart';


class AppPages {
  static final pages = [

     GetPage(
      name: '/',
      page: () => VideosListScreen(),
    ),
    
    
  ];
}
