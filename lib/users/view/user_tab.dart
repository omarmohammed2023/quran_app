import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:system_quran/core/constant/color.dart';
import 'package:system_quran/users/view/users_screen.dart';
import '../admin/view/admin_screen.dart';
import '../controller/users_controller.dart';
import '../manager/view/manager_screen.dart';

class UserTabsScreen extends StatelessWidget {
  final UserController userController = Get.put(UserController());

  UserTabsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: userController.isAdmin ? 3 : 1,
      child: GetBuilder<UserController>(builder: (context) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('ادارة المستخدمين والمدراء'),
            centerTitle: true,
            backgroundColor: AppColor.primaryColor,
            bottom: TabBar(
              indicatorWeight: 2,
              indicatorSize: TabBarIndicatorSize.label,
              indicatorColor: const Color.fromARGB(255, 87, 49, 6),
              tabs: userController.isAdmin
                  ? const [
                      Tab(
                        child: Text(
                          'إدارة المستخدمين',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.white,
                            fontFamily: "Schyler",
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Tab(
                        child: Text(
                          'ادارة المدراء',
                          style: TextStyle(
                            color: Colors.white,
                            fontFamily: "Schyler",
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Tab(
                        child: Text(
                          'مدير النظام',
                          style: TextStyle(
                            color: Colors.white,
                            fontFamily: "Schyler",
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ]
                  : const [
                      Tab(
                        child: Text(
                          'إدارة المستخدمين',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.white,
                            fontFamily: "Schyler",
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
            ),
          ),
          body: TabBarView(
            children: userController.isAdmin
                ? [
                    UserScreen(),
                    AddManagerScreen(),
                    AddAdminScreen(),
                  ]
                : [
                    UserScreen(), // فقط تبويب المستخدمين
                  ],
          ),
        );
      }),
    );
  }
}
