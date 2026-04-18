// import 'package:flutter/material.dart';
// import 'package:foodie/core/database_helper.dart';
// import 'package:foodie/pages/login.dart';
// import 'package:foodie/pages/role_home.dart';
// import 'package:foodie/pages/welcome.dart';

// void main() {
//   runApp(const MyApp());
// }

// class MyApp extends StatelessWidget {
//   const MyApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       debugShowCheckedModeBanner: false,
//       title: 'Foodie',
//       theme: ThemeData(
//         primaryColor: Colors.deepOrange,
//         scaffoldBackgroundColor: const Color(0xfff5f5f5),
//       ),
//       home: const WelcomePage(),
//     );
//   }
// }

// class AppStartPage extends StatelessWidget {
//   const AppStartPage({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return FutureBuilder<bool>(
//       future: DatabaseHelper.instance.getIsLoggedIn(),
//       builder: (context, snapshot) {
//         if (snapshot.connectionState != ConnectionState.done) {
//           return const Scaffold(
//             body: Center(
//               child: CircularProgressIndicator(),
//             ),
//           );
//         }

//         if (snapshot.data == true) {
//           return const RoleHomePage();
//         }

//         return const LoginPage();
//       },
//     );
//   }
// }


import 'package:flutter/material.dart';
import 'package:foodie/core/database_helper.dart';
import 'package:foodie/pages/role_home.dart';
import 'package:foodie/pages/welcome.dart';
import 'package:foodie/widget/bottom_nav.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Foodie',

      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,

        // 🌿 Green Theme
        colorScheme: const ColorScheme.light(
          primary: Color(0xFF22C55E),
          secondary: Color(0xFF4ADE80),
        ),

        scaffoldBackgroundColor: const Color(0xFFF0FDF4),

        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          foregroundColor: Color(0xFF064E3B),
        ),

        fontFamily: 'Poppins',
      ),

      home: const WelcomePage(),
    );
  }
}

class AppStartPage extends StatelessWidget {
  const AppStartPage({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: DatabaseHelper.instance.getIsLoggedIn(),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (snapshot.data == true) {
          return const RoleHomePage();
        }

        return const BottomNavPage();
      },
    );
  }
}
