import 'package:equatable/equatable.dart';

import '../../../auth/domain/entities/driver.dart';

class ApprovalTimelineItem extends Equatable {
  const ApprovalTimelineItem({
    required this.title,
    required this.completed,
    this.subtitle,
    this.at,
  });

  final String title;
  final String? subtitle;
  final bool completed;
  final DateTime? at;

  @override
  List<Object?> get props => [title, subtitle, completed, at];
}

class DocumentReviewItem extends Equatable {
  const DocumentReviewItem({
    required this.label,
    required this.statusLabel,
    this.accepted = false,
    this.rejectionReason,
  });

  final String label;
  final String statusLabel;
  final bool accepted;
  final String? rejectionReason;

  @override
  List<Object?> get props => [label, statusLabel, accepted, rejectionReason];
}

class ApprovalApplication extends Equatable {
  const ApprovalApplication({
    required this.driverId,
    required this.status,
    this.referenceNumber,
    this.submittedAt,
    this.rejectionReasons = const [],
    this.requiredCorrections = const [],
    this.timeline = const [],
    this.documents = const [],
  });

  final String driverId;
  final ApprovalStatus status;
  final String? referenceNumber;
  final DateTime? submittedAt;
  final List<String> rejectionReasons;
  final List<String> requiredCorrections;
  final List<ApprovalTimelineItem> timeline;
  final List<DocumentReviewItem> documents;

  ApprovalApplication copyWith({
    String? driverId,
    ApprovalStatus? status,
    String? referenceNumber,
    DateTime? submittedAt,
    List<String>? rejectionReasons,
    List<String>? requiredCorrections,
    List<ApprovalTimelineItem>? timeline,
    List<DocumentReviewItem>? documents,
  }) {
    return ApprovalApplication(
      driverId: driverId ?? this.driverId,
      status: status ?? this.status,
      referenceNumber: referenceNumber ?? this.referenceNumber,
      submittedAt: submittedAt ?? this.submittedAt,
      rejectionReasons: rejectionReasons ?? this.rejectionReasons,
      requiredCorrections: requiredCorrections ?? this.requiredCorrections,
      timeline: timeline ?? this.timeline,
      documents: documents ?? this.documents,
    );
  }

  Map<String, dynamic> toJson() => {
        'driverId': driverId,
        'status': status.name,
        'referenceNumber': referenceNumber,
        'submittedAt': submittedAt?.toIso8601String(),
        'rejectionReasons': rejectionReasons,
        'requiredCorrections': requiredCorrections,
      };

  factory ApprovalApplication.fromJson(Map<String, dynamic> json) {
    return ApprovalApplication(
      driverId: json['driverId'] as String,
      status: ApprovalStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => ApprovalStatus.submitted,
      ),
      referenceNumber: json['referenceNumber'] as String?,
      submittedAt: json['submittedAt'] != null
          ? DateTime.tryParse(json['submittedAt'] as String)
          : null,
      rejectionReasons: (json['rejectionReasons'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      requiredCorrections: (json['requiredCorrections'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
    );
  }

  @override
  List<Object?> get props => [
        driverId,
        status,
        referenceNumber,
        submittedAt,
        rejectionReasons,
        requiredCorrections,
        timeline,
        documents,
      ];
}
