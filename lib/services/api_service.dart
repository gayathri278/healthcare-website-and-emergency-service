import '../models/models.dart';

/// All backend calls go through this class so the screens never change when
/// you pick Firebase or Python + MySQL. Right now every method is a mock.
class ApiService {
  // ---------- accounts (in memory; lost when the app restarts) ----------
  // TODO: replace login() / register() with real backend calls.
  final List<AuthUser> _users = [
    AuthUser(
      username: 'patient',
      password: '1234',
      name: 'John Mathew',
      role: UserRole.patient,
      id: 'P001',
      profile: PatientProfile(
        fullName: 'John Mathew',
        dob: DateTime(1960, 3, 14),
        gender: 'Male',
        maritalStatus: 'Married',
        bloodGroup: 'B+',
        phone: '9876543210',
        language: 'Malayalam',
        address: 'Kochi, Kerala',
        district: 'Ernakulam',
        emergencyName: 'Anil Mathew',
        emergencyRelation: 'Son',
        emergencyPhone: '9876500001',
        diagnosis: 'Cancer',
        stage: 'Stage 4',
        allergies: 'None',
        mobility: 'Needs support / walker',
        physician: 'Dr. Arjun Nair',
      ),
    ),
    const AuthUser(
        username: 'staff',
        password: '1234',
        name: 'Dr. Arjun Nair',
        role: UserRole.caregiver,
        id: 'S001'),
  ];

  /// Returns the user, or null if the username / password is wrong.
  Future<AuthUser?> login(String username, String password) async {
    await Future.delayed(const Duration(milliseconds: 600));
    for (final u in _users) {
      if (u.username.toLowerCase() == username.toLowerCase() &&
          u.password == password) {
        return u;
      }
    }
    return null;
  }

  /// Creates a patient account with the full registration profile.
  /// Returns null if the username is taken.
  /// TODO: POST the profile to your backend (and upload documents).
  Future<AuthUser?> register(
      PatientProfile profile, String username, String password) async {
    await Future.delayed(const Duration(milliseconds: 800));
    final taken =
        _users.any((u) => u.username.toLowerCase() == username.toLowerCase());
    if (taken) return null;
    final u = AuthUser(
      username: username,
      password: password,
      name: profile.fullName,
      role: UserRole.patient,
      id: 'P${100 + _users.length}',
      profile: profile,
    );
    _users.add(u);
    return u;
  }

  // ---------- reports & chatbot ----------

  /// TODO: send the file to your OCR + LLM endpoint and return its result.
  Future<ReportSummary> analyseReport(String fileName) async {
    await Future.delayed(const Duration(seconds: 2));
    return ReportSummary(
      fileName: fileName,
      plainSummary:
          'Your blood sugar is a little higher than normal. Your blood '
          'pressure and cholesterol are in a healthy range. Please show this '
          'report to your doctor at the next visit.',
      abnormal: const [
        'Blood glucose (fasting): 148 mg/dL (normal 70-100)',
        'Haemoglobin: 10.9 g/dL (slightly low, normal 12-15)',
      ],
    );
  }

  /// TODO: replace with a call to your chatbot endpoint.
  Future<String> askChatbot(String question) async {
    await Future.delayed(const Duration(seconds: 1));
    return 'This is a demo answer. In the final system, the assistant will '
        'answer using only the content of your uploaded report. Please check '
        'important decisions with your doctor.';
  }

  /// TODO: write the alert to the database and notify caregivers
  /// (push notification / SMS). Include latitude and longitude.
  Future<void> sendSos({required double lat, required double lng}) async {
    await Future.delayed(const Duration(milliseconds: 500));
  }
}
