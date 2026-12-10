import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/utils/validators.dart';
import '../../../../../services/media/image_pick_service.dart';
import '../../../../../shared/widgets/demo_banner.dart';
import '../../../../../shared/widgets/rx_button.dart';
import '../../../../../shared/widgets/rx_text_field.dart';
import '../../../../kyc/presentation/bloc/kyc_bloc.dart';
import '../../../domain/entities/registration_enums.dart';
import '../../widgets/document_upload_card.dart';

class IdentityStep extends StatefulWidget {
  const IdentityStep({super.key, required this.onContinue, required this.onBack});

  final VoidCallback onContinue;
  final VoidCallback onBack;

  @override
  State<IdentityStep> createState() => _IdentityStepState();
}

class _IdentityStepState extends State<IdentityStep> {
  late final TextEditingController _aadhaar;
  late final TextEditingController _pan;

  @override
  void initState() {
    super.initState();
    final identity = context.read<KycBloc>().state.identity;
    _aadhaar = TextEditingController(text: identity.aadhaarNumber);
    _pan = TextEditingController(text: identity.panNumber);
  }

  @override
  void dispose() {
    _aadhaar.dispose();
    _pan.dispose();
    super.dispose();
  }

  Future<void> _upload(DocumentType type, {bool demo = false}) async {
    final bloc = context.read<KycBloc>();
    if (demo) {
      bloc.add(
        KycDocumentUploadRequested(
          type: type,
          fileName: 'demo_${type.name}.jpg',
          useDemoSample: true,
        ),
      );
      return;
    }
    final file = await ImagePickService().pickFromGallery();
    if (file == null) return;
    bloc.add(
      KycDocumentUploadRequested(
        type: type,
        fileName: file.fileName,
        localPath: file.path,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<KycBloc, KycState>(
      builder: (context, state) {
        final identity = state.identity;
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            Text('Identity verification',
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            const DemoBanner(
              message: 'Demo only — do not upload real Aadhaar/PAN documents',
            ),
            const SizedBox(height: 16),
            RxTextField(
              label: 'Aadhaar (last 4 digits only)',
              hint: '1234',
              maxLength: 4,
              keyboardType: TextInputType.number,
              controller: _aadhaar,
              onChanged: (v) =>
                  context.read<KycBloc>().add(KycAadhaarNumberChanged(v)),
              validator: Validators.aadhaarLast4,
            ),
            const SizedBox(height: 14),
            RxTextField(
              label: 'PAN number',
              hint: 'ABCDE1234F',
              maxLength: 10,
              controller: _pan,
              onChanged: (v) =>
                  context.read<KycBloc>().add(KycPanNumberChanged(v)),
              validator: Validators.pan,
            ),
            const SizedBox(height: 16),
            DocumentUploadCard(
              title: 'Aadhaar / ID document',
              subtitle: 'Front side sample for demo verification',
              attachment: identity.aadhaar,
              onUpload: () => _upload(DocumentType.aadhaar),
              onRemove: () => context
                  .read<KycBloc>()
                  .add(const KycDocumentRemoved(DocumentType.aadhaar)),
              onUseDemoSample: () => _upload(DocumentType.aadhaar, demo: true),
            ),
            const SizedBox(height: 12),
            DocumentUploadCard(
              title: 'PAN card',
              subtitle: 'Clear photo of PAN card',
              attachment: identity.pan,
              onUpload: () => _upload(DocumentType.pan),
              onRemove: () => context
                  .read<KycBloc>()
                  .add(const KycDocumentRemoved(DocumentType.pan)),
              onUseDemoSample: () => _upload(DocumentType.pan, demo: true),
            ),
            const SizedBox(height: 12),
            DocumentUploadCard(
              title: 'Profile photograph',
              subtitle: 'Recent clear face photo',
              attachment: identity.profilePhoto,
              onUpload: () => _upload(DocumentType.profilePhoto),
              onRemove: () => context
                  .read<KycBloc>()
                  .add(const KycDocumentRemoved(DocumentType.profilePhoto)),
              onUseDemoSample: () =>
                  _upload(DocumentType.profilePhoto, demo: true),
            ),
            const SizedBox(height: 24),
            RxButton(
              label: 'Save & continue',
              onPressed: () {
                final err = Validators.aadhaarLast4(identity.aadhaarNumber) ??
                    Validators.pan(identity.panNumber) ??
                    (!identity.aadhaar.hasFile ? 'Upload Aadhaar/ID' : null) ??
                    (!identity.pan.hasFile ? 'Upload PAN' : null) ??
                    (!identity.profilePhoto.hasFile
                        ? 'Upload profile photograph'
                        : null);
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
