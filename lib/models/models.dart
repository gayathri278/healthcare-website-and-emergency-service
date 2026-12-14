import 'dart:typed_data';
import 'package:flutter/material.dart';

enum UserRole { patient, caregiver } // caregiver = care centre staff

class Medicine {
  final String id;
  String name;
  String dosage;
  TimeOfDay time;
  int stock;
  int refillAt;
  bool takenToday;
  String note;

  Medicine({
    required this.id,
    required this.name,
    required this.dosage,
    required this.time,
    required this.stock,
    this.refillAt = 5,
    this.takenToday = false,
    this.note = '',
  });

  bool get isLow => stock <= refillAt;
  int get minutes => time.hour * 60 + time.minute;
}

class Appointment {
  final String title; // doctor name, "Home Visit", "Video Consultation"...
  final String subtitle; // role or nurse / doctor name
  final DateTime date;
  final TimeOfDay time;
  String status; // Confirmed / Pending / Completed / Cancelled

  Appointment({
    required this.title,
    required this.subtitle,
    required this.date,
    required this.time,
    this.status = 'Pending',
  });
}

class Donation {
  final String item;
  final String type; // Medicine / Equipment
  final int qty;
  String status;

  Donation({
    required this.item,
    required this.type,
    required this.qty,
    this.status = 'Listed',
  });
}

class OrderItem {
  final String name;
  final DateTime date;
  String status; // Placed / Completed
  OrderItem({required this.name, required this.date, this.status = 'Placed'});
}

class ReportSummary {
  final String fileName;
  final String plainSummary;
  final List<String> abnormal;
  const ReportSummary({
    required this.fileName,
    required this.plainSummary,
    required this.abnormal,
  });
}

// ---------- care centre side ----------

class PatientRecord {
  final String code;
  final String name;
  final int age;
  final String gender;
  final String place;
  final String condition;
  final String careType;
  final String doctor;
  final String nurse;
  final String phone;
  final String lastVisit;
  final String nextVisit;
  const PatientRecord({
    required this.code,
    required this.name,
    required this.age,
    required this.gender,
    required this.place,
    required this.condition,
    required this.careType,
    required this.doctor,
    required this.nurse,
    required this.phone,
    required this.lastVisit,
    required this.nextVisit,
  });
}

class SosAlert {
  final String patientName;
  final String patientCode;
  final TimeOfDay time;
  final String issue;
  final String place;
  final int painScore;
  bool isNew;
  String action;
  SosAlert({
    required this.patientName,
    required this.patientCode,
    required this.time,
    required this.issue,
    required this.place,
    this.painScore = 0,
    this.isNew = true,
    this.action = 'Not yet',
  });
}

class CareMember {
  final String name;
  final String role;
  const CareMember(this.name, this.role);
}

class MedAlert {
  final String medicine;
  final String patient;
  final String status; // Low Stock / Out of Stock
  const MedAlert(this.medicine, this.patient, this.status);
}

class TodayAppt {
  final String time;
  final String patient;
  final String doctor;
  final String type;
  const TodayAppt(this.time, this.patient, this.doctor, this.type);
}

/// A photo of a document (referral letter, prescription, ID proof...).
class AttachedDoc {
  final String type;
  final String name;
  final Uint8List bytes;
  const AttachedDoc({required this.type, required this.name, required this.bytes});
}

class PatientProfile {
  // Patient information
  final String fullName;
  final DateTime? dob;
  final String gender;
  final String maritalStatus;
  final String bloodGroup;
  final String weight;
  final String phone;
  final String email;
  final String language;
  final String address;
  final String district;
  final String pincode;
  // Emergency contact and caregiver
  final String emergencyName;
  final String emergencyRelation;
  final String emergencyPhone;
  final String caregiverName;
  final String caregiverPhone;
  final bool caregiverLivesWith;
  // Medical
  final String diagnosis;
  final String stage;
  final String hospital;
  final String allergies;
  final List<String> conditions;
  final String medicines;
  final String mobility;
  final List<String> equipment;
  // Insurance and physician
  final String insurance;
  final String policyHolder;
  final String policyNumber;
  final String groupNumber;
  final String secondaryInsurance;
  final String physician;
  final String clinic;
  final String physicianPhone;
  // Care needs
  final String reason;
  final List<String> services;
  // Home GPS pin and uploaded documents
  final double? homeLat;
  final double? homeLng;
  final List<AttachedDoc> documents;

  const PatientProfile({
    this.fullName = '',
    this.dob,
    this.gender = '',
    this.maritalStatus = '',
    this.bloodGroup = '',
    this.weight = '',
    this.phone = '',
    this.email = '',
    this.language = '',
    this.address = '',
    this.district = '',
    this.pincode = '',
    this.emergencyName = '',
    this.emergencyRelation = '',
    this.emergencyPhone = '',
    this.caregiverName = '',
    this.caregiverPhone = '',
    this.caregiverLivesWith = true,
    this.diagnosis = '',
    this.stage = '',
    this.hospital = '',
    this.allergies = '',
    this.conditions = const [],
    this.medicines = '',
    this.mobility = '',
    this.equipment = const [],
    this.insurance = '',
    this.policyHolder = '',
    this.policyNumber = '',
    this.groupNumber = '',
    this.secondaryInsurance = '',
    this.physician = '',
    this.clinic = '',
    this.physicianPhone = '',
    this.reason = '',
    this.services = const [],
    this.homeLat,
    this.homeLng,
    this.documents = const [],
  });

  int? get age {
    final d = dob;
    if (d == null) return null;
    final n = DateTime.now();
    var a = n.year - d.year;
    if (n.month < d.month || (n.month == d.month && n.day < d.day)) a--;
    return a;
  }
}

class AuthUser {
  final String username;
  final String password; // demo only: a real backend must store a hash
  final String name;
  final UserRole role;
  final String id;
  final PatientProfile? profile;
  const AuthUser({
    required this.username,
    required this.password,
    required this.name,
    required this.role,
    required this.id,
    this.profile,
  });
}

/// One medicine line of a prescription (typed in, or read by OCR).
class RxItem {
  String name;
  String dose; // e.g. "650 mg"
  String frequency; // one of kFrequencies, '' if unknown
  int days; // 0 = unknown
  String food; // one of kFoodTimings
  int? quantity; // tablets / units supplied
  final bool fromOcr;

  RxItem({
    this.name = '',
    this.dose = '',
    this.frequency = '',
    this.days = 0,
    this.food = 'Any time',
    this.quantity,
    this.fromOcr = false,
  });

  /// OCR lines with missing or doubtful fields are highlighted for the patient.
  bool get needsReview =>
      fromOcr &&
      (name.trim().length < 3 || frequency.isEmpty || dose.trim().isEmpty);
}

class Prescription {
  final String doctor;
  final DateTime date;
  final List<RxItem> items;
  final Uint8List? image;
  const Prescription({
    required this.doctor,
    required this.date,
    required this.items,
    this.image,
  });
}
