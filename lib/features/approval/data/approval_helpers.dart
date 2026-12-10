import '../../auth/domain/entities/driver.dart';
import '../domain/entities/approval_application.dart';

List<ApprovalTimelineItem> buildTimeline(ApprovalStatus status) {
  final submitted = status != ApprovalStatus.notStarted &&
      status != ApprovalStatus.registrationIncomplete;
  final reviewStarted = status == ApprovalStatus.underReview ||
      status == ApprovalStatus.documentsPending ||
      status == ApprovalStatus.approved ||
      status == ApprovalStatus.rejected ||
      status == ApprovalStatus.resubmissionRequired ||
      status == ApprovalStatus.suspended;
  final decided = status == ApprovalStatus.approved ||
      status == ApprovalStatus.rejected ||
      status == ApprovalStatus.resubmissionRequired ||
      status == ApprovalStatus.suspended;

  return [
    ApprovalTimelineItem(
      title: 'Application submitted',
      completed: submitted,
    ),
    ApprovalTimelineItem(
      title: 'Document review',
      completed: reviewStarted,
      subtitle: status == ApprovalStatus.documentsPending
          ? 'Additional documents requested'
          : status == ApprovalStatus.submitted
              ? 'Queued for verification'
              : null,
    ),
    ApprovalTimelineItem(
      title: 'Final decision',
      completed: decided,
      subtitle: decided ? status.label : 'Awaiting verification team',
    ),
  ];
}

List<DocumentReviewItem> defaultDocuments() => const [
      DocumentReviewItem(label: 'Identity (Aadhaar)', statusLabel: 'In review'),
      DocumentReviewItem(label: 'PAN card', statusLabel: 'In review'),
      DocumentReviewItem(label: 'Driving licence', statusLabel: 'In review'),
      DocumentReviewItem(label: 'Vehicle RC', statusLabel: 'In review'),
      DocumentReviewItem(label: 'Insurance', statusLabel: 'In review'),
    ];
