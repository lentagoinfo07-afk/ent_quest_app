import '../widgets/phone_formatter.dart';
import 'city_picker.dart';
import '../widgets/steppe_landscape.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/supabase_service.dart';
import '../state/qadam_controller.dart';
import '../theme/qadam_theme.dart';
import '../widgets/barys_mascot.dart';

class Access extends StatefulWidget {
  const Access({super.key, required this.service, required this.app});
  final SupabaseService service;
  final Widget Function(QadamController) app;
  @override
  State<Access> createState() => _AccessState();
}

class _AccessState extends State<Access> {
  bool preview = false, kk = false;
  static const demo = bool.fromEnvironment('QADAM_DEMO');
  @override
  Widget build(BuildContext context) {
    final service = widget.service;
    return StreamBuilder<AuthState>(
      stream: service.authChanges,
      builder: (context, snapshot) {
        final user = service.currentUser;
        if (preview || user != null) {
          return _Session(
            key: ValueKey(user?.id),
            host: widget,
            kk: kk,
            exit: () => setState(() => preview = false),
          );
        }
        return _Cover(
          kk: kk,
          change: () => setState(() => kk = !kk),
          child: Builder(
            builder: (context) {
              Future<void> login(OAuthProvider p) async {
                try {
                  await service.login(p);
                } catch (_) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          kk
                              ? 'Кіру мүмкін болмады'
                              : 'Не удалось открыть вход. Попробуйте ещё раз.',
                        ),
                      ),
                    );
                  }
                }
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    kk ? 'Qadam-ға қош келдіңіз' : 'Добро пожаловать в Qadam',
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    kk
                        ? 'Қазақстан тарихы, математикалық және оқу сауаттылығы'
                        : 'История Казахстана, математическая грамотность и грамотность чтения',
                    style: const TextStyle(
                      color: Color(0xff53657b),
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 26),
                  for (final p in [OAuthProvider.google, OAuthProvider.apple])
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 54),
                          backgroundColor: p == OAuthProvider.apple
                              ? Colors.black
                              : const Color(0xff2457bf),
                          disabledBackgroundColor: const Color(0xffe4eaf1),
                          disabledForegroundColor: const Color(0xff566579),
                        ),
                        onPressed: service.isConfigured ? () => login(p) : null,
                        icon: p == OAuthProvider.apple
                            ? const Icon(Icons.apple, size: 25)
                            : const Text(
                                'G',
                                style: TextStyle(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 20,
                                ),
                              ),
                        label: Text(
                          kk
                              ? '${p == OAuthProvider.google ? 'Google' : 'Apple ID'} арқылы кіру'
                              : 'Войти через ${p == OAuthProvider.google ? 'Google' : 'Apple ID'}',
                        ),
                      ),
                    ),
                  if (!service.isConfigured) ...[
                    Text(
                      kk
                          ? 'Кіру әлі бапталмаған'
                          : 'Вход через аккаунт пока не настроен',
                      textAlign: TextAlign.center,
                    ),
                    if (demo)
                      Padding(
                        padding: const EdgeInsets.only(top: 16),
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(0, 54),
                            backgroundColor: const Color(0xff007966),
                          ),
                          onPressed: () => setState(() => preview = true),
                          child: Text(
                            kk ? 'Демо нұсқаны ашу' : 'Открыть демоверсию',
                          ),
                        ),
                      ),
                  ],
                ],
              );
            },
          ),
        );
      },
    );
  }
}

class _Cover extends StatelessWidget {
  const _Cover({required this.child, required this.kk, this.change});
  final Widget child;
  final bool kk;
  final VoidCallback? change;
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Qadam',
    theme: buildQadamTheme(Brightness.light),
    home: Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, b) {
            final wide = b.maxWidth > 780;
            final profile = change == null;
            final art = profile
                ? _ProfileBanner(kk: kk, wide: wide)
                : ClipRRect(
                    borderRadius: BorderRadius.circular(28),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        ClipRect(
                          child: FractionallySizedBox(
                            widthFactor: 2,
                            heightFactor: 2,
                            alignment: Alignment.bottomRight,
                            child: Image.asset(
                              'assets/steppe.png',
                              fit: BoxFit.cover,
                              alignment: Alignment.bottomRight,
                            ),
                          ),
                        ),
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Color(0x99062040),
                                Colors.transparent,
                                Color(0x44052834),
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          left: 22,
                          top: 18,
                          child: Text(
                            'Qadam',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: wide ? 40 : 28,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -1.4,
                            ),
                          ),
                        ),
                        Align(
                          alignment: const Alignment(0, .65),
                          child: BarysMascot(
                            mood: BarysMood.greeting,
                            size: wide ? 285 : 135,
                          ),
                        ),
                      ],
                    ),
                  );
            final form = Padding(
              padding: wide
                  ? const EdgeInsets.all(32)
                  : profile
                  ? const EdgeInsets.fromLTRB(12, 16, 12, 0)
                  : const EdgeInsets.all(12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (change != null)
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: change,
                        child: Text(kk ? 'Русский' : 'Қазақша'),
                      ),
                    ),
                  child,
                ],
              ),
            );
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: b.maxHeight),
                child: Center(
                  child: Container(
                    margin: const EdgeInsets.all(14),
                    padding: const EdgeInsets.all(10),
                    constraints: BoxConstraints(maxWidth: wide ? 1000 : 480),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(36),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x120d3555),
                          blurRadius: 40,
                          offset: Offset(0, 15),
                        ),
                      ],
                    ),
                    child: wide
                        ? Row(
                            children: [
                              Expanded(
                                child: SizedBox(height: 580, child: art),
                              ),
                              Expanded(child: form),
                            ],
                          )
                        : Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(height: profile ? 154 : 210, child: art),
                              form,
                            ],
                          ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    ),
  );
}

class _Session extends StatefulWidget {
  const _Session({
    super.key,
    required this.host,
    required this.kk,
    required this.exit,
  });
  final Access host;
  final bool kk;
  final VoidCallback exit;
  @override
  State<_Session> createState() => _SessionState();
}

class _SessionState extends State<_Session> with WidgetsBindingObserver {
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && ready) {
      unawaited(c.refreshMotivation());
      unawaited(c.refreshCatalog());
    }
  }

  Timer? demoUpdates;
  late final c = QadamController(supabase: widget.host.service);
  final key = GlobalKey<FormState>();
  late final name = TextEditingController(
    text: c.supabase.currentUser?.userMetadata?['full_name'] as String?,
  );
  final phone = TextEditingController(), city = TextEditingController();
  String grade = '';
  bool loading = true, ready = false, failed = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (!widget.host.service.isConfigured &&
        const bool.fromEnvironment('dart.library.js_interop')) {
      demoUpdates = Timer.periodic(const Duration(seconds: 4), (_) {
        if (ready && c.tabIndex == 0) unawaited(c.refreshCatalog());
      });
    }
    load();
  }

  Future<void> load() async {
    try {
      await c.init();
      if (!mounted) return;
      final data = c.supabase.currentUser?.userMetadata;
      ready =
          data?['qadam_profile'] == true ||
          (c.supabase.isSignedIn && Uri.base.queryParameters['admin'] == '1');
      if (!c.supabase.isConfigured) {
        name.text = widget.kk ? 'Айдана Үлгі' : 'Айдана Пример';
        phone.text = '+7 (000) 000-00-00';
        city.text = 'Алматы';
      }
      if (!ready) c.setLanguage(widget.kk ? 'kk' : 'ru');
    } catch (_) {
      failed = true;
    }
    if (mounted) setState(() => loading = false);
  }

  @override
  void dispose() {
    demoUpdates?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    name.dispose();
    phone.dispose();
    city.dispose();
    c.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (!key.currentState!.validate()) return;
    setState(() => loading = true);
    try {
      if (c.supabase.isConfigured) {
        await Supabase.instance.client.auth.updateUser(
          UserAttributes(
            data: {
              'qadam_profile': true,
              'full_name': name.text.trim(),
              'contact_phone': phone.text.replaceAll(RegExp(r'[^+0-9]'), ''),
              'city': city.text.trim(),
              'grade': grade,
            },
          ),
        );
      }
      c.completeOnboarding();
      ready = true;
    } catch (_) {
      failed = true;
    }
    if (mounted) setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final k = widget.kk;
    if (!loading && ready && c.ready) {
      return widget.host.app(c);
    }
    return _Cover(
      kk: k,
      child: loading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: key,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (!c.supabase.isConfigured)
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xffdef6eb),
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: const Text(
                            'Демо',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: Color(0xff00644e),
                              fontSize: 12,
                            ),
                          ),
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Text(
                            k
                                ? 'Деректер сақталмайды'
                                : 'Данные анкеты не сохраняются',
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: Color(0xff586777),
                            ),
                          ),
                        ),
                      ],
                    ),
                  if (failed)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text(
                        k
                            ? 'Қате шықты. Қайталап көріңіз.'
                            : 'Ошибка подключения. Попробуйте ещё раз.',
                        style: const TextStyle(color: Color(0xffaf3434)),
                      ),
                    ),
                  if (c.ready) ...[
                    for (final field in [name, phone]) ...[
                      _label(
                        field == name
                            ? (k ? 'Аты-жөні' : 'ФИО')
                            : (k ? 'Телефон нөмірі' : 'Телефон'),
                      ),
                      TextFormField(
                        controller: field,
                        inputFormatters: field == phone
                            ? const [PhoneFormatter()]
                            : null,
                        maxLength: field == phone ? null : 100,
                        textInputAction: TextInputAction.next,
                        textCapitalization: field == phone
                            ? TextCapitalization.none
                            : TextCapitalization.words,
                        autofillHints: [
                          field == phone
                              ? AutofillHints.telephoneNumber
                              : AutofillHints.name,
                        ],
                        keyboardType: field == phone
                            ? TextInputType.phone
                            : TextInputType.text,
                        style: _inputStyle,
                        decoration: _decoration(
                          field == name
                              ? Icons.person_outline_rounded
                              : Icons.phone_outlined,
                          field == name
                              ? (k ? 'Атыңыз бен тегіңіз' : 'Имя и фамилия')
                              : PhoneFormatter.mask,
                        ),
                        validator: (v) {
                          final value = v!.trim();
                          if (field == phone &&
                              !PhoneFormatter.complete.hasMatch(value)) {
                            return k ? 'Нөмірді тексеріңіз' : 'Проверьте номер';
                          }
                          if (value.length < 2 ||
                              field == name &&
                                  value.split(RegExp(r'\s+')).length < 2) {
                            return k
                                ? 'Толық енгізіңіз'
                                : 'Заполните полностью';
                          }
                          return null;
                        },
                      ),
                    ],
                    _label(k ? 'Қала' : 'Город'),
                    TextFormField(
                      controller: city,
                      readOnly: true,
                      enableInteractiveSelection: false,
                      style: _inputStyle,
                      decoration:
                          _decoration(
                            Icons.location_on_outlined,
                            k ? 'Қаланы таңдаңыз' : 'Выберите город',
                          ).copyWith(
                            suffixIcon: const Icon(
                              Icons.expand_more_rounded,
                              color: Color(0xff337465),
                            ),
                          ),
                      onTap: () async {
                        FocusManager.instance.primaryFocus?.unfocus();
                        final value = await pickCity(
                          key.currentContext!,
                          kk: k,
                          current: city.text,
                        );
                        if (mounted && value != null) city.text = value;
                      },
                      validator: (v) =>
                          cities.containsKey(v) || cities.containsValue(v)
                          ? null
                          : k
                          ? 'Қаланы таңдаңыз'
                          : 'Выберите город',
                    ),
                    _label(k ? 'Сынып' : 'Класс'),
                    DropdownButtonFormField<String>(
                      initialValue: grade,
                      isExpanded: true,
                      style: _inputStyle,
                      decoration: _decoration(
                        Icons.school_outlined,
                        k ? 'Сыныпты таңдаңыз' : 'Выберите класс',
                      ),
                      items: [
                        DropdownMenuItem(
                          value: '',
                          child: Text(k ? 'Көрсетпеу' : 'Не указывать'),
                        ),
                        for (var i = 1; i <= 11; i++)
                          DropdownMenuItem(
                            value: '$i',
                            child: Text(k ? '$i-сынып' : '$i класс'),
                          ),
                      ],
                      onChanged: (value) => grade = value ?? '',
                    ),
                    const SizedBox(height: 22),
                    FilledButton(
                      onPressed: save,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 54),
                        backgroundColor: const Color(0xff006b56),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(17),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Flexible(
                            child: Text(
                              k ? 'Жалғастыру' : 'Продолжить',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 11),
                          const Icon(Icons.arrow_forward_rounded, size: 20),
                        ],
                      ),
                    ),
                  ],
                  TextButton(
                    onPressed: () => c.supabase.isConfigured
                        ? c.supabase.signOut()
                        : widget.exit(),
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xff56697a),
                    ),
                    child: Text(
                      c.supabase.isConfigured
                          ? (k ? 'Шығу' : 'Выйти')
                          : (k ? 'Артқа' : 'Назад'),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

const _inputStyle = TextStyle(
  fontSize: 16,
  fontWeight: FontWeight.w600,
  color: Color(0xff172e3b),
);
Widget _label(String label) => Padding(
  padding: const EdgeInsets.fromLTRB(3, 14, 0, 7),
  child: Text(
    label,
    style: const TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w700,
      color: Color(0xff364e59),
    ),
  ),
);
InputDecoration _decoration(IconData icon, String hint) {
  OutlineInputBorder edge(Color color, [double thickness = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide(color: color, width: thickness),
      );
  return InputDecoration(
    counterText: '',
    hintText: hint,
    hintStyle: const TextStyle(
      fontSize: 14,
      color: Color(0xff647684),
      fontWeight: FontWeight.w400,
    ),
    prefixIcon: Icon(icon, size: 21, color: const Color(0xff277661)),
    filled: true,
    fillColor: const Color(0xfff4f8f7),
    contentPadding: const EdgeInsets.symmetric(vertical: 15, horizontal: 14),
    border: edge(const Color(0xffe0eae7)),
    enabledBorder: edge(const Color(0xffe0eae7)),
    focusedBorder: edge(const Color(0xff008468), 1.6),
    errorBorder: edge(const Color(0xffb43535)),
    focusedErrorBorder: edge(const Color(0xffb43535), 1.5),
  );
}

class _ProfileBanner extends StatelessWidget {
  const _ProfileBanner({required this.kk, required this.wide});
  final bool kk, wide;
  @override
  Widget build(BuildContext context) => SteppeLandscape(
    child: LayoutBuilder(
      builder: (context, b) {
        final size = wide
            ? b.maxWidth * .61
            : (b.maxWidth * .39).clamp(95.0, 133.0);
        return Stack(
          fit: StackFit.expand,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: wide ? Alignment.topCenter : Alignment.centerLeft,
                  end: wide ? Alignment.bottomCenter : Alignment.centerRight,
                  colors: const [
                    Color(0xff063e36),
                    Color(0xeb095244),
                    Color(0x10196652),
                  ],
                  stops: const [0, .42, 1],
                ),
              ),
            ),
            Positioned(
              bottom: wide ? 42 : 6,
              right: wide ? (b.maxWidth - size) / 2 : 5,
              child: BarysMascot(mood: BarysMood.greeting, size: size),
            ),
            Positioned(
              top: wide ? 34 : 19,
              left: wide ? 32 : 19,
              right: wide ? 32 : size + 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.terrain_rounded,
                          color: const Color(0xffd6fa93),
                          size: wide ? 32 : 23,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Qadam',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: wide ? 27 : 19,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -.7,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: wide ? 40 : 17),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: SizedBox(
                      width: wide ? 285 : 160,
                      child: Text(
                        kk ? 'Жеке деректер' : 'Личные данные',
                        style: TextStyle(
                          fontSize: wide ? 46 : 29,
                          height: 1.04,
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -.95,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    ),
  );
}
