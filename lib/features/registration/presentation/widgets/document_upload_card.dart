import 'package:material_ui/material_ui.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/document_attachment.dart';
import '../../domain/entities/registration_enums.dart';

class DocumentUploadCard extends StatelessWidget {
  const DocumentUploadCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.attachment,
    required this.onUpload,
    required this.onRemove,
    this.onUseDemoSample,
  });

  final String title;
  final String subtitle;
  final DocumentAttachment attachment;
  final VoidCallback onUpload;
  final VoidCallback onRemove;
  final VoidCallback? onUseDemoSample;

  @override
  Widget build(BuildContext context) {
    final hasFile = attachment.hasFile;
    final uploading = attachment.status == DocumentSlotStatus.uploading;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleSmall),
                    const SizedBox(height: 4),
                    Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
              _StatusChip(status: attachment.status),
            ],
          ),
          const SizedBox(height: 14),
          if (uploading)
            const LinearProgressIndicator(minHeight: 4)
          else if (hasFile)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.primaryLight.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.insert_drive_file_outlined,
                      color: AppColors.primaryDark),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      attachment.fileName ??
                          attachment.demoAssetKey ??
                          'Document attached',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.textPrimary,
                          ),
                    ),
                  ),
                ],
              ),
            )
          else
            Text(
              'No document uploaded',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          if (attachment.errorMessage != null) ...[
            const SizedBox(height: 8),
            Text(
              attachment.errorMessage!,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: AppColors.error),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: uploading ? null : onUpload,
                  icon: Icon(hasFile ? Icons.sync : Icons.upload_file),
                  label: Text(hasFile ? 'Replace' : 'Upload'),
                ),
              ),
              if (hasFile) ...[
                const SizedBox(width: 8),
                IconButton(
                  onPressed: uploading ? null : onRemove,
                  icon: const Icon(Icons.delete_outline, color: AppColors.error),
                ),
              ],
            ],
          ),
          if (AppConfig.isDemoAuthEnabled && onUseDemoSample != null) ...[
            const SizedBox(height: 4),
            TextButton(
              onPressed: uploading ? null : onUseDemoSample,
              child: const Text('Use demo sample file'),
            ),
          ],
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

  final DocumentSlotStatus status;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      DocumentSlotStatus.empty => ('Required', AppColors.textSecondary),
      DocumentSlotStatus.uploading => ('Uploading', AppColors.secondary),
      DocumentSlotStatus.uploaded => ('Uploaded', AppColors.primary),
      DocumentSlotStatus.verified => ('Verified', AppColors.success),
      DocumentSlotStatus.rejected => ('Rejected', AppColors.error),
      DocumentSlotStatus.error => ('Error', AppColors.error),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}
