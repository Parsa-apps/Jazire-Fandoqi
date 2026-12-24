import 'package:flutter/material.dart';

import '../../../core/account/parent_account_api.dart';
import '../../../core/account/parent_cloud_backup.dart';
import 'parent_widgets.dart';

enum _Mode { login, signup, recover }

/// Deliberately inside the unlocked parent panel. Neither the child nor the
/// offline home is asked to register, and no account call runs on app startup.
class ParentAccountCard extends StatefulWidget {
  const ParentAccountCard({super.key, this.initiallyExpanded = false});
  final bool initiallyExpanded;

  @override
  State<ParentAccountCard> createState() => _ParentAccountCardState();
}

class _ParentAccountCardState extends State<ParentAccountCard> {
  final _api = ParentAccountApi();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _repeat = TextEditingController();
  bool _expanded = false;
  bool _busy = false;
  bool _obscure = true;
  bool _adultConsent = false;
  bool _failed = false;
  bool _waitingForEmail = false;
  String? _message;
  _Mode _mode = _Mode.login;

  @override
  void initState() {
    super.initState();
    _expanded = widget.initiallyExpanded;
    if (_expanded) WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _run(_api.restore);
    });
  }

  @override
  void dispose() {
    _api.close();
    _email.dispose();
    _password.dispose();
    _repeat.dispose();
    super.dispose();
  }

  void _report(String value, {bool failed = false}) {
    if (!mounted) return;
    setState(() {
      _message = value;
      _failed = failed;
    });
  }

  Future<void> _run(Future<void> Function() task) async {
    if (_busy || !mounted) return;
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      await task();
    } on ParentAccountError catch (error) {
      _report(error.message, failed: true);
    } catch (_) {
      _report('عملیات انجام نشد. اطلاعات و اتصال را بررسی کنید.', failed: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _changeMode(_Mode mode) {
    setState(() {
      _mode = mode;
      _waitingForEmail = false;
      _adultConsent = false;
      _message = null;
      _password.clear();
      _repeat.clear();
    });
  }

  bool _validEmail(String value) =>
      value.length <= 254 && RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value);

  Future<void> _submit() async {
    final email = _email.text.trim();
    final pw = _password.text;
    if (!_validEmail(email)) {
      _report('نشانی ایمیل معتبر والد را وارد کنید.', failed: true);
      return;
    }
    if (_mode != _Mode.recover && pw.isEmpty) {
      _report('رمز عبور را وارد کنید.', failed: true);
      return;
    }
    if (_mode == _Mode.signup && (pw.length < 12 || pw.length > 128 ||
        pw != _repeat.text || !_adultConsent)) {
      _report('رمز حداقل ۱۲ کاراکتر، تکرار آن و تأیید والد لازم است.', failed: true);
      return;
    }
    await _run(() async {
      switch (_mode) {
        case _Mode.login:
          await _api.signIn(email, pw);
          if (!mounted) return;
          _password.clear();
          _repeat.clear();
          _report('به حساب والدین خوش آمدید.');
          break;
        case _Mode.signup:
          await _api.signup(email, pw);
          if (!mounted) return;
          _password.clear();
          _repeat.clear();
          setState(() {
            _mode = _Mode.login;
            _waitingForEmail = true;
          });
          _report('ایمیل تأیید ارسال شد. لینک را باز کنید و سپس وارد حساب شوید.');
          break;
        case _Mode.recover:
          await _api.recover(email);
          if (!mounted) return;
          setState(() => _mode = _Mode.login);
          _report('اگر این ایمیل حساب داشته باشد، لینک بازیابی ارسال می‌شود. پس از تعیین رمز جدید وارد شوید.');
          break;
      }
    });
  }

  Future<bool> _confirm(String title, String detail, String action) async {
    if (!mounted) return false;
    return await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title), content: Text(detail),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false),
              child: const Text('انصراف')),
          FilledButton(onPressed: () => Navigator.pop(context, true),
              child: Text(action)),
        ],
      ),
    ) ?? false;
  }

  Future<String?> _secret({
    required String title, required String detail, bool backup = true,
    bool repeat = false,
  }) => showDialog<String>(
    context: context,
    builder: (_) => _SecretDialog(title: title, detail: detail,
        backup: backup, repeat: repeat),
  );

  Future<void> _backup() => _run(() async {
    final existing = await _api.readBackup();
    if (!mounted) return;
    if (existing != null && !await _confirm('جایگزینی پشتیبان',
        'پشتیبان قبلی با پیشرفت فعلی این دستگاه جایگزین می‌شود.', 'جایگزینی')) return;
    if (!mounted) return;
    final pass = await _secret(title: 'رمز پشتیبان',
        detail: 'یک عبارت حداقل ۱۲ کاراکتری مستقل از رمز حساب انتخاب کنید. این رمز فقط نزد شماست و بدون آن بازگردانی ممکن نیست.',
        repeat: true);
    if (pass == null || !mounted) return;
    final envelope = await ParentCloudBackup.encrypt(ParentCloudBackup.snapshot(), pass);
    if (!mounted) return;
    await _api.writeBackup(envelope);
    _report('پشتیبان رمزگذاری‌شده ذخیره شد.');
  });

  Future<void> _restore() => _run(() async {
    final backup = await _api.readBackup();
    if (!mounted) return;
    if (backup == null) {
      _report('هنوز پشتیبان آنلاینی برای این حساب وجود ندارد.');
      return;
    }
    if (!await _confirm('بازگردانی پیشرفت',
        'پروفایل‌ها و پیشرفت فعلی این گوشی با اطلاعات پشتیبان جایگزین می‌شود. خرید، پین و محدودیت‌های والدین تغییر نمی‌کنند.',
        'بازگردانی')) return;
    if (!mounted) return;
    final pass = await _secret(title: 'رمز پشتیبان',
        detail: 'عبارتی که هنگام ذخیره پشتیبان انتخاب کردید را وارد کنید.');
    if (pass == null || !mounted) return;
    final data = await ParentCloudBackup.decrypt(
        Map<String, dynamic>.from(backup['encrypted'] as Map), pass);
    if (!mounted) return;
    await ParentCloudBackup.restore(data);
    _report('پروفایل‌ها و پیشرفت بازگردانی شدند.');
  });

  Future<void> _deleteAccount() => _run(() async {
    if (!await _confirm('حذف دائمی حساب',
        'حساب والدین و پشتیبان آنلاین حذف می‌شوند. بازی‌ها، پیشرفت محلی و خرید فروشگاه دست‌نخورده باقی می‌مانند.',
        'حذف حساب')) return;
    if (!mounted) return;
    final password = await _secret(title: 'تأیید هویت والد',
        detail: 'رمز حساب را برای حذف دائمی وارد کنید.', backup: false);
    if (password == null || !mounted) return;
    await _api.deleteAccount(password);
    _report('حساب و پشتیبان آنلاین حذف شدند.');
  });

  @override
  Widget build(BuildContext context) => ParentCard(
    child: ExpansionTile(
      initiallyExpanded: widget.initiallyExpanded,
      tilePadding: EdgeInsets.zero,
      childrenPadding: const EdgeInsets.only(bottom: 8),
      title: const Text('حساب آنلاین والدین', style: TextStyle(fontWeight: FontWeight.w800)),
      subtitle: const Text('اختیاری • بازی‌ها بدون حساب هم در دسترس‌اند'),
      leading: const Icon(Icons.family_restroom_rounded),
      onExpansionChanged: (value) {
        setState(() => _expanded = value);
        if (value) _run(_api.restore);
        else {
          _password.clear();
          _repeat.clear();
        }
      },
      children: [
        if (_expanded) ...[
          if (_api.session != null) ...[
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('حساب فعال والدین'),
              subtitle: Text(_api.session!.email, textDirection: TextDirection.ltr),
              leading: const Icon(Icons.verified_user_rounded),
            ),
            const Text('پشتیبان‌گیری فقط با درخواست شما و رمزگذاری روی گوشی انجام می‌شود.'),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 8, children: [
              FilledButton.icon(onPressed: _busy ? null : _backup,
                  icon: const Icon(Icons.cloud_upload_rounded), label: const Text('ذخیره پیشرفت')),
              OutlinedButton.icon(onPressed: _busy ? null : _restore,
                  icon: const Icon(Icons.cloud_download_rounded), label: const Text('بازیابی پیشرفت')),
              OutlinedButton(onPressed: _busy ? null : () => _run(() async {
                if (await _confirm('حذف پشتیبان آنلاین',
                    'پشتیبان از سرور حذف می‌شود، اما اطلاعات گوشی تغییر نمی‌کند.', 'حذف پشتیبان')) {
                  await _api.deleteBackup();
                  _report('پشتیبان آنلاین حذف شد.');
                }
              }), child: const Text('حذف پشتیبان')),
            ]),
            const SizedBox(height: 8),
            OutlinedButton(onPressed: _busy ? null : () => _run(() async {
              await _api.logout();
              _report('از حساب خارج شدید.');
            }), child: const Text('خروج از حساب')),
            TextButton(onPressed: _busy ? null : _deleteAccount,
                child: const Text('حذف حساب کاربری')),
          ] else ...[
            Wrap(spacing: 8, children: [
              for (final item in [
                (_Mode.login, 'ورود'),
                (_Mode.signup, 'ساخت حساب'),
                (_Mode.recover, 'بازیابی رمز'),
              ]) ChoiceChip(label: Text(item.$2), selected: _mode == item.$1,
                  onSelected: _busy ? null : (_) => _changeMode(item.$1)),
            ]),
            const SizedBox(height: 10),
            TextField(controller: _email, enabled: !_busy,
                keyboardType: TextInputType.emailAddress, maxLength: 254,
                textDirection: TextDirection.ltr,
                autofillHints: const [AutofillHints.email],
                decoration: const InputDecoration(labelText: 'ایمیل والد')),
            if (_mode != _Mode.recover) ...[
              const SizedBox(height: 8),
              TextField(controller: _password, enabled: !_busy,
                obscureText: _obscure, textDirection: TextDirection.ltr, maxLength: 128,
                autofillHints: [_mode == _Mode.signup ? AutofillHints.newPassword : AutofillHints.password],
                decoration: InputDecoration(labelText: 'رمز عبور', counterText: '',
                  suffixIcon: IconButton(
                    tooltip: _obscure ? 'نمایش رمز' : 'پنهان کردن رمز',
                    onPressed: () => setState(() => _obscure = !_obscure),
                    icon: Icon(_obscure ? Icons.visibility_rounded : Icons.visibility_off_rounded),
                  ))),
            ],
            if (_mode == _Mode.signup) ...[
              TextField(controller: _repeat, enabled: !_busy,
                obscureText: _obscure, textDirection: TextDirection.ltr, maxLength: 128,
                decoration: const InputDecoration(labelText: 'تکرار رمز')),
              CheckboxListTile(
                value: _adultConsent,
                contentPadding: EdgeInsets.zero,
                onChanged: _busy ? null : (v) => setState(() => _adultConsent = v ?? false),
                title: const Text('من والد یا سرپرست هستم و سیاست حریم خصوصی را می‌پذیرم.'),
              ),
              TextButton(onPressed: _busy ? null : () => Navigator.pushNamed(context, '/privacy'),
                  child: const Text('مشاهده سیاست حریم خصوصی')),
            ],
            const SizedBox(height: 12),
            SizedBox(width: double.infinity, child: FilledButton(
              onPressed: _busy ? null : _submit,
              child: Text(switch (_mode) {
                _Mode.login => 'ورود به حساب',
                _Mode.signup => 'ساخت حساب و ارسال ایمیل تأیید',
                _Mode.recover => 'ارسال لینک بازیابی',
              }),
            )),
            if (_waitingForEmail) TextButton(
              onPressed: _busy ? null : () => _run(() async {
                if (!_validEmail(_email.text.trim())) {
                  _report('ایمیل والد را وارد کنید.', failed: true);
                  return;
                }
                await _api.resend(_email.text.trim());
                _report('درخواست ارسال دوباره ثبت شد. ایمیل را بررسی کنید.');
              }), child: const Text('ارسال دوباره ایمیل تأیید')),
          ],
          if (_busy) const LinearProgressIndicator(),
          if (_message != null) Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(_message!,
              style: TextStyle(color: _failed ? Theme.of(context).colorScheme.error : const Color(0xFF087A63)),
            ),
          ),
        ],
      ],
    ),
  );
}


/// Owns its controllers for the lifetime of the dialog, including dismissal
/// animation, rather than disposing them while the route is still visible.
class _SecretDialog extends StatefulWidget {
  const _SecretDialog({required this.title, required this.detail,
    required this.backup, required this.repeat});
  final String title;
  final String detail;
  final bool backup;
  final bool repeat;

  @override
  State<_SecretDialog> createState() => _SecretDialogState();
}

class _SecretDialogState extends State<_SecretDialog> {
  final _first = TextEditingController();
  final _second = TextEditingController();
  final _form = GlobalKey<FormState>();

  @override
  void dispose() {
    _first.dispose();
    _second.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.title),
    content: SingleChildScrollView(child: Form(key: _form, child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(widget.detail),
        const SizedBox(height: 12),
        TextFormField(controller: _first, obscureText: true,
          textDirection: TextDirection.ltr, maxLength: 128,
          decoration: const InputDecoration(labelText: 'رمز'),
          validator: (v) => v == null || v.isEmpty ||
              (widget.backup && !ParentCloudBackup.validPassphrase(v))
              ? 'رمز معتبر وارد کنید.' : null),
        if (widget.repeat) TextFormField(controller: _second, obscureText: true,
          textDirection: TextDirection.ltr, maxLength: 128,
          decoration: const InputDecoration(labelText: 'تکرار رمز'),
          validator: (v) => v == _first.text ? null : 'رمزها یکسان نیستند.'),
      ],
    ))),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context),
          child: const Text('انصراف')),
      FilledButton(onPressed: () {
        if (_form.currentState!.validate()) Navigator.pop(context, _first.text);
      }, child: const Text('ادامه')),
    ],
  );
}
