import 'package:flutter/material.dart';
import '../models/models.dart';

const kFrequencies = [
  'Once daily (OD)',
  'Twice daily (BD)',
  'Three times daily (TDS)',
  'Four times daily (QID)',
  'At night (HS)',
  'Only when needed (SOS)',
];
const kFoodTimings = ['Any time', 'Before food', 'After food', 'With food'];

class ParsedPrescription {
  final String doctor;
  final DateTime? date;
  final List<RxItem> items;
  const ParsedPrescription(this.doctor, this.date, this.items);
}

/// Turns the raw text from an OCR engine into editable medicine lines.
/// Understands lines such as:
///   "1. Tab. Paracetamol 650 mg  1-1-1  x 5 days (after food)"
///   "Cap. Gabapentin 300 mg HS x 14 days"
///   "Syp. Lactulose 10 ml BD for 1 week"
/// Anything it cannot read is left blank and highlighted for the patient.
class PrescriptionParser {
  static final _prefix = RegExp(
      r'^\s*(?:\d+\s*[.)]\s*)?(?:tab(?:let)?s?|cap(?:sule)?s?|syp|syrup|susp(?:ension)?|inj(?:ection)?|oint(?:ment)?|drops?|patch|gel|cream)\b\.?\s*(.*)$',
      caseSensitive: false);
  static final _strength = RegExp(
      r'(\d+(?:\.\d+)?)\s*(mg|mcg|µg|ug|g|ml|iu|%)(?![a-z])',
      caseSensitive: false);
  static final _pattern = RegExp(
      r'\b([0-3](?:\.5)?)\s*[-–]\s*([0-3](?:\.5)?)\s*[-–]\s*([0-3](?:\.5)?)(?:\s*[-–]\s*([0-3](?:\.5)?))?\b');
  static final _abbr =
      RegExp(r'\b(OD|BD|BID|TDS|TID|QID|QDS|HS|SOS|PRN)\b', caseSensitive: false);
  static final _words = RegExp(
      r'\b(once|twice|thrice|three times|four times)\s*(?:a|per)?\s*(?:day|daily)\b',
      caseSensitive: false);
  static final _night =
      RegExp(r'\b(at\s+night|bed\s?time)\b', caseSensitive: false);
  static final _dur = RegExp(
      r'(?:x|×|for)?\s*(\d+)\s*(days?|weeks?|wks?|months?)\b',
      caseSensitive: false);
  static final _before =
      RegExp(r'\b(before\s+(?:food|meals?)|BF)\b', caseSensitive: false);
  static final _after =
      RegExp(r'\b(after\s+(?:food|meals?)|AF)\b', caseSensitive: false);
  static final _with = RegExp(r'\bwith\s+(?:food|meals?)\b', caseSensitive: false);
  static final _date = RegExp(r'(\d{1,2})[/\-.](\d{1,2})[/\-.](\d{2,4})');
  static final _doctor = RegExp(
      r'^(?:dr\.?|doctor)\s+([A-Za-z][A-Za-z .]+?)(?:\s+(?:MBBS|MD|MS|DM|BDS|DNB)\b.*)?$',
      caseSensitive: false);

  static ParsedPrescription parse(String raw) {
    final lines = raw
        .split(RegExp(r'[\r\n]+'))
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();
    var doctor = '';
    DateTime? date;
    final items = <RxItem>[];

    for (final line in lines) {
      if (doctor.isEmpty) {
        final m = _doctor.firstMatch(line);
        if (m != null) {
          doctor = 'Dr. ${m.group(1)!.trim()}';
          continue;
        }
      }
      final dm = _date.firstMatch(line);
      if (date == null && dm != null && !_strength.hasMatch(line)) {
        var y = int.parse(dm.group(3)!);
        if (y < 100) y += 2000;
        final d = int.parse(dm.group(1)!), mo = int.parse(dm.group(2)!);
        if (mo >= 1 && mo <= 12 && d >= 1 && d <= 31) {
          date = DateTime(y, mo, d);
          continue;
        }
      }
      final item = _item(line);
      if (item != null) items.add(item);
    }
    return ParsedPrescription(doctor, date, items);
  }

  static RxItem? _item(String line) {
    final pm = _prefix.firstMatch(line);
    final body = pm != null
        ? pm.group(1)!
        : line.replaceFirst(RegExp(r'^\s*\d+\s*[.)]\s*'), '');
    final sm = _strength.firstMatch(body);
    final pat = _pattern.firstMatch(body);
    final ab = _abbr.firstMatch(body);
    final wd = _words.firstMatch(body);
    final du = _dur.firstMatch(body);
    final hasFreq = pat != null || ab != null || wd != null;
    if (pm == null && !(sm != null && hasFreq)) return null;

    // name = text before the first dose / frequency / duration token
    var cut = body.length;
    for (final m in [sm, pat, ab, wd, du]) {
      if (m != null && m.start < cut) cut = m.start;
    }
    var name = body.substring(0, cut).replaceAll(RegExp(r'[\-–,:(\s]+$'), '').trim();
    if (name.isNotEmpty) name = name[0].toUpperCase() + name.substring(1);

    final dose = sm == null ? '' : '${sm.group(1)} ${sm.group(2)!.toLowerCase()}';

    // frequency
    var freq = '';
    if (pat != null) {
      final vals = [
        for (var i = 1; i <= 4; i++) double.tryParse(pat.group(i) ?? '0') ?? 0.0
      ];
      final n = vals.where((v) => v > 0).length;
      if (pat.group(4) == null && n == 1 && vals[2] > 0) {
        freq = 'At night (HS)';
      } else {
        freq = n == 1
            ? 'Once daily (OD)'
            : n == 2
                ? 'Twice daily (BD)'
                : n == 3
                    ? 'Three times daily (TDS)'
                    : n >= 4
                        ? 'Four times daily (QID)'
                        : '';
      }
    } else if (ab != null) {
      switch (ab.group(1)!.toUpperCase()) {
        case 'OD':
          freq = 'Once daily (OD)';
        case 'BD' || 'BID':
          freq = 'Twice daily (BD)';
        case 'TDS' || 'TID':
          freq = 'Three times daily (TDS)';
        case 'QID' || 'QDS':
          freq = 'Four times daily (QID)';
        case 'HS':
          freq = 'At night (HS)';
        default:
          freq = 'Only when needed (SOS)';
      }
    } else if (wd != null) {
      final w = wd.group(1)!.toLowerCase();
      freq = w == 'once'
          ? 'Once daily (OD)'
          : w == 'twice'
              ? 'Twice daily (BD)'
              : (w == 'thrice' || w == 'three times')
                  ? 'Three times daily (TDS)'
                  : 'Four times daily (QID)';
    } else if (_night.hasMatch(body)) {
      freq = 'At night (HS)';
    }

    // duration
    var days = 0;
    if (du != null) {
      final n = int.parse(du.group(1)!);
      final u = du.group(2)!.toLowerCase();
      days = u.startsWith('w') ? n * 7 : u.startsWith('m') ? n * 30 : n;
    }

    // food timing
    var food = 'Any time';
    if (_before.hasMatch(body)) {
      food = 'Before food';
    } else if (_after.hasMatch(body)) {
      food = 'After food';
    } else if (_with.hasMatch(body)) {
      food = 'With food';
    }

    int? qty;
    if (days > 0 && freq.isNotEmpty && !freq.startsWith('Only')) {
      qty = days * slotsFor(freq).length;
    }

    return RxItem(
      name: name,
      dose: dose,
      frequency: freq,
      days: days,
      food: food,
      quantity: qty,
      fromOcr: true,
    );
  }

  /// Reminder times used to build the daily schedule.
  static List<TimeOfDay> slotsFor(String freq) {
    switch (freq) {
      case 'Once daily (OD)':
        return const [TimeOfDay(hour: 9, minute: 0)];
      case 'Twice daily (BD)':
        return const [TimeOfDay(hour: 8, minute: 0), TimeOfDay(hour: 20, minute: 0)];
      case 'Three times daily (TDS)':
        return const [
          TimeOfDay(hour: 8, minute: 0),
          TimeOfDay(hour: 14, minute: 0),
          TimeOfDay(hour: 20, minute: 0)
        ];
      case 'Four times daily (QID)':
        return const [
          TimeOfDay(hour: 6, minute: 0),
          TimeOfDay(hour: 12, minute: 0),
          TimeOfDay(hour: 18, minute: 0),
          TimeOfDay(hour: 22, minute: 0)
        ];
      case 'At night (HS)':
        return const [TimeOfDay(hour: 21, minute: 0)];
      default: // only when needed
        return const [TimeOfDay(hour: 12, minute: 0)];
    }
  }
}
