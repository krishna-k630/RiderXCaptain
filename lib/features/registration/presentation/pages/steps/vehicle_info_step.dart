import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../services/media/image_pick_service.dart';
import '../../../../../shared/widgets/rx_button.dart';
import '../../../../../shared/widgets/rx_text_field.dart';
import '../../../../vehicle/presentation/bloc/vehicle_registration_bloc.dart';
import '../../../domain/entities/registration_enums.dart';
import '../../../domain/entities/vehicle_info.dart';

class VehicleInfoStep extends StatefulWidget {
  const VehicleInfoStep({
    super.key,
    required this.onContinue,
    required this.onBack,
  });

  final VoidCallback onContinue;
  final VoidCallback onBack;

  @override
  State<VehicleInfoStep> createState() => _VehicleInfoStepState();
}

class _VehicleInfoStepState extends State<VehicleInfoStep> {
  late final TextEditingController _reg;
  late final TextEditingController _colour;
  late final TextEditingController _capacity;

  @override
  void initState() {
    super.initState();
    final info = context.read<VehicleRegistrationBloc>().state;
    _reg = TextEditingController(text: info.registrationNumber);
    _colour = TextEditingController(text: info.colour);
    _capacity = TextEditingController(
      text: info.passengerCapacity?.toString() ?? '',
    );
  }

  @override
  void dispose() {
    _reg.dispose();
    _colour.dispose();
    _capacity.dispose();
    super.dispose();
  }

  IconData _iconFor(VehicleCategory category) => switch (category) {
        VehicleCategory.bike => Icons.two_wheeler,
        VehicleCategory.auto => Icons.electric_rickshaw,
        VehicleCategory.miniCab => Icons.directions_car,
        VehicleCategory.sedan => Icons.airport_shuttle,
        VehicleCategory.suv => Icons.directions_car_filled,
      };

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<VehicleRegistrationBloc, VehicleInfo>(
      builder: (context, state) {
        final bloc = context.read<VehicleRegistrationBloc>();
        final manufacturers = state.category == null
            ? <String>[]
            : bloc.repository.manufacturersFor(state.category!);
        final models = state.category == null || state.manufacturer.isEmpty
            ? <String>[]
            : bloc.repository.modelsFor(
                category: state.category!,
                manufacturer: state.manufacturer,
              );

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            Text('Vehicle information',
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(
              'Choose your vehicle category. Details stay in the bloc — not hardcoded in UI.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: VehicleCategory.values.map((category) {
                final selected = state.category == category;
                return InkWell(
                  onTap: () => bloc.selectCategory(category),
                  borderRadius: BorderRadius.circular(16),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: (MediaQuery.sizeOf(context).width - 60) / 2,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: selected
                          ? AppColors.primaryLight
                          : Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: selected ? AppColors.primary : AppColors.border,
                        width: selected ? 1.6 : 1,
                      ),
                    ),
                    child: Column(
                      children: [
                        Icon(_iconFor(category),
                            color: AppColors.primaryDark, size: 32),
                        const SizedBox(height: 8),
                        Text(category.label,
                            style: Theme.of(context).textTheme.titleSmall),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            if (state.category != null) ...[
              const SizedBox(height: 18),
              DropdownButtonFormField<String>(
                // ignore: deprecated_member_use
                value: state.manufacturer.isEmpty ? null : state.manufacturer,
                decoration: const InputDecoration(labelText: 'Manufacturer'),
                items: manufacturers
                    .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                    .toList(),
                onChanged: (v) {
                  if (v == null) return;
                  bloc.update(
                    state.copyWith(manufacturer: v, model: ''),
                  );
                },
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                // ignore: deprecated_member_use
                value: state.model.isEmpty ? null : state.model,
                decoration: const InputDecoration(labelText: 'Model'),
                items: models
                    .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                    .toList(),
                onChanged: (v) {
                  if (v == null) return;
                  bloc.update(state.copyWith(model: v));
                },
              ),
              const SizedBox(height: 14),
              RxTextField(
                label: 'Registration number',
                controller: _reg,
                onChanged: (v) => bloc.update(
                  state.copyWith(registrationNumber: v.toUpperCase()),
                ),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<int>(
                // ignore: deprecated_member_use
                value: state.manufacturingYear,
                decoration: const InputDecoration(labelText: 'Manufacturing year'),
                items: [
                  for (var y = DateTime.now().year; y >= 2005; y--)
                    DropdownMenuItem(value: y, child: Text('$y')),
                ],
                onChanged: (v) =>
                    bloc.update(state.copyWith(manufacturingYear: v)),
              ),
              const SizedBox(height: 14),
              RxTextField(
                label: 'Colour',
                controller: _colour,
                onChanged: (v) => bloc.update(state.copyWith(colour: v)),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<FuelType>(
                // ignore: deprecated_member_use
                value: state.fuelType,
                decoration: const InputDecoration(labelText: 'Fuel type'),
                items: FuelType.values
                    .map(
                      (f) => DropdownMenuItem(
                        value: f,
                        child: Text(f.name.toUpperCase()),
                      ),
                    )
                    .toList(),
                onChanged: (v) => bloc.update(state.copyWith(fuelType: v)),
              ),
              const SizedBox(height: 14),
              RxTextField(
                label: 'Passenger capacity',
                keyboardType: TextInputType.number,
                controller: _capacity,
                onChanged: (v) => bloc.update(
                  state.copyWith(passengerCapacity: int.tryParse(v)),
                ),
              ),
              const SizedBox(height: 16),
              Text('Vehicle photographs',
                  style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  ...state.photos.asMap().entries.map(
                        (e) => Chip(
                          label: Text(e.value.fileName ?? 'Photo ${e.key + 1}'),
                          onDeleted: () => bloc.removePhotoAt(e.key),
                        ),
                      ),
                  ActionChip(
                    avatar: const Icon(Icons.add_a_photo_outlined),
                    label: const Text('Add photo'),
                    onPressed: () async {
                      final file = await ImagePickService().pickFromGallery();
                      if (file != null) {
                        await bloc.addPhoto(
                          fileName: file.fileName,
                          localPath: file.path,
                        );
                      }
                    },
                  ),
                  ActionChip(
                    avatar: const Icon(Icons.science_outlined),
                    label: const Text('Demo photo'),
                    onPressed: () => bloc.addPhoto(
                      fileName: 'demo_vehicle.jpg',
                      useDemoSample: true,
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 24),
            RxButton(
              label: 'Save & continue',
              onPressed: () {
                final err = bloc.validate();
                if (err != null) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(err)));
                  return;
                }
                widget.onContinue();
              },
            ),
            const SizedBox(height: 8),
            RxButton(
              label: 'Back',
              variant: RxButtonVariant.outline,
              onPressed: widget.onBack,
            ),
          ],
        );
      },
    );
  }
}
