import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

import '../model/tour_model.dart';

final tourBoxProvider = Provider((ref) => Hive.box<Tour>('tours'));

final selectedDateProvider = StateProvider<DateTime>((ref) => DateTime.now());

final tourListProvider = StateNotifierProvider<TourNotifier, List<Tour>>((ref) {
  final box = ref.watch(tourBoxProvider);
  return TourNotifier(box);
});

class TourNotifier extends StateNotifier<List<Tour>> {
  final Box<Tour> box;

  TourNotifier(this.box) : super(box.values.toList());

  Future<void> addTour(Tour tour) async {
    await box.put(tour.id, tour);
    state = box.values.toList();
  }

  Future<void> editTour(Tour oldTour, Tour newTour) async {
    await box.delete(oldTour.id);
    await box.put(newTour.id, newTour);
    state = box.values.toList();
  }

  Future<void> deleteTour(String id) async {
    await box.delete(id);
    state = box.values.toList();
  }
}
