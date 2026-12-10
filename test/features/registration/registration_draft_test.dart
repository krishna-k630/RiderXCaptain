import 'package:flutter_test/flutter_test.dart';
import 'package:ridex_captain/features/registration/domain/entities/bank_details.dart';
import 'package:ridex_captain/features/registration/domain/entities/document_attachment.dart';
import 'package:ridex_captain/features/registration/domain/entities/driving_licence_info.dart';
import 'package:ridex_captain/features/registration/domain/entities/identity_documents.dart';
import 'package:ridex_captain/features/registration/domain/entities/personal_info.dart';
import 'package:ridex_captain/features/registration/domain/entities/registration_draft.dart';
import 'package:ridex_captain/features/registration/domain/entities/registration_enums.dart';
import 'package:ridex_captain/features/registration/domain/entities/vehicle_documents.dart';
import 'package:ridex_captain/features/registration/domain/entities/vehicle_info.dart';

void main() {
  group('RegistrationDraft', () {
    test('public JSON never includes full bank account number', () {
      const bank = BankDetails(
        accountHolderName: 'Demo',
        bankName: 'HDFC',
        accountNumber: '50100234567890',
        confirmAccountNumber: '50100234567890',
        ifscCode: 'HDFC0001234',
      );
      final draft = RegistrationDraft(
        driverId: 'd1',
        bankDetails: bank,
      );
      final publicJson = draft.toPublicJson();
      final bankJson = publicJson['bankDetails'] as Map<String, dynamic>;
      expect(bankJson.containsKey('accountNumber'), isFalse);
      expect(bankJson['maskedAccountNumber'], 'XXXXXX7890');
    });

    test('completion increases as sections complete', () {
      final empty = RegistrationDraft(driverId: 'd1');
      expect(empty.completionPercent, 0);

      final personal = empty.copyWith(
        personalInfo: PersonalInfo(
          fullName: 'A',
          mobileNumber: '9876543210',
          email: 'a@b.com',
          dateOfBirth: DateTime(1990, 1, 1),
          address: 'x',
          city: 'Mumbai',
          state: 'MH',
          pincode: '400001',
          emergencyContact: '9876501234',
          profilePhotoDemoKey: 'demo',
        ),
      );
      expect(personal.completionPercent, greaterThan(0));
    });

    test('vehicle documents requirements depend on category', () {
      final bikeDocs = VehicleDocuments.forCategory(VehicleCategory.bike);
      final sedanDocs = VehicleDocuments.forCategory(VehicleCategory.sedan);
      expect(
        bikeDocs.items.any((e) => e.type == DocumentType.permit),
        isFalse,
      );
      expect(
        sedanDocs.items.any((e) => e.type == DocumentType.permit),
        isTrue,
      );
      expect(
        sedanDocs.items.any((e) => e.type == DocumentType.fitness),
        isTrue,
      );
    });

    test('expired licence is not complete', () {
      const licence = DrivingLicenceInfo(
        licenceNumber: 'MH1420110001234',
        holderName: 'Demo',
        issueDate: null,
        expiryDate: null,
      );
      final expired = DrivingLicenceInfo(
        licenceNumber: 'MH1420110001234',
        holderName: 'Demo',
        issueDate: DateTime(2015, 1, 1),
        expiryDate: DateTime(2020, 1, 1),
        front: DocumentAttachment(
          type: DocumentType.licenceFront,
          demoAssetKey: 'x',
          status: DocumentSlotStatus.uploaded,
        ),
        back: DocumentAttachment(
          type: DocumentType.licenceBack,
          demoAssetKey: 'y',
          status: DocumentSlotStatus.uploaded,
        ),
      );
      expect(licence.isComplete, isFalse);
      expect(expired.isExpired, isTrue);
      expect(expired.isComplete, isFalse);
    });

    test('identity requires demo-safe aadhaar last4 and pan', () {
      const identity = IdentityDocuments(
        aadhaarNumber: '4321',
        panNumber: 'ABCDE1234F',
        aadhaar: DocumentAttachment(
          type: DocumentType.aadhaar,
          demoAssetKey: 'a',
          status: DocumentSlotStatus.uploaded,
        ),
        pan: DocumentAttachment(
          type: DocumentType.pan,
          demoAssetKey: 'b',
          status: DocumentSlotStatus.uploaded,
        ),
        profilePhoto: DocumentAttachment(
          type: DocumentType.profilePhoto,
          demoAssetKey: 'c',
          status: DocumentSlotStatus.uploaded,
        ),
      );
      expect(identity.isComplete, isTrue);
    });

    test('vehicle info requires category-driven fields', () {
      const incomplete = VehicleInfo(category: VehicleCategory.bike);
      expect(incomplete.isComplete, isFalse);
    });
  });
}
