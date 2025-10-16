import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:tour_winder/utils/utils.dart';

class ReusableListviewBuilder extends StatefulWidget {
  final List<String> data;
  final String currentValue;

  const ReusableListviewBuilder({
    super.key,
    required this.data,
    required this.currentValue,
  });

  @override
  _ReusableListviewBuilderState createState() =>
      _ReusableListviewBuilderState();
}

class _ReusableListviewBuilderState extends State<ReusableListviewBuilder> {
  late ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToCurrentItem());
  }

  void _scrollToCurrentItem() {
    final index = widget.data.indexOf(widget.currentValue);
    if (index != -1) {
      _scrollController.animateTo(
        index * 58.0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 35,
      child: ListView.separated(
        controller: _scrollController,
        physics: const BouncingScrollPhysics(),
        shrinkWrap: true,
        clipBehavior: Clip.none,
        scrollDirection: Axis.horizontal,
        itemCount: widget.data.length,
        itemBuilder: (context, index) {
          final result = widget.data[index];
          final isCurrentValue = result == widget.currentValue;
          return AnimatedContainer(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              border: isCurrentValue ? Border.all(color: splash) : null,
              color: isCurrentValue ? splashButtonColor.withOpacity(0.5) : null,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Center(
              child: Text(
                result,
                style: GoogleFonts.nunito(
                  fontSize: 17,
                  color: isCurrentValue ? splash : splash.withOpacity(0.2),
                ),
              ),
            ),
          );
        },
        separatorBuilder: (context, index) => const SizedBox(width: 24),
      ),
    );
  }
}
