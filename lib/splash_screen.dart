import 'dart:async';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:habersal/api_controller/blog_controller.dart';
import 'package:habersal/api_controller/user_controller.dart';
import 'package:habersal/model/blog.dart';
import 'package:habersal/utils/image_util.dart';
import 'package:habersal/utils/theme_util.dart';
import 'package:habersal/widgets/anim_util.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api_controller/app_provider.dart';

SharedPreferences? prefs;

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, this.isNotificationClick = false});
  final bool isNotificationClick;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  UserProvider user = UserProvider();

  void showSnack(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  void initState() {
    if (widget.isNotificationClick == false) {
      startCall();
    }

    super.initState();
  }

  Future startCall() async {
    var of = Provider.of<AppProvider>(context, listen: false);
    user.adBlogs();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      of.setAnalyticData();
      if (!prefs!.containsKey('local_data')) {
        //  user.checkSettingUpdate();
        if (allSettings.value.enableMaintainanceMode != '1') {
          user.getLanguageFromServer(context).then((value) async {
            if (currentUser.value.id != null && !prefs!.containsKey('setNotification')) {
              of
                  .getCategory(allowUpdate: false, deepLink: !prefs!.containsKey('setNotification'))
                  .whenComplete(switchToPage);
            } else {
              switchToPage();
            }
          });
        }
      } else {
        of.getCategory(deepLink: !prefs!.containsKey('setNotification')).then((value) {
          Future.delayed(const Duration(milliseconds: 2000), () {
            if (!prefs!.containsKey('setNotification')) {
              if (currentUser.value.id != null) {
                blogListHolder.setList(of.feed ?? DataModel());
                blogListHolder.setBlogType(BlogType.feed);
              } else {
                blogListHolder.setList(of.allNews ?? DataModel());
                blogListHolder.setBlogType(BlogType.allnews);
              }
              setState(() {});
              switchToPage();
            }
          });
        });
      }
    });
  }

  FutureOr<void> switchToPage() {
    if (prefs!.containsKey('is_first_time_open')) {
      Navigator.pushNamedAndRemoveUntil(context, '/MainPage', arguments: 1, (route) => false);
    } else {
      Navigator.pushNamedAndRemoveUntil(context, '/LoginPage', (route) => false, arguments: false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: ValueListenableBuilder(
          valueListenable: allSettings,
          key: ValueKey(allSettings.value.enableMaintainanceMode),
          builder: (context, value, child) {
            return AnnotatedRegion(
              value: SystemUiOverlayStyle(
                  statusBarIconBrightness: dark(context) ? Brightness.light : Brightness.dark,
                  statusBarColor: Colors.transparent),
              child: Scaffold(
                body: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Center(
                        child: AnimationFadeScale(
                            duration: 600,
                            child: AnimationFadeSlide(
                                duration: 700,
                                dy: 0.5,
                                child: Column(
                                  children: [
                                    value.appSplashScreen == null
                                        ? Image.asset(Img.logo, width: 100, height: 100)
                                        : CachedNetworkImage(
                                            imageUrl:
                                                "${value.baseImageUrl}/${value.appSplashScreen.toString()}",
                                            width: 100,
                                            height: 100,
                                            placeholder: (context, url) {
                                              return Image.asset(Img.logo, width: 100, height: 100);
                                            },
                                            errorWidget: (context, url, error) {
                                              return Image.asset(Img.logo, width: 100, height: 100);
                                            }),
                                    if (value.appName != null) const SizedBox(height: 12),
                                    if (value.appName != null)
                                      Text(value.appName ?? '',
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleMedium!
                                              .copyWith(fontSize: 24, fontWeight: FontWeight.bold))
                                  ],
                                ))),
                      )
                    ],
                  ),
                ),
              ),
            );
          }),
    );
  }
}
