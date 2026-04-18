import 'package:flutter/material.dart';
import 'package:foodie/core/database_helper.dart';
import 'package:foodie/pages/owner_dashboard.dart';
import 'package:foodie/pages/rider_dashboard.dart';
import 'package:foodie/widget/bottom_nav.dart';

class RoleHomePage extends StatelessWidget {
  const RoleHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String?>(
      future: DatabaseHelper.instance.getCurrentUserRole(),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        switch (snapshot.data) {
          case 'restaurant_owner':
            return const OwnerDashboardPage();
          case 'delivery_person':
            return const RiderDashboardPage();
          case 'customer':
            return const BottomNavPage();
          default:
            return const BottomNavPage();
        }
      },
    );
  }
}
