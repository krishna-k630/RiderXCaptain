import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../services/media/image_pick_service.dart';
import '../../../../../shared/widgets/demo_banner.dart';
import '../../../../../shared/widgets/rx_button.dart';
import '../../../../../shared/widgets/rx_text_field.dart';
import '../../../domain/entities/driving_licence_info.dart';
import '../../../domain/entities/registration_enums.dart';
import '../../bloc/driving_licence_bloc.dart';
import '../../widgets/document_upload_card.dart';

class LicenceStep extends StatefulWidget {
  const LicenceStep({super.key, required this.onContinue, required this.onBack});

  final VoidCallback onContinue;
  final VoidCallback onBack;

  @override
  State<LicenceStep> createState() => _LicenceStepState();
}

class _LicenceStepState extends State<LicenceStep> {
  late final TextEditingController _number;
  late final TextEditingController _holder;

  @override
  void initState() {
    super.initState();
    final info = context.read<DrivingLicenceBloc>().state;
    _number = TextEditingController(text: info.licenceNumber);
    _holder = TextEditingController(text: info.holderName);
  }

  @override
  void dispose() {
    _number.dispose();
    _holder.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool issue}) async {
    final bloc = context.read<DrivingLicenceBloc>();
    final initial = issue
        ? bloc.state.issueDate ?? DateTime(2018)
        : bloc.state.expiryDate ?? DateTime.now().add(const Duration(days: 365));
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1990),
      lastDate: DateTime(nowYearPlus10()),
    );
    if (picked == null) return;
    bloc.update(
      issue
          ? bloc.state.copyWith(issueDate: picked)
          : bloc.state.copyWith(expiryDate: picked),
    );
  }

  int nowYearPlus10() => DateTime.now().year + 15;

  Future<void> _upload(DocumentType type, {bool demo = false}) async {
    final bloc = context.read<DrivingLicenceBloc>();
    if (demo) {
      await bloc.upload(
        type: type,
        fileName: 'demo_${type.name}.jpg',
        useDemoSample: true,
      );
      return;
    }
    final file = await ImagePickService().pickFromGallery();
    if (file == null) return;
    await bloc.upload(
      type: type,
      fileName: file.fileName,
      localPath: file.path,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DrivingLicenceBloc, DrivingLicenceInfo>(
      builder: (context, state) {
        final bloc = context.read<DrivingLicenceBloc>();
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            Text('Driving licence',
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            const DemoBanner(
              message: 'Simulated licence verification — demo samples only',
            ),
            const SizedBox(height: 16),
            RxTextField(
              label: 'Licence number',
              controller: _number,
              onChanged: (v) =>
                  bloc.update(state.copyWith(licenceNumber: v.toUpperCase())),
            ),
            const SizedBox(height: 14),
            RxTextField(
              label: 'Licence holder name',
              controller: _holder,
              onChanged: (v) => bloc.update(state.copyWith(holderName: v)),
            ),
            const SizedBox(height: 14),
            _DateTile(
              label: 'Issue date',
              value: state.issueDate,
              onTap: () => _pickDate(issue: true),
            ),
            const SizedBox(height: 12),
            _DateTile(
              label: 'Expiry date',
              value: state.expiryDate,
              onTap: () => _pickDate(issue: false),
              warning: state.isExpired ? 'Licence is expired' : null,
            ),
            const SizedBox(height: 16),
            DocumentUploadCard(
              title: 'Licence front',
              subtitle: 'Clear image of the front side',
              attachment: state.front,
              onUpload: () => _upload(DocumentType.licenceFront),
              onRemove: () => bloc.remove(DocumentType.licenceFront),
              onUseDemoSample: () =>
                  _upload(DocumentType.licenceFront, demo: true),
            ),
            const SizedBox(height: 12),
            DocumentUploadCard(
              title: 'Licence back',
              subtitle: 'Clear image of the back side',
              attachment: state.back,
              onUpload: () => _upload(DocumentType.licenceBack),
              onRemove: () => bloc.remove(DocumentType.licenceBack),
              onUseDemoSample: () =>
                  _upload(DocumentType.licenceBack, demo: true),
            ),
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

class _DateTile extends StatelessWidget {
  const _DateTile({
    required this.label,
    required this.value,
    required this.onTap,
    this.warning,
  });

  final String label;
  final DateTime? value;
  final VoidCallback onTap;
  final String? warning;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: InputDecorator(
            decoration: const InputDecoration(
              suffixIcon: Icon(Icons.calendar_today_outlined),
            ),
            child: Text(
              value == null
                  ? 'Select date'
                  : DateFormat('dd MMM yyyy').format(value!),
            ),
          ),
        ),
        if (warning != null) ...[
          const SizedBox(height: 6),
          Text(warning!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
        ],
      ],
    );
  }
}
