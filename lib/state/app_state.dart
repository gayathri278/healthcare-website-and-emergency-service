import 'package:flutter/material.dart';
import '../l10n/strings.dart';
import '../models/models.dart';
import '../services/api_service.dart';
import '../services/prescription_parser.dart';

DateTime _d(int days) => DateTime.now().add(Duration(days: days));

class AppState extends ChangeNotifier {
  final ApiService api = ApiService();

  // ---------- session & settings ----------
  UserRole? role;
  String lang = 'en';
  double textScale = 1.0;
  bool voiceAssist = false;
  String patientName = 'John Mathew';
  String patientId = 'P001';
  String get firstName => patientName.split(' ').first;
  String helpline = '+91 98765 43210';

  String t(String key) => Strings.get(lang, key);

  void login(UserRole r) {
    role = r;
    notifyListeners();
  }

  AuthUser? user;

  void _start(AuthUser u) {
    user = u;
    role = u.role;
    patientName = u.name;
    patientId = u.id;
    final pr = u.profile;
    if (pr?.homeLat != null && pr?.homeLng != null) {
      lat = pr!.homeLat!;
      lng = pr.homeLng!;
    }
    notifyListeners();
  }

  /// Returns null on success, or a string key describing the error.
  Future<String?> signIn(String username, String password) async {
    final u = await api.login(username.trim(), password);
    if (u == null) return 'invalid_login';
    _start(u);
    return null;
  }

  Future<String?> signUp(
      PatientProfile profile, String username, String password) async {
    if (password.length < 6) return 'pw_short';
    final u = await api.register(profile, username, password);
    if (u == null) return 'user_taken';
    _start(u);
    return null;
  }

  PatientProfile? get profile => user?.profile;

  void logout() {
    user = null;
    role = null;
    sosActive = false;
    notifyListeners();
  }

  void setLang(String l) {
    lang = l;
    notifyListeners();
  }

  void setTextScale(double v) {
    textScale = v;
    notifyListeners();
  }

  void setVoice(bool v) {
    voiceAssist = v;
    notifyListeners();
  }

  // ---------- patient data (dummy: replace with backend data) ----------
  final List<Medicine> meds = [
    Medicine(id: 'm1', name: 'Paracetamol 650mg', dosage: '1 tablet',
        time: const TimeOfDay(hour: 8, minute: 0), stock: 10, refillAt: 15),
    Medicine(id: 'm2', name: 'Morphine 10mg', dosage: '1 tablet',
        time: const TimeOfDay(hour: 13, minute: 0), stock: 4, refillAt: 6),
    Medicine(id: 'm3', name: 'Gabapentin 300mg', dosage: '1 capsule',
        time: const TimeOfDay(hour: 20, minute: 0), stock: 18),
  ];

  final List<Appointment> appointments = [
    Appointment(title: 'Dr. Arjun Nair', subtitle: 'Palliative Care Specialist',
        date: _d(3), time: const TimeOfDay(hour: 10, minute: 0),
        status: 'Confirmed'),
    Appointment(title: 'Home Visit', subtitle: 'Nurse Neena',
        date: _d(10), time: const TimeOfDay(hour: 11, minute: 30),
        status: 'Confirmed'),
    Appointment(title: 'Video Consultation', subtitle: 'Dr. Rahul Menon',
        date: _d(17), time: const TimeOfDay(hour: 17, minute: 0)),
    Appointment(title: 'Follow Up', subtitle: 'Dr. Anjali Nair',
        date: _d(25), time: const TimeOfDay(hour: 10, minute: 30)),
    Appointment(title: 'Dr. Arjun Nair', subtitle: 'Palliative Care Specialist',
        date: _d(-20), time: const TimeOfDay(hour: 10, minute: 0),
        status: 'Completed'),
  ];

  final List<Donation> donations = [
    Donation(item: 'Walking frame', type: 'Equipment', qty: 1),
  ];

  final List<OrderItem> orders = [
    OrderItem(name: 'Vitamin D3', date: _d(-25), status: 'Completed'),
    OrderItem(name: 'BP Tablet', date: _d(-33), status: 'Completed'),
  ];

  // ---------- care team (shown to patient and care centre) ----------
  final List<CareMember> careTeam = [
    const CareMember('Dr. Arjun Nair', 'Palliative Care Specialist'),
    const CareMember('Nurse Neena', 'Staff Nurse'),
    const CareMember('Dr. Rahul Menon', 'Palliative Care Physician'),
    const CareMember('Counselor Asha', 'Counselor'),
    const CareMember('Physiotherapist Tom', 'Physiotherapist'),
  ];

  void addCareMember(CareMember m) {
    careTeam.add(m);
    notifyListeners();
  }

  // ---------- care centre data ----------
  final List<PatientRecord> patients = const [
    PatientRecord(code: 'P001', name: 'John Mathew', age: 66, gender: 'Male',
        place: 'Kochi, Kerala', condition: 'Cancer - Stage 4',
        careType: 'Palliative', doctor: 'Dr. Arjun Nair', nurse: 'Neena',
        phone: '+91 98765 43210', lastVisit: '20 May 2024',
        nextVisit: '24 May 2024, 10:00 AM'),
    PatientRecord(code: 'P045', name: 'Mary Thomas', age: 71, gender: 'Female',
        place: 'Trivandrum, Kerala', condition: 'Respiratory',
        careType: 'Palliative', doctor: 'Dr. Rahul Menon', nurse: 'Neena',
        phone: '+91 98450 11122', lastVisit: '18 May 2024',
        nextVisit: '27 May 2024, 11:30 AM'),
    PatientRecord(code: 'P078', name: 'Philip Varghese', age: 63, gender: 'Male',
        place: 'Calicut, Kerala', condition: 'Cardiac',
        careType: 'Chronic pain', doctor: 'Dr. Arjun Nair', nurse: 'Asha',
        phone: '+91 99470 33344', lastVisit: '15 May 2024',
        nextVisit: '28 May 2024, 02:00 PM'),
    PatientRecord(code: 'P056', name: 'Sara Joseph', age: 58, gender: 'Female',
        place: 'Kottayam, Kerala', condition: 'Neurological',
        careType: 'Palliative', doctor: 'Dr. Anjali Nair', nurse: 'Neena',
        phone: '+91 94470 55566', lastVisit: '12 May 2024',
        nextVisit: '30 May 2024, 04:30 PM'),
  ];

  final List<TodayAppt> todayAppointments = const [
    TodayAppt('10:00 AM', 'John Mathew (P001)', 'Dr. Arjun Nair', 'OPD'),
    TodayAppt('11:30 AM', 'Mary Thomas (P045)', 'Nurse Neena', 'Home Visit'),
    TodayAppt('02:00 PM', 'Philip Varghese (P078)', 'Dr. Rahul Menon', 'Video Call'),
    TodayAppt('04:30 PM', 'Sara Joseph (P056)', 'Dr. Anjali Nair', 'OPD'),
  ];

  final List<SosAlert> sosAlerts = [
    SosAlert(patientName: 'John Mathew', patientCode: 'P001',
        time: const TimeOfDay(hour: 10, minute: 24), issue: 'High Pain',
        place: 'Kochi, Kerala', painScore: 9),
    SosAlert(patientName: 'Mary Thomas', patientCode: 'P045',
        time: const TimeOfDay(hour: 9, minute: 15),
        issue: 'Breathing Difficulty', place: 'Trivandrum, Kerala'),
    SosAlert(patientName: 'Philip Varghese', patientCode: 'P078',
        time: const TimeOfDay(hour: 8, minute: 40), issue: 'Emergency Help',
        place: 'Calicut, Kerala', isNew: false, action: 'Care team contacted'),
  ];

  final List<MedAlert> medAlerts = const [
    MedAlert('Paracetamol 650mg', 'John Mathew (P001)', 'Low Stock'),
    MedAlert('Morphine 10mg', 'Mary Thomas (P045)', 'Out of Stock'),
    MedAlert('Fentanyl Patch', 'Philip Varghese (P078)', 'Low Stock'),
  ];

  // dashboard figures (dummy)
  final int totalPatients = 248;
  final List<(String, double, Color)> conditions = const [
    ('Cancer', 45, Color(0xFF2F6FDE)),
    ('Neurological', 20, Color(0xFF2FB38A)),
    ('Cardiac', 15, Color(0xFFF2A93B)),
    ('Respiratory', 10, Color(0xFFD9548A)),
    ('Others', 10, Color(0xFF8A5CC9)),
  ];

  int get newSosCount => sosAlerts.where((a) => a.isNew).length;

  void handleSos(SosAlert a, String action) {
    a.action = action;
    a.isNew = false;
    notifyListeners();
  }

  // ---------- medicines ----------
  List<Medicine> get lowStock => meds.where((m) => m.isLow).toList();

  void toggleTaken(Medicine m) {
    m.takenToday = !m.takenToday;
    m.stock += m.takenToday ? -1 : 1;
    notifyListeners();
  }

  // ---------- prescriptions ----------
  final List<Prescription> prescriptions = [];

  /// Saves a prescription and builds the daily medicine schedule from it.
  /// TODO: also send it to your backend (and the original photo).
  void savePrescription(Prescription rx) {
    prescriptions.insert(0, rx);
    var n = 0;
    for (final it in rx.items) {
      final slots = PrescriptionParser.slotsFor(it.frequency);
      final asNeeded = it.frequency.startsWith('Only');
      final total = it.quantity ?? (it.days > 0 ? it.days * slots.length : 10);
      final perRow = (total / slots.length).ceil();
      final note = [
        if (asNeeded) 'Only when needed',
        if (it.food != 'Any time') it.food,
        if (it.days > 0) 'for ${it.days} days',
      ].join(' · ');
      for (final time in slots) {
        meds.add(Medicine(
          id: 'rx${DateTime.now().microsecondsSinceEpoch}_${n++}',
          name: it.name.trim(),
          dosage: it.dose.trim().isEmpty ? '1 dose' : it.dose.trim(),
          time: time,
          stock: perRow,
          refillAt: 3,
          note: note,
        ));
      }
    }
    notifyListeners();
  }

  void addMedicine(Medicine m) {
    meds.add(m);
    notifyListeners();
  }

  void orderMedicine(Medicine m) {
    orders.insert(0, OrderItem(name: m.name, date: DateTime.now()));
    notifyListeners();
  }

  // ---------- SOS ----------
  bool sosActive = false;
  // Placeholder coordinates (Kochi). Replace with geolocator.
  double lat = 9.9312, lng = 76.2673;

  Future<void> triggerSos() async {
    sosActive = true;
    sosAlerts.insert(
      0,
      SosAlert(
        patientName: patientName,
        patientCode: patientId,
        time: TimeOfDay.now(),
        issue: 'Emergency Help',
        place: 'Live location ($lat, $lng)',
      ),
    );
    notifyListeners();
    await api.sendSos(lat: lat, lng: lng);
  }

  void cancelSos() {
    sosActive = false;
    notifyListeners();
  }

  // ---------- appointments & donations ----------
  void book(Appointment a) {
    appointments.add(a);
    notifyListeners();
  }

  void donate(Donation d) {
    donations.add(d);
    notifyListeners();
  }
}
