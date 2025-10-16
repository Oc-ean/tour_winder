import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:tour_winder/utils/utils.dart';
import 'package:tour_winder/view/home/home.dart';
import 'package:tour_winder/view_model/view_model.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});
  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _heightAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );

    _heightAnimation =
        Tween<double>(begin: 1.0, end: 0.7).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));

    _fadeAnimation =
        Tween<double>(begin: 1.0, end: 0.0).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    ));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _navigateToAddTour() async {
    await _controller.forward();
    Navigator.of(context)
        .push(
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                const AddTourScreen(),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
              return FadeTransition(opacity: animation, child: child);
            },
          ),
        )
        .then((_) => _controller.reverse());
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  @override
  Widget build(BuildContext context) {
    final currentYear = DateTime.now().year.toString();
    final currentMonth = month[DateTime.now().month - 1];
    final user = ref.watch(userProvider);
    final tours = ref.watch(tourListProvider);

    return Scaffold(
      body: SafeArea(
        child: Material(
          color: Colors.transparent,
          child: Column(
            children: [
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _getGreeting(),
                          style: GoogleFonts.nunito(
                            fontSize: 14,
                            color: splash,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          user?.userName ?? 'John Doe',
                          style: GoogleFonts.nunito(
                            fontSize: 22,
                            color: splash,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    ButtonTile(
                      boxRadius: 22,
                      color: Colors.transparent,
                      borderColor: splash,
                      height: 40,
                      icon: const Icon(Icons.add),
                      text: addTour,
                      width: 122,
                      textColor: splash,
                      onTap: _navigateToAddTour,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: ReusableListviewBuilder(
                  data: year,
                  currentValue: currentYear,
                ),
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: ReusableListviewBuilder(
                  data: month,
                  currentValue: currentMonth,
                ),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (context, child) {
                    return Container(
                      decoration: const BoxDecoration(
                        color: splashButtonColor,
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(25),
                          topRight: Radius.circular(25),
                        ),
                      ),
                      child: Column(
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            height: MediaQuery.of(context).size.height *
                                0.38 *
                                _heightAnimation.value,
                            child: Opacity(
                              opacity: _fadeAnimation.value,
                              child: Hero(
                                tag: 'calendarHero',
                                child: CalendarWidget(),
                              ),
                            ),
                          ),
                          const Divider(thickness: 1),
                          Expanded(
                            child: tours.isEmpty
                                ? Center(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Image.asset(
                                          emptyTour,
                                          height: 200,
                                        ),
                                        const SizedBox(height: 16),
                                        Text(
                                          'No tours planned yet!\nTap + to add your first tour.',
                                          textAlign: TextAlign.center,
                                          style: GoogleFonts.nunito(
                                            fontSize: 16,
                                            color:
                                                splash.withValues(alpha: 0.5),
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                : ListView.builder(
                                    itemCount: tours.length,
                                    padding: const EdgeInsets.only(
                                        top: 8, bottom: 16),
                                    itemBuilder: (context, index) {
                                      final tour = tours[index];
                                      return Padding(
                                        padding:
                                            const EdgeInsets.only(bottom: 16.0),
                                        child: Dismissible(
                                          key: Key(tour.id),
                                          direction:
                                              DismissDirection.endToStart,
                                          background: Container(
                                            alignment: Alignment.centerRight,
                                            padding: const EdgeInsets.only(
                                                right: 24),
                                            margin: const EdgeInsets.symmetric(
                                                horizontal: 19),
                                            decoration: BoxDecoration(
                                              color: Colors.red,
                                              borderRadius:
                                                  BorderRadius.circular(24),
                                            ),
                                            child: const Icon(
                                              Icons.delete_outline,
                                              color: Colors.white,
                                            ),
                                          ),
                                          onDismissed: (direction) {
                                            ref
                                                .read(tourListProvider.notifier)
                                                .deleteTour(tour.id);
                                          },
                                          child: TourCardTile(tour: tour),
                                        ),
                                      );
                                    },
                                  ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
