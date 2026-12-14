import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

/// Six-step patient registration for home pain and palliative care.
/// (English only for now.)
class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  static const stepTitles = [
    'Account',
    'Patient details',
    'Emergency contact & caregiver',
    'Medical details',
    'Insurance & physician',
    'Care needs & consent',
  ];
  static const bloodGroups = [
    'A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-', "Don't know"
  ];
  static const districts = [
    'Thiruvananthapuram', 'Kollam', 'Pathanamthitta', 'Alappuzha', 'Kottayam',
    'Idukki', 'Ernakulam', 'Thrissur', 'Palakkad', 'Malappuram', 'Kozhikode',
    'Wayanad', 'Kannur', 'Kasaragod',
  ];
  static const languages = ['Malayalam', 'English', 'Hindi', 'Tamil', 'Other'];
  static const conditionOptions = [
    'Diabetes', 'High blood pressure', 'Heart disease', 'Kidney disease',
    'Asthma / COPD', 'Other',
  ];
  static const mobilityOptions = [
    'Walks independently', 'Needs support / walker', 'Wheelchair', 'Bed-bound',
  ];
  static const equipmentOptions = [
    'Oxygen', 'Urinary catheter', 'Feeding tube', 'Hospital bed', 'Wheelchair',
    'Air / pressure mattress', 'None',
  ];
  static const serviceOptions = [
    'Nursing visits', 'Pain management', 'Medicine delivery', 'Counselling',
    'Physiotherapy', 'Doctor video consult', 'Equipment support',
  ];

  int step = 0;
  final _keys = List.generate(6, (_) => GlobalKey<FormState>());
  final _c = <String, TextEditingController>{};
  TextEditingController c(String k) =>
      _c.putIfAbsent(k, () => TextEditingController());

  DateTime? dob;
  String gender = '';
  String marital = '';
  String bloodGroup = '';
  String language = 'Malayalam';
  String district = '';
  String mobility = '';
  bool caregiverSame = true;
  bool caregiverLivesWith = true;
  double pain = 0;
  final Set<String> conditions = {};
  final Set<String> equipment = {};
  final Set<String> services = {};
  bool consent = false;
  bool hidePw = true;
  bool busy = false;
  String? error;

  // home GPS pin
  double? homeLat;
  double? homeLng;
  double? homeAcc;
  bool locating = false;
  String? locError;

  // uploaded document photos
  final _picker = ImagePicker();
  final Map<String, List<AttachedDoc>> docs = {
    'Referral letter': [],
    'Prescriptions': [],
    'ID proof': [],
  };

  @override
  void dispose() {
    for (final x in _c.values) {
      x.dispose();
    }
    super.dispose();
  }

  // ---------- validators ----------
  String? req(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Required' : null;

  bool _phoneOk(String v) => RegExp(r'^(\+91)?[0-9]{10}$')
      .hasMatch(v.replaceAll(RegExp(r'[\s\-]'), ''));

  String? phone(String? v, {bool required = true}) {
    if (v == null || v.trim().isEmpty) return required ? 'Required' : null;
    return _phoneOk(v) ? null : 'Enter a 10-digit phone number';
  }


  // ---------- GPS pin ----------
  Future<void> _pinHome() async {
    setState(() {
      locating = true;
      locError = null;
    });
    String? problem;
    Position? pos;
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        problem = 'Please turn on location (GPS) on your device.';
      } else {
        var perm = await Geolocator.checkPermission();
        if (perm == LocationPermission.denied) {
          perm = await Geolocator.requestPermission();
        }
        if (perm == LocationPermission.denied ||
            perm == LocationPermission.deniedForever) {
          problem = 'Location permission was denied. Please allow it in settings.';
        } else {
          pos = await Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.high,
              timeLimit: Duration(seconds: 20),
            ),
          );
        }
      }
    } catch (_) {
      problem = 'Could not get your location. Try again near a window or outdoors.';
    }
    if (!mounted) return;
    setState(() {
      locating = false;
      locError = problem;
      if (pos != null) {
        homeLat = pos.latitude;
        homeLng = pos.longitude;
        homeAcc = pos.accuracy;
      }
    });
  }

  Widget _locationPanel() => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Panel(
          color: homeLat == null ? Colors.white : AppColors.okSoft,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(
                  homeLat == null
                      ? Icons.location_searching_rounded
                      : Icons.location_on_rounded,
                  color: AppColors.primary),
              const SizedBox(width: 8),
              const Expanded(
                child: Text('Pin your home location',
                    style: TextStyle(fontWeight: FontWeight.w800)),
              ),
            ]),
            const SizedBox(height: 6),
            Text(
              homeLat == null
                  ? 'Please do this while you are at home. Nurses and the '
                      'emergency team use this pin to reach you.'
                  : 'Pinned: ${homeLat!.toStringAsFixed(5)}, '
                      '${homeLng!.toStringAsFixed(5)}  '
                      '(accuracy about ${homeAcc!.round()} m)',
              style: const TextStyle(fontSize: 12.5),
            ),
            if (locError != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(locError!,
                    style: const TextStyle(color: AppColors.sos, fontSize: 12.5)),
              ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: locating ? null : _pinHome,
              icon: locating
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.my_location_rounded),
              label: Text(homeLat == null
                  ? 'Use my current location'
                  : 'Update location'),
            ),
          ]),
        ),
      );

  // ---------- document photos ----------
  Future<void> _addDoc(String type, ImageSource source) async {
    try {
      final files = <XFile>[];
      if (source == ImageSource.camera) {
        final f = await _picker.pickImage(
            source: source, imageQuality: 70, maxWidth: 1600);
        if (f != null) files.add(f);
      } else {
        files.addAll(
            await _picker.pickMultiImage(imageQuality: 70, maxWidth: 1600));
      }
      for (final f in files) {
        if (docs[type]!.length >= 5) break;
        docs[type]!.add(
            AttachedDoc(type: type, name: f.name, bytes: await f.readAsBytes()));
      }
      if (mounted) setState(() {});
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not add the photo. Try again.')));
    }
  }

  Widget _docSection(String type, String hint) {
    final list = docs[type]!;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Panel(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(type, style: const TextStyle(fontWeight: FontWeight.w800)),
          Text(hint, style: const TextStyle(fontSize: 12.5)),
          if (list.isNotEmpty) ...[
            const SizedBox(height: 10),
            SizedBox(
              height: 84,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: list.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, i) => Stack(children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.memory(list[i].bytes,
                        width: 84, height: 84, fit: BoxFit.cover),
                  ),
                  Positioned(
                    top: 2,
                    right: 2,
                    child: InkWell(
                      onTap: () => setState(() => list.removeAt(i)),
                      child: const CircleAvatar(
                        radius: 11,
                        backgroundColor: Colors.black54,
                        child: Icon(Icons.close, size: 14, color: Colors.white),
                      ),
                    ),
                  ),
                ]),
              ),
            ),
          ],
          const SizedBox(height: 10),
          Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: list.length >= 5
                    ? null
                    : () => _addDoc(type, ImageSource.camera),
                icon: const Icon(Icons.photo_camera_outlined),
                label: const Text('Take photo'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: list.length >= 5
                    ? null
                    : () => _addDoc(type, ImageSource.gallery),
                icon: const Icon(Icons.photo_library_outlined),
                label: const Text('Choose'),
              ),
            ),
          ]),
        ]),
      ),
    );
  }

  // ---------- reusable inputs ----------
  Widget field(String key, String label,
      {String? Function(String?)? validator,
      TextInputType? keyboard,
      int maxLines = 1,
      String? hint,
      bool obscure = false,
      Widget? suffix}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: c(key),
        keyboardType: keyboard,
        maxLines: maxLines,
        obscureText: obscure,
        validator: validator,
        decoration:
            InputDecoration(labelText: label, hintText: hint, suffixIcon: suffix),
      ),
    );
  }

  Widget dropdown(String label, List<String> items, String value,
      void Function(String) onChanged,
      {bool required = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<String>(
        value: value.isEmpty ? null : value,
        isExpanded: true,
        decoration: InputDecoration(labelText: label),
        validator: required ? (v) => v == null ? 'Required' : null : null,
        items: [
          for (final i in items) DropdownMenuItem(value: i, child: Text(i))
        ],
        onChanged: (v) => setState(() => onChanged(v ?? '')),
      ),
    );
  }

  Widget label(String text, {bool required = false}) => Padding(
        padding: const EdgeInsets.only(top: 4, bottom: 8),
        child: Text(required ? '$text *' : text,
            style: const TextStyle(fontWeight: FontWeight.w700)),
      );

  Widget singleChips(
      String title, List<String> options, String value, void Function(String) set,
      {bool required = false}) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      label(title, required: required),
      Wrap(spacing: 8, runSpacing: 4, children: [
        for (final o in options)
          ChoiceChip(
            label: Text(o),
            selected: value == o,
            onSelected: (_) => setState(() => set(o)),
          ),
      ]),
      const SizedBox(height: 12),
    ]);
  }

  Widget multiChips(String title, List<String> options, Set<String> chosen) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      label(title),
      Wrap(spacing: 8, runSpacing: 4, children: [
        for (final o in options)
          FilterChip(
            label: Text(o),
            selected: chosen.contains(o),
            onSelected: (on) =>
                setState(() => on ? chosen.add(o) : chosen.remove(o)),
          ),
      ]),
      const SizedBox(height: 12),
    ]);
  }

  // ---------- steps ----------
  List<Widget> _account() => [
        field('username', 'Username',
            validator: (v) {
              final t = (v ?? '').trim();
              if (t.length < 3) return 'At least 3 characters';
              if (t.contains(' ')) return 'No spaces allowed';
              return null;
            }),
        field('password', 'Password',
            obscure: hidePw,
            validator: (v) =>
                (v ?? '').length < 6 ? 'At least 6 characters' : null,
            suffix: IconButton(
              icon: Icon(hidePw
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined),
              onPressed: () => setState(() => hidePw = !hidePw),
            )),
        field('confirm', 'Confirm password',
            obscure: hidePw,
            validator: (v) =>
                v != c('password').text ? 'Passwords do not match' : null),
      ];

  List<Widget> _patient() => [
        field('name', 'Full name', validator: req),
        label('Date of birth', required: true),
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: OutlinedButton.icon(
            onPressed: () async {
              final p = await showDatePicker(
                context: context,
                initialDate: dob ?? DateTime(1960),
                firstDate: DateTime(1900),
                lastDate: DateTime.now(),
              );
              if (p != null) setState(() => dob = p);
            },
            icon: const Icon(Icons.cake_outlined),
            label: Text(dob == null
                ? 'Select date of birth'
                : '${dob!.day} ${monthShort(dob!.month)} ${dob!.year}'),
          ),
        ),
        singleChips('Gender', ['Male', 'Female', 'Other'], gender,
            (v) => gender = v,
            required: true),
        singleChips('Marital status',
            ['Single', 'Married', 'Divorced', 'Widowed'], marital,
            (v) => marital = v),
        dropdown('Blood group *', bloodGroups, bloodGroup,
            (v) => bloodGroup = v,
            required: true),
        field('weight', 'Weight in kg (helps with medicine doses)',
            keyboard: TextInputType.number),
        field('phone', 'Phone number',
            keyboard: TextInputType.phone, validator: phone),
        field('email', 'Email address (optional)',
            keyboard: TextInputType.emailAddress,
            validator: (v) => (v == null || v.trim().isEmpty || v.contains('@'))
                ? null
                : 'Enter a valid email'),
        dropdown('Preferred language', languages, language,
            (v) => language = v),
        field('address', 'Home address (where care will be given)',
            maxLines: 3, validator: req),
        field('landmark', 'Landmark (helps the nurse find the house)'),
        dropdown('District *', districts, district, (v) => district = v,
            required: true),
        field('pincode', 'PIN code', keyboard: TextInputType.number),
        _locationPanel(),
      ];

  List<Widget> _emergency() => [
        label('Emergency contact'),
        field('emName', 'Name', validator: req),
        field('emRelation', 'Relationship to patient', validator: req),
        field('emPhone', 'Phone number',
            keyboard: TextInputType.phone, validator: phone),
        const Divider(height: 28),
        label('Primary caregiver at home'),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Same as emergency contact'),
          value: caregiverSame,
          onChanged: (v) => setState(() => caregiverSame = v),
        ),
        if (!caregiverSame) ...[
          field('cgName', 'Caregiver name', validator: req),
          field('cgPhone', 'Caregiver phone',
              keyboard: TextInputType.phone, validator: phone),
        ],
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Caregiver lives with the patient'),
          value: caregiverLivesWith,
          onChanged: (v) => setState(() => caregiverLivesWith = v),
        ),
      ];

  List<Widget> _medical() => [
        field('diagnosis', 'Main diagnosis / condition',
            hint: 'e.g. Lung cancer', validator: req),
        field('stage', 'Stage / current status',
            hint: 'e.g. Stage 4, advanced illness'),
        field('hospital', 'Treating hospital and doctor',
            hint: 'e.g. Amrita Hospital, Dr. ...'),
        field('allergies', 'Drug or food allergies',
            hint: "Write 'None' if there are none", validator: req),
        multiChips('Other health conditions', conditionOptions, conditions),
        field('medicines', 'Current medicines (name and dose)',
            maxLines: 3, hint: 'One per line'),
        label('Pain level today (0 = none, 10 = worst)'),
        Slider(
          value: pain,
          min: 0,
          max: 10,
          divisions: 10,
          label: pain.round().toString(),
          onChanged: (v) => setState(() => pain = v),
        ),
        Center(child: Text('${pain.round()} / 10')),
        const SizedBox(height: 8),
        field('painLocation', 'Where is the pain?',
            hint: 'e.g. lower back, abdomen'),
        dropdown('Mobility *', mobilityOptions, mobility, (v) => mobility = v,
            required: true),
        multiChips('Equipment or support needed at home', equipmentOptions,
            equipment),
      ];

  List<Widget> _insurance() => [
        const Text(
            'All optional. Add any health insurance or government scheme '
            '(for example Ayushman Bharat or KASP).',
            style: TextStyle(fontSize: 12.5)),
        const SizedBox(height: 12),
        label('Primary insurance'),
        field('insurance', 'Insurance / scheme name'),
        field('policyHolder', "Policyholder's name"),
        field('policyNo', 'Policy number'),
        field('groupNo', 'Group number'),
        field('insurance2', 'Secondary insurance (if applicable)'),
        const Divider(height: 28),
        label('Primary care physician'),
        field('physician', 'Physician name'),
        field('clinic', 'Practice / clinic name'),
        field('physicianPhone', 'Phone number',
            keyboard: TextInputType.phone,
            validator: (v) => phone(v, required: false)),
      ];

  List<Widget> _care() => [
        field('reason', 'Reason for requesting home care',
            maxLines: 4,
            hint: 'Describe your needs and what worries you most',
            validator: req),
        multiChips('Services needed', serviceOptions, services),
        label('Documents (optional, up to 5 photos each)'),
        _docSection('Referral letter',
            "From your hospital or doctor, if you have one."),
        _docSection('Prescriptions', 'Current medicine prescriptions.'),
        _docSection('ID proof',
            'Any ID (e.g. ration card, voter ID). Aadhaar is not required.'),
        const SizedBox(height: 16),
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          value: consent,
          onChanged: (v) => setState(() => consent = v ?? false),
          title: const Text(
              'I agree to receive home care and to share my health information '
              'with the care team. *',
              style: TextStyle(fontSize: 13.5)),
        ),
      ];

  // ---------- navigation ----------
  bool _validate() {
    final ok = _keys[step].currentState?.validate() ?? true;
    String? e;
    if (step == 1) {
      if (dob == null) {
        e = 'Please select the date of birth';
      } else if (gender.isEmpty) {
        e = 'Please select the gender';
      }
    }
    if (step == 5 && !consent) e = 'Please accept the consent to continue';
    setState(() => error = e);
    return ok && e == null;
  }

  void _next() {
    if (!_validate()) return;
    if (step < stepTitles.length - 1) {
      setState(() => step++);
    } else {
      _submit();
    }
  }

  Future<void> _submit() async {
    final s = context.read<AppState>();
    final t = (String k) => c(k).text.trim();
    final profile = PatientProfile(
      fullName: t('name'),
      dob: dob,
      gender: gender,
      maritalStatus: marital,
      bloodGroup: bloodGroup,
      weight: t('weight'),
      phone: t('phone'),
      email: t('email'),
      language: language,
      address: [t('address'), if (t('landmark').isNotEmpty) 'Near ${t('landmark')}']
          .join(', '),
      district: district,
      pincode: t('pincode'),
      emergencyName: t('emName'),
      emergencyRelation: t('emRelation'),
      emergencyPhone: t('emPhone'),
      caregiverName: caregiverSame ? t('emName') : t('cgName'),
      caregiverPhone: caregiverSame ? t('emPhone') : t('cgPhone'),
      caregiverLivesWith: caregiverLivesWith,
      diagnosis: t('diagnosis'),
      stage: t('stage'),
      hospital: t('hospital'),
      allergies: t('allergies'),
      conditions: conditions.toList(),
      medicines: t('medicines'),
      painLevel: pain.round(),
      painLocation: t('painLocation'),
      mobility: mobility,
      equipment: equipment.toList(),
      insurance: t('insurance'),
      policyHolder: t('policyHolder'),
      policyNumber: t('policyNo'),
      groupNumber: t('groupNo'),
      secondaryInsurance: t('insurance2'),
      physician: t('physician'),
      clinic: t('clinic'),
      physicianPhone: t('physicianPhone'),
      reason: t('reason'),
      services: services.toList(),
      homeLat: homeLat,
      homeLng: homeLng,
      documents: [for (final l in docs.values) ...l],
    );
    setState(() {
      busy = true;
      error = null;
    });
    final err = await s.signUp(profile, t('username'), c('password').text);
    if (!mounted) return;
    if (err == null) {
      // Role is now "patient", so main.dart shows the patient app.
      Navigator.of(context).popUntil((r) => r.isFirst);
      return;
    }
    setState(() {
      busy = false;
      error = s.t(err);
      step = 0; // username / password problems are on the first step
    });
  }

  @override
  Widget build(BuildContext context) {
    final steps = [
      _account(), _patient(), _emergency(), _medical(), _insurance(), _care()
    ];
    final last = step == stepTitles.length - 1;
    return Scaffold(
      appBar: AppBar(title: const Text('Patient registration')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Step ${step + 1} of ${stepTitles.length}',
                      style: const TextStyle(fontSize: 12.5)),
                  const SizedBox(height: 4),
                  Text(stepTitles[step],
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: (step + 1) / stepTitles.length,
                      minHeight: 8,
                      backgroundColor: AppColors.primarySoft,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _keys[step],
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: steps[step],
                  ),
                ),
              ),
            ),
            if (error != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(children: [
                  const Icon(Icons.error_outline,
                      color: AppColors.sos, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(error!,
                        style: const TextStyle(color: AppColors.sos)),
                  ),
                ]),
              ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(children: [
                if (step > 0)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: busy ? null : () => setState(() => step--),
                      child: const Text('Back'),
                    ),
                  ),
                if (step > 0) const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: busy ? null : _next,
                    child: busy
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                                strokeWidth: 2.5, color: Colors.white))
                        : Text(last ? 'Create account' : 'Next'),
                  ),
                ),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}
