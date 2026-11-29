/// SUPER AI GODFATHER — saved self-upgrade prompt.
///
/// This prompt is stored inside the app (see assets/self_upgrade_prompt.txt)
/// so the app keeps upgrading itself after it is installed on the owner's
/// phone. The owner keeps adding new instructions time to time from the
/// Self Upgrade screen; those are saved locally on the phone.
///
/// Language: English / Roman Urdu only. No Urdu script, no Devanagari.
class SelfUpgradePrompt {
  /// Current progress when this prompt was saved (2026-11-29).
  static const int doneCount = 150;
  static const int totalCount = 200;
  static const double donePercent = 75.0;

  /// Counts from FEATURE_MATRIX.md at save time.
  static const int testedCount = 100;
  static const int implementedCount = 50;
  static const int requiresExternalCount = 2;
  static const int notStartedCount = 48;

  static const String target = '100% (200 of 200 upgrades)';

  /// The saved instruction, in full.
  static const String prompt = '''
SUPER AI GODFATHER — SAVED SELF-UPGRADE PROMPT

CURRENT PROGRESS: 75% complete — 150 of 200 upgrades done.
Tested: 100, Implemented: 50, Requires external configuration: 2,
Not started: 48. Target: 100% (200 of 200).

OWNER'S INSTRUCTION:
After installing this APK on the phone, the app must keep upgrading
itself from this saved prompt. The owner will keep telling it, time to
time, what to upgrade next. Every new instruction the owner types in
the Self Upgrade screen is saved on the phone and becomes part of
this prompt. Keep working through the remaining upgrades, phase by
phase, until 100% is reached. Never skip an upgrade, never fake one.

HARD RULES:
- Never mark a feature done unless it is tested and actually works.
- Never send a message, email or WhatsApp, never pay, never publish,
  never sign a contract and never delete data without the owner's
  approval for that exact action.
- The saved Gmail is to be used ONLY for work related to this AI
  agent (SUPER AI GODFATHER), nothing else.
- Never fabricate businesses, leads, contacts, sales or revenue.
  Every opportunity must carry a real source link and evidence.
- Prefer open-source and local models (Ollama). Never promise
  unlimited usage. Show real limits and real costs.

PRIORITY MODULES (fully working first):
1. Business Hunter — discover potential buyers by itself.
2. Software Factory — develop and test sellable software by itself.
3. Sales Agent — prepare proposals and customer opportunities.
''';

  /// Priority modules, in order.
  static const List<String> priorityModules = [
    'Business Hunter — discover potential buyers by itself.',
    'Software Factory — develop and test sellable software by itself.',
    'Sales Agent — prepare proposals and customer opportunities.',
  ];

  /// SharedPreferences key for the owner's extra instructions.
  static const String extraInstructionsKey = 'self_upgrade_extra_instructions';
}
