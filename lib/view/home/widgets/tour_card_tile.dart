import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:tour_winder/model/model.dart';
import 'package:tour_winder/utils/utils.dart';
import 'package:tour_winder/view/home/home.dart';

class TourCardTile extends StatelessWidget {
  final Tour tour;

  const TourCardTile({
    super.key,
    required this.tour,
  });

  @override
  Widget build(BuildContext context) {
    // Calculate remaining time
    final Duration timeLeft = tour.date.difference(DateTime.now());
    final days = timeLeft.inDays;
    final hours = timeLeft.inHours % 24;
    final minutes = timeLeft.inMinutes % 60;

    // Format date range
    final endDate =
        tour.date.add(const Duration(days: 3)); // Assuming 3N4D format
    final dateRangeText = '${DateFormat('MMM dd').format(tour.date)}-'
        '${DateFormat('MMM dd').format(endDate)} • 3N4D';

    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(_createRoute(tour));
      },
      child: Hero(
        tag: 'tourCard${tour.id}',
        flightShuttleBuilder: _flightShuttleBuilder,
        child: Material(
          color: Colors.transparent,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 19),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              color: splash,
            ),
            padding: const EdgeInsets.all(3),
            child: Row(
              children: [
                AnimatedContainer(
                  height: 132,
                  width: 132,
                  duration: const Duration(milliseconds: 200),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    image: DecorationImage(
                      image: tour.imagePath != null
                          ? FileImage(File(tour.imagePath!))
                          : AssetImage(tour.imagePath!) as ImageProvider,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        DateTile(
                          text: ' ${days}D : ${hours}H : ${minutes}M ',
                        ),
                        const SizedBox(height: 7),
                        Text(
                          dateRangeText,
                          style: GoogleFonts.nunito(
                            fontSize: 12,
                            color: splashTextColor,
                          ),
                        ),
                        Text(
                          tour.description,
                          style: GoogleFonts.nunito(
                            fontSize: 16,
                            color: splashTextColor,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          tour.location,
                          style: GoogleFonts.nunito(
                            fontSize: 12,
                            color: splashTextColor.withOpacity(0.8),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Route _createRoute(Tour tour) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) =>
          TourDetails(tour: tour),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(0.0, 1.0);
        const end = Offset.zero;
        const curve = Curves.easeInOut;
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
    );
  }

  Widget _flightShuttleBuilder(
    BuildContext flightContext,
    Animation<double> animation,
    HeroFlightDirection flightDirection,
    BuildContext fromHeroContext,
    BuildContext toHeroContext,
  ) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        return Material(
          color: Colors.transparent,
          child: ScaleTransition(
            scale: animation.drive(
              Tween<double>(begin: 1.0, end: 1.05).chain(
                CurveTween(curve: Curves.easeInOutCubic),
              ),
            ),
            child: flightDirection == HeroFlightDirection.push
                ? toHeroContext.widget
                : fromHeroContext.widget,
          ),
        );
      },
    );
  }
}
