import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tour_winder/utils/utils.dart';
import 'package:tour_winder/view/view.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:tour_winder/view_model/view_model.dart';

class EnterUserNameScreen extends ConsumerStatefulWidget {
  const EnterUserNameScreen({super.key});

  @override
  EnterUserNameScreenState createState() => EnterUserNameScreenState();
}

class EnterUserNameScreenState extends ConsumerState<EnterUserNameScreen>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  final TextEditingController _usernameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _fadeAnimation =
        Tween<double>(begin: 1.0, end: 0.0).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    ));
  }

  @override
  void dispose() {
    _controller.dispose();
    _usernameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: splash,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FadeTransition(
                  opacity: _fadeAnimation,
                  child: Text(
                    appName,
                    style: GoogleFonts.nunitoSans(
                        fontSize: 30, color: splashTextColor),
                  ),
                ),
                const SizedBox(height: 10),
                FadeTransition(
                  opacity: _fadeAnimation,
                  child: Text(
                    'Enter your username',
                    style: GoogleFonts.nunitoSans(
                        fontSize: 13, color: splashTextColor),
                  ),
                ),
                const SizedBox(height: 20),
                CustomTextField(
                  controller: _usernameController,
                  labelText: 'Username',
                  hintText: 'Username',
                  color: Colors.white,
                  borderColor: Colors.white,
                ),
                const SizedBox(height: 20),
                FadeTransition(
                  opacity: _fadeAnimation,
                  child: ButtonTile(
                    boxRadius: 22,
                    text: getstarted,
                    textColor: splash,
                    onTap: () => _saveAndNavigate(context),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _saveAndNavigate(BuildContext context) async {
    final userName = _usernameController.text.trim();
    if (userName.isNotEmpty) {
      ref.read(userProvider.notifier).setUserName(userName);
      await _controller.forward();
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) =>
              const HomeScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            const begin = Offset(1.0, 0.0);
            const end = Offset.zero;
            const curve = Curves.easeInOutCubic;
            var tween =
                Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
            var offsetAnimation = animation.drive(tween);

            return SlideTransition(
              position: offsetAnimation,
              child: FadeTransition(
                opacity: animation,
                child: child,
              ),
            );
          },
          transitionDuration: const Duration(milliseconds: 500),
        ),
      );
    }
  }
}
