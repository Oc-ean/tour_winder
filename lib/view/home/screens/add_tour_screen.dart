import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:tour_winder/model/model.dart';
import 'package:tour_winder/utils/utils.dart';
import 'package:tour_winder/view/view.dart';
import 'package:tour_winder/view_model/view_model.dart';
import 'package:uuid/uuid.dart';

class AddTourScreen extends ConsumerStatefulWidget {
  final Tour? editTour;

  const AddTourScreen({
    super.key,
    this.editTour,
  });
  @override
  ConsumerState<AddTourScreen> createState() => _AddTourScreenState();
}

class _AddTourScreenState extends ConsumerState<AddTourScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _descriptionController;
  late final TextEditingController _locationController;
  late final TextEditingController _remarksController;
  String? _imagePath;

  @override
  void initState() {
    _descriptionController = TextEditingController(
      text: widget.editTour?.description ?? '',
    );
    _locationController = TextEditingController(
      text: widget.editTour?.location ?? '',
    );
    _remarksController = TextEditingController(
      text: widget.editTour?.remarks ?? '',
    );
    _imagePath = widget.editTour?.imagePath;

    if (widget.editTour != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(selectedDateProvider.notifier).state = widget.editTour!.date;
      });
    }
    super.initState();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      final directory = await getApplicationDocumentsDirectory();
      final fileName = '${const Uuid().v4()}.jpg';
      final savedImage = File('${directory.path}/$fileName');
      await File(pickedFile.path).copy(savedImage.path);

      setState(() {
        _imagePath = savedImage.path;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedDate = ref.watch(selectedDateProvider);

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
          addTourReminder,
          style: GoogleFonts.nunito(
            fontSize: 20,
            color: Colors.black,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                const SizedBox(height: 30),
                Hero(
                  tag: 'calendarHero',
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    height: 310,
                    decoration: BoxDecoration(
                      color: splashButtonColor,
                      borderRadius: BorderRadius.circular(25),
                    ),
                    width: double.infinity,
                    child: CalendarWidget(
                      onDateSelected: (date) {
                        ref.read(selectedDateProvider.notifier).state = date;
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                GestureDetector(
                  onTap: _pickImage,
                  child: Container(
                    height: 150,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: splashButtonColor,
                      borderRadius: BorderRadius.circular(15),
                      image: _imagePath != null
                          ? DecorationImage(
                              image: FileImage(File(_imagePath!)),
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                    child: _imagePath == null
                        ? const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.add_photo_alternate_outlined,
                                  size: 40, color: splash),
                              SizedBox(height: 8),
                              Text('Add Tour Image',
                                  style: TextStyle(color: splash)),
                            ],
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: 20),
                CustomTextField(
                  controller: TextEditingController(
                    text: DateFormat('yyyy-MM-dd').format(selectedDate),
                  ),
                  labelText: date,
                  hintText: date,
                  maxHeight: 56,
                  readOnly: true,
                ),
                const SizedBox(height: 20),
                CustomTextField(
                  controller: _descriptionController,
                  labelText: description,
                  hintText: description,
                  maxHeight: 56,
                  validator: (value) =>
                      value?.isEmpty ?? true ? 'Description required' : null,
                ),
                const SizedBox(height: 20),
                CustomTextField(
                  controller: _locationController,
                  labelText: location,
                  hintText: location,
                  maxHeight: 56,
                  icon: const Icon(Icons.search_outlined, color: splash),
                  validator: (value) =>
                      value?.isEmpty ?? true ? 'Location required' : null,
                ),
                const SizedBox(height: 20),
                CustomTextField(
                  controller: _remarksController,
                  labelText: remarks,
                  hintText: remarks,
                  maxLines: 3,
                ),
                const SizedBox(height: 24),
                ButtonTile(
                  boxRadius: 22,
                  color: splash,
                  text: save,
                  onTap: () async {
                    if (_formKey.currentState?.validate() ?? false) {
                      final tour = Tour(
                        id: const Uuid().v4(),
                        date: selectedDate,
                        description: _descriptionController.text,
                        location: _locationController.text,
                        remarks: _remarksController.text,
                        imagePath: _imagePath,
                      );
                      if (widget.editTour != null) {
                        await ref
                            .read(tourListProvider.notifier)
                            .editTour(widget.editTour!, tour);
                      } else {
                        await ref.read(tourListProvider.notifier).addTour(tour);
                      }
                    }
                    Navigator.pop(context);
                  },
                ),
                const SizedBox(height: 15),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _locationController.dispose();
    _remarksController.dispose();
    super.dispose();
  }
}
