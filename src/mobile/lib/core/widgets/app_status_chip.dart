import 'package:flutter/material.dart';
import 'package:healthdastaan/app/theme/design_tokens.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';

enum StatusDomain {
  consentStatus,
  consentAccess,
  doctorVerification,
  clinicHospitalStatus,
  userStatus,
  recordVerification,
  appointmentStatus,
  syncStatus,
  clinicalRecordStatus,
}

class AppStatusChip extends StatelessWidget {
  const AppStatusChip({required this.domain, required this.value, super.key});
  final StatusDomain domain;
  final String value;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (label, role) = switch ((domain, value.replaceAll('-', '_'))) {
      (StatusDomain.consentStatus, 'active') => (
        l10n.statusConsentStatusActive,
        'success',
      ),
      (StatusDomain.consentStatus, 'withdrawn') => (
        l10n.statusConsentStatusWithdrawn,
        'danger',
      ),
      (StatusDomain.consentStatus, 'expired') => (
        l10n.statusConsentStatusExpired,
        'warning',
      ),
      (StatusDomain.consentAccess, 'read') => (
        l10n.statusConsentAccessRead,
        'info',
      ),
      (StatusDomain.consentAccess, 'write') => (
        l10n.statusConsentAccessWrite,
        'warning',
      ),
      (StatusDomain.doctorVerification, 'pending') => (
        l10n.statusDoctorVerificationPending,
        'warning',
      ),
      (StatusDomain.doctorVerification, 'approved') => (
        l10n.statusDoctorVerificationApproved,
        'success',
      ),
      (StatusDomain.doctorVerification, 'rejected') => (
        l10n.statusDoctorVerificationRejected,
        'danger',
      ),
      (StatusDomain.clinicHospitalStatus, 'pending') => (
        l10n.statusClinicHospitalStatusPending,
        'warning',
      ),
      (StatusDomain.clinicHospitalStatus, 'verified') => (
        l10n.statusClinicHospitalStatusVerified,
        'success',
      ),
      (StatusDomain.clinicHospitalStatus, 'suspended') => (
        l10n.statusClinicHospitalStatusSuspended,
        'danger',
      ),
      (StatusDomain.clinicHospitalStatus, 'rejected') => (
        l10n.statusClinicHospitalStatusRejected,
        'danger',
      ),
      (StatusDomain.userStatus, 'pending_verification') => (
        l10n.statusUserStatusPendingVerification,
        'warning',
      ),
      (StatusDomain.userStatus, 'active') => (
        l10n.statusUserStatusActive,
        'success',
      ),
      (StatusDomain.userStatus, 'suspended') => (
        l10n.statusUserStatusSuspended,
        'danger',
      ),
      (StatusDomain.userStatus, 'locked') => (
        l10n.statusUserStatusLocked,
        'danger',
      ),
      (StatusDomain.userStatus, 'pending') => (
        l10n.statusUserStatusPending,
        'warning',
      ),
      (StatusDomain.userStatus, 'blocked') => (
        l10n.statusUserStatusBlocked,
        'danger',
      ),
      (StatusDomain.recordVerification, 'unconfirmed') => (
        l10n.statusRecordVerificationUnconfirmed,
        'warning',
      ),
      (StatusDomain.recordVerification, 'provisional') => (
        l10n.statusRecordVerificationProvisional,
        'warning',
      ),
      (StatusDomain.recordVerification, 'differential') => (
        l10n.statusRecordVerificationDifferential,
        'info',
      ),
      (StatusDomain.recordVerification, 'confirmed') => (
        l10n.statusRecordVerificationConfirmed,
        'success',
      ),
      (StatusDomain.recordVerification, 'refuted') => (
        l10n.statusRecordVerificationRefuted,
        'danger',
      ),
      (StatusDomain.recordVerification, 'entered_in_error') => (
        l10n.statusRecordVerificationEnteredInError,
        'danger',
      ),
      (StatusDomain.appointmentStatus, 'proposed') => (
        l10n.statusAppointmentStatusProposed,
        'info',
      ),
      (StatusDomain.appointmentStatus, 'pending') => (
        l10n.statusAppointmentStatusPending,
        'warning',
      ),
      (StatusDomain.appointmentStatus, 'booked') => (
        l10n.statusAppointmentStatusBooked,
        'success',
      ),
      (StatusDomain.appointmentStatus, 'arrived') => (
        l10n.statusAppointmentStatusArrived,
        'info',
      ),
      (StatusDomain.appointmentStatus, 'fulfilled') => (
        l10n.statusAppointmentStatusFulfilled,
        'success',
      ),
      (StatusDomain.appointmentStatus, 'cancelled') => (
        l10n.statusAppointmentStatusCancelled,
        'danger',
      ),
      (StatusDomain.appointmentStatus, 'noshow') => (
        l10n.statusAppointmentStatusNoshow,
        'warning',
      ),
      (StatusDomain.appointmentStatus, 'entered_in_error') => (
        l10n.statusAppointmentStatusEnteredInError,
        'danger',
      ),
      (StatusDomain.syncStatus, 'pending') => (
        l10n.statusSyncStatusPending,
        'warning',
      ),
      (StatusDomain.syncStatus, 'processing') => (
        l10n.statusSyncStatusProcessing,
        'info',
      ),
      (StatusDomain.syncStatus, 'synced') => (
        l10n.statusSyncStatusSynced,
        'success',
      ),
      (StatusDomain.syncStatus, 'failed') => (
        l10n.statusSyncStatusFailed,
        'danger',
      ),
      (StatusDomain.clinicalRecordStatus, 'active') => (
        l10n.statusUserStatusActive,
        'success',
      ),
      (StatusDomain.clinicalRecordStatus, 'inactive') => (
        l10n.clinicalInactive,
        'info',
      ),
      (StatusDomain.clinicalRecordStatus, 'resolved') => (
        l10n.clinicalResolved,
        'success',
      ),
      (StatusDomain.clinicalRecordStatus, 'remission') => (
        l10n.clinicalRemission,
        'info',
      ),
      (StatusDomain.clinicalRecordStatus, 'recurrence') => (
        l10n.clinicalRecurrence,
        'warning',
      ),
      (StatusDomain.clinicalRecordStatus, 'relapse') => (
        l10n.clinicalRelapse,
        'warning',
      ),
      (StatusDomain.clinicalRecordStatus, 'completed') => (
        l10n.clinicalCompleted,
        'success',
      ),
      (StatusDomain.clinicalRecordStatus, 'stopped') => (
        l10n.clinicalStopped,
        'info',
      ),
      (StatusDomain.clinicalRecordStatus, 'on_hold') => (
        l10n.clinicalOnHold,
        'warning',
      ),
      (StatusDomain.clinicalRecordStatus, 'draft') => (
        l10n.clinicalDraft,
        'info',
      ),
      (StatusDomain.clinicalRecordStatus, 'cancelled') => (
        l10n.clinicalCancelled,
        'warning',
      ),
      (StatusDomain.clinicalRecordStatus, 'entered_in_error') => (
        l10n.clinicalEnteredInError,
        'danger',
      ),
      _ => (l10n.unknownStatus, 'info'),
    };
    final colors = Theme.of(context).brightness == Brightness.dark
        ? DesignTokens.dark
        : DesignTokens.light;
    return Chip(
      label: Text(label, style: TextStyle(color: colors[role])),
      backgroundColor: colors['$role-background'],
      side: BorderSide.none,
    );
  }
}
