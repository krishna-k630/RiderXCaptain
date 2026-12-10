import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/utils/validators.dart';
import '../../../../../services/media/image_pick_service.dart';
import '../../../../../shared/widgets/rx_button.dart';
import '../../../../../shared/widgets/rx_text_field.dart';
import '../../../domain/entities/registration_enums.dart';
import '../../cubits/personal_information_cubit.dart';

class PersonalInfoStep extends StatefulWidget {
  const PersonalInfoStep({super.key, required this.onContinue});

  final VoidCallback onContinue;

  @override
  State<PersonalInfoStep> createState() => _PersonalInfoStepState();
}

class _PersonalInfoStepState extends State<PersonalInfoStep> {
  late final TextEditingController _name;
  late final TextEditingController _email;
  late final TextEditingController _address;
  late final TextEditingController _city;
  late final TextEditingController _state;
  late final TextEditingController _pincode;
  late final TextEditingController _emergency;

  @override
  void initState() {
    super.initState();
    final info = context.read<PersonalInformationCubit>().state.info;
    _name = TextEditingController(text: info.fullName);
    _email = TextEditingController(text: info.email);
    _address = TextEditingController(text: info.address);
    _city = TextEditingController(text: info.city);
    _state = TextEditingController(text: info.state);
    _pincode = TextEditingController(text: info.pincode);
    _emergency = TextEditingController(text: info.emergencyContact);
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _address.dispose();
    _city.dispose();
    _state.dispose();
    _pincode.dispose();
    _emergency.dispose();
    super.dispose();
  }

  void _syncText() {
    final cubit = context.read<PersonalInformationCubit>();
    cubit.update(
      cubit.state.info.copyWith(
        fullName: _name.text,
        email: _email.text,
        address: _address.text,
        city: _city.text,
        state: _state.text,
        pincode: _pincode.text,
        emergencyContact: _emergency.text,
      ),
    );
  }

  Future<void> _pickPhoto() async {
    final cubit = context.read<PersonalInformationCubit>();
    final source = await showModalBottomSheet<ImageSourceChoice>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Gallery'),
              onTap: () => Navigator.pop(context, ImageSourceChoice.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Camera'),
              onTap: () => Navigator.pop(context, ImageSourceChoice.camera),
            ),
            ListTile(
              leading: const Icon(Icons.science_outlined),
              title: const Text('Use demo sample photo'),
              onTap: () => Navigator.pop(context, ImageSourceChoice.demo),
            ),
          ],
        ),
      ),
    );
    if (source == null || !mounted) return;
    if (source == ImageSourceChoice.demo) {
      cubit.update(
        cubit.state.info.copyWith(profilePhotoDemoKey: 'demo_profile'),
      );
      return;
    }
    final picker = ImagePickService();
    final file = source == ImageSourceChoice.camera
        ? await picker.pickFromCamera()
        : await picker.pickFromGallery();
    if (file == null || !mounted) return;
    cubit.update(cubit.state.info.copyWith(profilePhotoPath: file.path));
  }

  Future<void> _pickDob() async {
    final cubit = context.read<PersonalInformationCubit>();
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: cubit.state.info.dateOfBirth ?? DateTime(now.year - 25),
      firstDate: DateTime(1950),
      lastDate: DateTime(now.year - 18),
    );
    if (picked != null) {
      cubit.update(cubit.state.info.copyWith(dateOfBirth: picked));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PersonalInformationCubit, PersonalInformationState>(
      builder: (context, state) {
        final info = state.info;
        final cubit = context.read<PersonalInformationCubit>();
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            Text('Personal information',
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(
              'Tell us about yourself. Mobile number is locked to your login.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 20),
            Center(
              child: GestureDetector(
                onTap: _pickPhoto,
                child: CircleAvatar(
                  radius: 48,
                  backgroundColor: AppColors.primaryLight,
                  child: Icon(
                    info.profilePhotoDemoKey != null ||
                            info.profilePhotoPath != null
                        ? Icons.person
                        : Icons.add_a_photo_outlined,
                    size: 40,
                    color: AppColors.primaryDark,
                  ),
                ),
              ),
            ),
            Center(
              child: TextButton(
                onPressed: _pickPhoto,
                child: const Text('Add profile photo'),
              ),
            ),
            RxTextField(
              label: 'Full name',
              hint: 'As per government ID',
              controller: _name,
              onChanged: (_) => _syncText(),
              validator: (v) => Validators.requiredField(v, field: 'Full name'),
            ),
            const SizedBox(height: 14),
            RxTextField(
              label: 'Mobile number',
              enabled: false,
              controller: TextEditingController(text: info.mobileNumber),
            ),
            const SizedBox(height: 14),
            RxTextField(
              label: 'Email address',
              keyboardType: TextInputType.emailAddress,
              controller: _email,
              onChanged: (_) => _syncText(),
              validator: Validators.email,
            ),
            const SizedBox(height: 14),
            Text('Date of birth', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            InkWell(
              onTap: _pickDob,
              borderRadius: BorderRadius.circular(14),
              child: InputDecorator(
                decoration: const InputDecoration(
                  hintText: 'Select date',
                  suffixIcon: Icon(Icons.calendar_today_outlined),
                ),
                child: Text(
                  info.dateOfBirth == null
                      ? 'Select date'
                      : DateFormat('dd MMM yyyy').format(info.dateOfBirth!),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text('Gender (optional)',
                style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: Gender.values.map((g) {
                return ChoiceChip(
                  label: Text(g.name),
                  selected: info.gender == g,
                  onSelected: (_) => cubit.setGender(g),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            RxTextField(
              label: 'Residential address',
              controller: _address,
              onChanged: (_) => _syncText(),
            ),
            const SizedBox(height: 14),
            RxTextField(
              label: 'City',
              controller: _city,
              onChanged: (_) => _syncText(),
            ),
            const SizedBox(height: 14),
            RxTextField(
              label: 'State',
              controller: _state,
              onChanged: (_) => _syncText(),
            ),
            const SizedBox(height: 14),
            RxTextField(
              label: 'Pincode',
              keyboardType: TextInputType.number,
              maxLength: 6,
              controller: _pincode,
              onChanged: (_) => _syncText(),
              validator: Validators.pincode,
            ),
            const SizedBox(height: 14),
            RxTextField(
              label: 'Emergency contact',
              keyboardType: TextInputType.phone,
              maxLength: 10,
              controller: _emergency,
              onChanged: (_) => _syncText(),
              validator: Validators.mobileNumber,
            ),
            const SizedBox(height: 24),
            RxButton(
              label: 'Save & continue',
              onPressed: () {
                _syncText();
                final error = cubit.validate();
                if (error != null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(error)),
                  );
                  return;
                }
                widget.onContinue();
              },
            ),
          ],
        );
      },
    );
  }
}

enum ImageSourceChoice { gallery, camera, demo }
