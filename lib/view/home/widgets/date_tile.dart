import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:tour_winder/utils/colors.dart';

class DateTile extends StatelessWidget {
  final String text;
  const DateTile({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: splashTextColor),
      ),
      child: Text(
        text,
        style: GoogleFonts.nunito(fontSize: 14, color: splashTextColor),
      ),
    );
  }
}
