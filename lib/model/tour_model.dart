import 'package:hive/hive.dart';

part 'tour_model.g.dart';

@HiveType(typeId: 1)
class Tour extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final DateTime date;

  @HiveField(2)
  final String description;

  @HiveField(3)
  final String location;

  @HiveField(4)
  final String remarks;

  @HiveField(5)
  final String? imagePath;

  Tour({
    required this.id,
    required this.date,
    required this.description,
    required this.location,
    required this.remarks,
    this.imagePath,
  });
}
