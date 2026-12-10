import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../services/media/image_pick_service.dart';
import '../../../../../shared/widgets/rx_button.dart';
import '../../../../../shared/widgets/rx_text_field.dart';
import '../../../../vehicle/presentation/bloc/vehicle_documents_bloc.dart';
import '../../../domain/entities/registration_enums.dart';
import '../../../domain/entities/vehicle_documents.dart';
import '../../widgets/document_upload_card.dart';

class VehicleDocumentsStep extends StatelessWidget {
  const VehicleDocumentsStep({
    super.key,
    required this.onContinue,
    required this.onBack,
  });

  final VoidCallback onContinue;
  final VoidCallback onBack;

  String _label(DocumentType type) => switch (type) {
        DocumentType.rc => 'Registration Certificate (RC)',
        DocumentType.insurance => 'Vehicle insurance',
        DocumentType.puc => 'PUC certificate',
        DocumentType.permit => 'Vehicle permit',
        DocumentType.fitness => 'Fitness certificate',
        _ => type.name,
      };

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<VehicleDocumentsBloc, VehicleDocuments>(
      builder: (context, state) {
        final bloc = context.read<VehicleDocumentsBloc>();
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            Text('Vehicle documents',
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(
              'Required documents depend on your vehicle category.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            ...state.items.map((item) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _label(item.type) + (item.required ? ' *' : ''),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    RxTextField(
                      label: 'Document number',
                      controller:
                          TextEditingController(text: item.documentNumber),
                      onChanged: (v) => bloc.updateItem(
                        item.copyWith(documentNumber: v),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: _MiniDate(
                            label: 'Issue',
                            value: item.issueDate,
                            onPick: (d) =>
                                bloc.updateItem(item.copyWith(issueDate: d)),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _MiniDate(
                            label: 'Expiry',
                            value: item.expiryDate,
                            warning: item.isExpired,
                            onPick: (d) =>
                                bloc.updateItem(item.copyWith(expiryDate: d)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    DocumentUploadCard(
                      title: 'Upload ${_label(item.type)}',
                      subtitle: item.isExpired
                          ? 'Expired — replace with a valid document'
                          : 'Demo sample files preferred for testing',
                      attachment: item.attachment,
                      onUpload: () async {
                        final file =
                            await ImagePickService().pickFromGallery();
                        if (file == null) return;
                        await bloc.upload(
                          type: item.type,
                          fileName: file.fileName,
                          localPath: file.path,
                        );
                      },
                      onRemove: () => bloc.remove(item.type),
                      onUseDemoSample: () => bloc.upload(
                        type: item.type,
                        fileName: 'demo_${item.type.name}.jpg',
                        useDemoSample: true,
                      ),
                    ),
                  ],
                ),
              );
            }),
            RxButton(
              label: 'Save & continue',
              onPressed: () {
                final err = bloc.validate();
                if (err != null) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(err)));
                  return;
                }
                onContinue();
              },
            ),
            const SizedBox(height: 8),
            RxButton(
              label: 'Back',
              variant: RxButtonVariant.outline,
              onPressed: onBack,
            ),
          ],
        );
      },
    );
  }
}

class _MiniDate extends StatelessWidget {
  const _MiniDate({
    required this.label,
    required this.value,
    required this.onPick,
    this.warning = false,
  });

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime> onPick;
  final bool warning;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: value ?? DateTime.now(),
          firstDate: DateTime(2000),
          lastDate: DateTime(DateTime.now().year + 15),
        );
        if (picked != null) onPick(picked);
      },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          errorText: warning ? 'Expired' : null,
        ),
        child: Text(
          value == null ? 'Select' : DateFormat('dd MMM yyyy').format(value!),
        ),
      ),
    );
  }
}
