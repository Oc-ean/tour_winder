import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:tour_winder/model/model.dart';
import 'package:tour_winder/utils/utils.dart';
import 'package:tour_winder/view/view.dart';

class TourDetails extends ConsumerWidget {
  final Tour tour;
  const TourDetails({super.key, required this.tour});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final height = MediaQuery.of(context).size.height;

    // Calculate time remaining
    final Duration timeLeft = tour.date.difference(DateTime.now());
    final days = timeLeft.inDays;
    final hours = timeLeft.inHours % 24;
    final minutes = timeLeft.inMinutes % 60;

    // Calculate date range (assuming 3N4D format)
    final endDate = tour.date.add(const Duration(days: 3));
    final dateRangeText = '${DateFormat('MMM dd').format(tour.date)}-'
        '${DateFormat('MMM dd').format(endDate)} • 3N4D';

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Center(
          child: ButtonTile(
            boxRadius: 22,
            height: 40,
            width: 40,
            color: Colors.transparent,
            borderColor: splash,
            icon: const Icon(Icons.arrow_back_outlined, color: splash),
            onTap: () => Navigator.pop(context),
          ),
        ),
        title: Text(
          tourDetails,
          style: GoogleFonts.nunito(
            fontSize: 20,
            color: Colors.black,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 24),
            Expanded(
              child: Hero(
                tag: 'tourCard${tour.id}',
                child: Material(
                  color: Colors.transparent,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: const BoxDecoration(
                      color: splashButtonColor,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(25),
                        topRight: Radius.circular(25),
                      ),
                    ),
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 12),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding:
                                const EdgeInsets.symmetric(horizontal: 5.5),
                            width: double.infinity,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(22),
                              color: splash,
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 6),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(22),
                                  child: tour.imagePath != null
                                      ? Image.file(
                                          File(tour.imagePath!),
                                          height: height * 0.4,
                                          width: double.infinity,
                                          fit: BoxFit.cover,
                                        )
                                      : const Icon(
                                          Icons.image,
                                          size: 25,
                                        ),
                                ),
                                const SizedBox(height: 15),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      DateTile(
                                        text:
                                            ' ${days}D : ${hours}H : ${minutes}M ',
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        dateRangeText,
                                        style: GoogleFonts.nunito(
                                          fontSize: 17,
                                          color: splashTextColor,
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        tour.description,
                                        style: GoogleFonts.nunito(
                                          fontSize: 17,
                                          color: splashTextColor,
                                        ),
                                      ),
                                      Text(
                                        tour.location,
                                        style: GoogleFonts.nunito(
                                          fontSize: 14,
                                          color: splashTextColor,
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      if (tour.remarks.isNotEmpty) ...[
                                        Text(
                                          tour.remarks,
                                          style: GoogleFonts.nunito(
                                            fontSize: 14,
                                            color: splashTextColor,
                                          ),
                                        ),
                                        const SizedBox(height: 10),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                          ButtonTile(
                            boxRadius: 22,
                            color: splash,
                            text: edit,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => AddTourScreen(
                                    editTour: tour,
                                  ),
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 5),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
