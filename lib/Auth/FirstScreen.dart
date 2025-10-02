// import 'package:allinone/Auth/LoginScreen.dart';
// import 'package:allinone/Auth/SignupScreen.dart';
// import 'package:allinone/Colors/Colors.dart';
// import 'package:flutter/material.dart';

// class FirstScreen extends StatelessWidget {
//   const FirstScreen({super.key, required Future<void> Function() onCompleted});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Container(
//         color: AppColors.secondaryColor,
//         child: Stack(
//           children: [
//             // Background with green top and curved blue bottom
//             Column(
//               children: [
//                 // Green top (70% of screen)
//                 Container(
//                   height: MediaQuery.of(context).size.height * 0.65,
//                   color: AppColors.secondaryColor,
//                 ),
//                 // Curved blue container (30% of screen)
//                 ClipPath(
//                   clipper: TopCurveClipper(),
//                   child: Container(
//                     height: MediaQuery.of(context).size.height * 0.35,
//                     color: AppColors.primaryColor,
//                   ),
//                 ),
//               ],
//             ),

//             // Content
//             Center(
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   // Logo image
//                   Container(
//                     margin: const EdgeInsets.only(bottom: 30),
//                     height: 200,
//                     width: 200,
//                     decoration: const BoxDecoration(
//                       image: DecorationImage(
//                         image: AssetImage('assets/logo-without-bg.png'),
//                         fit: BoxFit.contain,
//                       ),
//                     ),
//                   ),

//                   // First User
//                   SizedBox(
//                     width: 150,
//                     height: 50,
//                     child: ElevatedButton(
//                       onPressed: () {
//                         Navigator.pushReplacement(
//                           context,
//                           PageRouteBuilder(
//                             pageBuilder:
//                                 (context, animation, secondaryAnimation) =>
//                                     const SignUpScreen(),
//                             transitionsBuilder:
//                                 (
//                                   context,
//                                   animation,
//                                   secondaryAnimation,
//                                   child,
//                                 ) {
//                                   return FadeTransition(
//                                     opacity: animation,
//                                     child: child,
//                                   );
//                                 },
//                           ),
//                         );
//                       },
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: AppColors.primaryColor,
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(10),
//                         ),
//                         elevation: 5,
//                       ),
//                       child: const Text(
//                         'First User',
//                         style: TextStyle(
//                           fontSize: 18,
//                           color: Colors.white,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: 80),

//                   // Login button
//                   SizedBox(
//                     width: 150,
//                     height: 50,
//                     child: ElevatedButton(
//                       onPressed: () {
//                         Navigator.push(context, _createRoute());
//                       },
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: const Color(0xFF40897F),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(10),
//                         ),
//                         elevation: 5,
//                       ),
//                       child: const Text(
//                         'Login',
//                         style: TextStyle(
//                           fontSize: 18,
//                           color: Colors.white,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Route _createRoute() {
//     return PageRouteBuilder(
//       pageBuilder: (context, animation, secondaryAnimation) =>
//           const LoginScreen(),
//       transitionsBuilder: (context, animation, secondaryAnimation, child) {
//         // Blue background expansion animation
//         final expandAnimation = CurvedAnimation(
//           parent: animation,
//           curve: Curves.fastOutSlowIn,
//         );

//         return Stack(
//           children: [
//             // Animated blue background
//             AnimatedBuilder(
//               animation: expandAnimation,
//               builder: (context, child) {
//                 return ClipPath(
//                   clipper: BackgroundExpansionClipper(
//                     progress: expandAnimation.value,
//                   ),
//                   child: Container(color: AppColors.primaryColor),
//                 );
//               },
//             ),
//             // Fade in the login screen content
//             FadeTransition(opacity: animation, child: child),
//           ],
//         );
//       },
//       transitionDuration: const Duration(milliseconds: 800),
//     );
//   }
// }

// // Custom clipper for background expansion animation
// class BackgroundExpansionClipper extends CustomClipper<Path> {
//   final double progress;

//   BackgroundExpansionClipper({required this.progress});

//   @override
//   Path getClip(Size size) {
//     final path = Path();

//     // Start from bottom center
//     path.moveTo(size.width / 2, size.height);

//     // Create a curve that expands upward based on progress
//     final curveHeight = size.height * (1 - progress);
//     path.quadraticBezierTo(
//       size.width / 2,
//       curveHeight,
//       size.width,
//       size.height,
//     );
//     path.lineTo(0, size.height);
//     path.close();

//     return path;
//   }

//   @override
//   bool shouldReclip(covariant CustomClipper<Path> oldClipper) => true;
// }

// // Custom clipper for the curved top (now curving the blue section)
// class TopCurveClipper extends CustomClipper<Path> {
//   @override
//   Path getClip(Size size) {
//     var path = Path();
//     path.moveTo(0, 40); // Start 40px from top
//     path.quadraticBezierTo(
//       size.width / 2,
//       -20, // Curve upwards
//       size.width,
//       40,
//     );
//     path.lineTo(size.width, size.height);
//     path.lineTo(0, size.height);
//     path.close();
//     return path;
//   }

//   @override
//   bool shouldReclip(CustomClipper<Path> oldClipper) => false;
// }

import 'dart:ui';

import 'package:allinone/Auth/LoginScreen.dart';
import 'package:allinone/Auth/SignupScreen.dart';
import 'package:allinone/Colors/Colors.dart';
import 'package:flutter/material.dart';

class FirstScreen extends StatelessWidget {
  const FirstScreen({super.key, required Future<void> Function() onCompleted});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background Image with Blur Effect
          Container(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/backgrounds/firstpage.png'),
                fit: BoxFit.cover,
              ),
            ),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 1.0, sigmaY: 1.0),
              child: Container(color: Colors.black.withOpacity(0.5)),
            ),
          ),

          // Content
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo image
                Container(
                  margin: const EdgeInsets.only(bottom: 30),
                  height: 200,
                  width: 200,
                  decoration: const BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage('assets/logo-without-bg-black.png'),
                      fit: BoxFit.contain,
                    ),
                  ),
                ),

                // First User Button
                SizedBox(
                  width: 200,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        PageRouteBuilder(
                          pageBuilder:
                              (context, animation, secondaryAnimation) =>
                                  const SignUpScreen(),
                          transitionsBuilder:
                              (context, animation, secondaryAnimation, child) {
                                return FadeTransition(
                                  opacity: animation,
                                  child: child,
                                );
                              },
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      elevation: 8,
                      shadowColor: Colors.black.withOpacity(0.3),
                    ),
                    child: const Text(
                      'First User',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 30),

                // Login button
                SizedBox(
                  width: 200,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(context, _createRoute());
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.primaryColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                        side: BorderSide(
                          color: AppColors.primaryColor,
                          width: 2,
                        ),
                      ),
                      elevation: 8,
                      shadowColor: Colors.black.withOpacity(0.3),
                    ),
                    child: const Text(
                      'Login',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // // App Name/Title at the bottom
          // Positioned(
          //   bottom: 40,
          //   left: 0,
          //   right: 0,
          //   child: Column(
          //     children: [
          //       Text(
          //         'GoPlanner',
          //         style: TextStyle(
          //           fontSize: 28,
          //           fontWeight: FontWeight.bold,
          //           color: Colors.white,
          //           shadows: [
          //             Shadow(
          //               blurRadius: 10.0,
          //               color: Colors.black.withOpacity(0.5),
          //               offset: Offset(2.0, 2.0),
          //             ),
          //           ],
          //         ),
          //       ),
          //       SizedBox(height: 8),
          //       Text(
          //         'Plan Your Perfect Journey',
          //         style: TextStyle(
          //           fontSize: 16,
          //           color: Colors.white.withOpacity(0.9),
          //           fontWeight: FontWeight.w500,
          //           shadows: [
          //             Shadow(
          //               blurRadius: 5.0,
          //               color: Colors.black.withOpacity(0.5),
          //               offset: Offset(1.0, 1.0),
          //             ),
          //           ],
          //         ),
          //       ),
          //     ],
          //   ),
          // ),
        ],
      ),
    );
  }

  Route _createRoute() {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) =>
          const LoginScreen(),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        // Background expansion animation
        final expandAnimation = CurvedAnimation(
          parent: animation,
          curve: Curves.fastOutSlowIn,
        );

        return Stack(
          children: [
            // Animated background
            AnimatedBuilder(
              animation: expandAnimation,
              builder: (context, child) {
                return Container(
                  color: AppColors.primaryColor.withOpacity(
                    expandAnimation.value,
                  ),
                );
              },
            ),
            // Fade in the login screen content
            FadeTransition(opacity: animation, child: child),
          ],
        );
      },
      transitionDuration: const Duration(milliseconds: 800),
    );
  }
}
