import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../app/l10n/app_localizations.dart';
import '../../app/tokens.dart';
import '../about/domain/about.dart';
import '../about/presentation/about_words.dart';
import '../friends/friends.dart';
import 'children.dart';

/// The grown-up form for one child: their picture, About me and My school.
/// Everything is saved on this tablet as it is typed.
class AboutChildScreen extends ConsumerStatefulWidget {
  const AboutChildScreen({super.key, required this.id});

  final String id;

  @override
  ConsumerState<AboutChildScreen> createState() => _AboutChildScreenState();
}

class _AboutChildScreenState extends ConsumerState<AboutChildScreen> {
  late final AboutMe _start = ref.read(aboutProvider(widget.id));
  late final _name = TextEditingController(text: _start.name);
  late final _phone = TextEditingController(text: _start.phone);
  late final _house = TextEditingController(text: _start.house);
  late final _street = TextEditingController(text: _start.street);
  late final _district = TextEditingController(text: _start.district);
  late final _school = TextEditingController(text: _start.school);
  late final _bus = TextEditingController(text: _start.bus);
  late final _lunch = TextEditingController(text: _start.lunch);
  late final _loginUser = TextEditingController(text: _start.loginUser);
  late final _loginPassword = TextEditingController(text: _start.loginPassword);
  late final _teachers = [
    for (var i = 0; i < 3; i++) TextEditingController(text: i < _start.teachers.length ? _start.teachers[i].name : ''),
  ];
  late final _roles = [
    for (var i = 0; i < 3; i++) i < _start.teachers.length ? _start.teachers[i].role : TeacherRole.teacher,
  ];

  @override
  void dispose() {
    for (final c in [
      _name,
      _phone,
      _house,
      _street,
      _district,
      _school,
      _bus,
      _lunch,
      _loginUser,
      _loginPassword,
      ..._teachers,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  AboutMe get _about => ref.read(aboutProvider(widget.id));
  void _set(AboutMe a) => ref.read(aboutProvider(widget.id).notifier).set(a);

  void _saveTeachers() => _set(
    _about.copyWith(
      teachers: [
        for (var i = 0; i < 3; i++)
          if (_teachers[i].text.trim().isNotEmpty) Teacher(_teachers[i].text.trim(), _roles[i]),
      ],
    ),
  );

  Future<void> _pickBirthday() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _about.birthday ?? DateTime(now.year - 6, now.month, now.day),
      firstDate: DateTime(now.year - 25),
      lastDate: now,
      initialEntryMode: DatePickerEntryMode.calendarOnly,
    );
    if (picked != null) _set(_about.copyWith(birthday: () => picked));
  }

  Future<void> _remove(String name) async {
    final t = AppLocalizations.of(context)!;
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(t.removeChildAsk(name)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(t.cancel)),
          FilledButton(
            key: const ValueKey('remove-yes'),
            style: FilledButton.styleFrom(backgroundColor: RiseColors.red),
            onPressed: () => Navigator.pop(context, true),
            child: Text(t.remove),
          ),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    ref.read(childrenProvider.notifier).remove(widget.id);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final lang = Localizations.localeOf(context).languageCode;
    final about = ref.watch(aboutProvider(widget.id));
    final children = ref.watch(childrenProvider);
    final index = children.indexWhere((c) => c.id == widget.id);
    if (index < 0) return const SizedBox.shrink();
    final me = children[index];
    final shownName = about.name.trim().isEmpty ? t.childNoName(index + 1) : about.name.trim();

    Widget heading(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
      child: Text(
        text,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: RiseColors.blue),
      ),
    );
    Widget field(
      String key,
      TextEditingController c,
      String label,
      void Function(String) onChanged, {
      bool digits = false,
      int? max,
      IconData? icon,
    }) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
      child: TextField(
        key: ValueKey('field-$key'),
        controller: c,
        keyboardType: digits ? TextInputType.number : TextInputType.text,
        inputFormatters: [
          if (digits) FilteringTextInputFormatter.digitsOnly,
          if (max != null) LengthLimitingTextInputFormatter(max),
        ],
        decoration: InputDecoration(labelText: label, prefixIcon: icon == null ? null : Icon(icon)),
        onChanged: onChanged,
      ),
    );

    return Scaffold(
      appBar: AppBar(title: Text('${t.aboutEdit}: $shownName')),
      body: SafeArea(
        // Not a lazy list: the form is short, and every field stays built.
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Row(
                  children: [
                    const Icon(Icons.lock_outline_rounded, color: RiseColors.muted),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(t.aboutPrivacy, style: const TextStyle(color: RiseColors.muted)),
                    ),
                  ],
                ),
              ),
              heading(t.fieldAnimal),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final f in Friend.values)
                      Semantics(
                        button: true,
                        selected: me.animal == f,
                        label: friendWord(t, f),
                        child: InkWell(
                          key: ValueKey('animal-${f.name}'),
                          customBorder: const CircleBorder(),
                          onTap: () => ref.read(childrenProvider.notifier).setAnimal(widget.id, f),
                          child: Container(
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                width: 4,
                                color: me.animal == f ? RiseColors.blue : Colors.transparent,
                              ),
                            ),
                            child: ChildAvatar(child: ChildInfo(me.id, f, me.color), size: 56),
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              heading(t.aboutMeHeading),
              field('name', _name, t.fieldName, (v) => _set(_about.copyWith(name: v)), icon: Icons.badge_outlined),
              ListTile(
                key: const ValueKey('field-birthday'),
                minTileHeight: 56,
                leading: const Icon(Icons.cake_outlined),
                title: Text(t.fieldBirthday),
                subtitle: Text(about.birthday == null ? t.notSet : DateFormat.yMMMMd(lang).format(about.birthday!)),
                trailing: about.birthday == null
                    ? const Icon(Icons.chevron_right)
                    : IconButton(
                        tooltip: t.clear,
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => _set(_about.copyWith(birthday: () => null)),
                      ),
                onTap: _pickBirthday,
              ),
              field(
                'phone',
                _phone,
                t.fieldPhone,
                (v) => _set(_about.copyWith(phone: digitsOnly(v))),
                digits: true,
                max: 10,
                icon: Icons.phone_outlined,
              ),
              field('house', _house, t.fieldHouse, (v) => _set(_about.copyWith(house: v)), icon: Icons.home_outlined),
              field('street', _street, t.fieldStreet, (v) => _set(_about.copyWith(street: v))),
              field('district', _district, t.fieldDistrict, (v) => _set(_about.copyWith(district: v))),

              heading(t.mySchoolHeading),
              field(
                'school',
                _school,
                t.fieldSchool,
                (v) => _set(_about.copyWith(school: v)),
                icon: Icons.school_outlined,
              ),
              ListTile(
                minTileHeight: 56,
                leading: const Icon(Icons.class_outlined),
                title: Text(t.fieldGrade),
                trailing: DropdownButton<Grade?>(
                  key: const ValueKey('field-grade'),
                  value: about.grade,
                  onChanged: (g) => _set(_about.copyWith(grade: () => g)),
                  items: [
                    DropdownMenuItem(value: null, child: Text(t.notSet)),
                    for (final g in Grade.values) DropdownMenuItem(value: g, child: Text(gradeWord(t, g))),
                  ],
                ),
              ),
              for (var i = 0; i < 3; i++)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
                  child: Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12,
                    runSpacing: 4,
                    children: [
                      ConstrainedBox(
                        constraints: const BoxConstraints(minWidth: 200, maxWidth: 320),
                        child: TextField(
                          key: ValueKey('field-teacher-$i'),
                          controller: _teachers[i],
                          decoration: InputDecoration(
                            labelText: t.fieldTeacher(i + 1),
                            prefixIcon: const Icon(Icons.person_outline),
                          ),
                          onChanged: (_) => _saveTeachers(),
                        ),
                      ),
                      DropdownButton<TeacherRole>(
                        key: ValueKey('field-role-$i'),
                        value: _roles[i],
                        onChanged: (r) {
                          if (r == null) return;
                          setState(() => _roles[i] = r);
                          _saveTeachers();
                        },
                        items: [
                          for (final r in TeacherRole.values) DropdownMenuItem(value: r, child: Text(roleWord(t, r))),
                        ],
                      ),
                    ],
                  ),
                ),
              ListTile(
                minTileHeight: 56,
                leading: const Icon(Icons.directions_walk_rounded),
                title: Text(t.fieldWayHome),
                trailing: DropdownButton<WayHome?>(
                  key: const ValueKey('field-way'),
                  value: about.wayHome,
                  onChanged: (w) => _set(_about.copyWith(wayHome: () => w)),
                  items: [
                    DropdownMenuItem(value: null, child: Text(t.notSet)),
                    for (final w in WayHome.values) DropdownMenuItem(value: w, child: Text(wayWord(t, w))),
                  ],
                ),
              ),
              if (about.wayHome == WayHome.bus)
                field(
                  'bus',
                  _bus,
                  t.fieldBus,
                  (v) => _set(_about.copyWith(bus: digitsOnly(v))),
                  digits: true,
                  max: 3,
                  icon: Icons.directions_bus_outlined,
                ),

              field(
                'lunch',
                _lunch,
                t.fieldLunch,
                (v) => _set(_about.copyWith(lunch: digitsOnly(v))),
                digits: true,
                max: 6,
                icon: Icons.lunch_dining_outlined,
              ),

              heading(t.loginHeading),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.info_outline_rounded, color: RiseColors.muted),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(t.loginNote, key: const ValueKey('login-note'), style: const TextStyle(color: RiseColors.muted)),
                    ),
                  ],
                ),
              ),
              field(
                'login-user',
                _loginUser,
                t.fieldLoginUser,
                (v) => _set(_about.copyWith(loginUser: v.trim())),
                max: 24,
                icon: Icons.computer_outlined,
              ),
              field(
                'login-password',
                _loginPassword,
                t.fieldLoginPassword,
                (v) => _set(_about.copyWith(loginPassword: v.trim())),
                max: 24,
                icon: Icons.password_rounded,
              ),

              if (children.length > 1)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
                  child: OutlinedButton.icon(
                    key: const ValueKey('remove-child'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                      foregroundColor: RiseColors.red,
                    ),
                    onPressed: () => _remove(shownName),
                    icon: const Icon(Icons.delete_outline_rounded),
                    label: Text(t.removeChild),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: FilledButton(
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(t.close),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
