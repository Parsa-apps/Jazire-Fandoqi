import 'package:flutter/material.dart';
import '../../core/monetization.dart';
import 'family_story_book.dart';

/// Route guard is also applied in main.dart. This screen independently refuses
/// to render or generate premium content without a verified entitlement.
class FamilyStoryMakerScreen extends StatefulWidget {
  const FamilyStoryMakerScreen({super.key});
  @override
  State<FamilyStoryMakerScreen> createState() => _FamilyStoryMakerScreenState();
}

class _FamilyStoryMakerScreenState extends State<FamilyStoryMakerScreen> {
  StoryHero _hero = StoryHero.fandoghi;
  StoryPlace _place = StoryPlace.forest;
  StoryMission _mission = StoryMission.kindness;
  FamilyStory? _story;
  int? _choice;
  bool _ready = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    Monetization.accessStatus.addListener(_accessChanged);
    _check();
  }

  Future<void> _check() async {
    try { await Monetization.hasFullVersion(); } catch (_) {}
    if (mounted) setState(() => _ready = true);
  }

  void _accessChanged() {
    if (!mounted) return;
    if (!Monetization.accessStatus.value.isVerified) {
      setState(() { _story = null; _choice = null; });
    } else {
      setState(() {});
    }
  }

  @override
  void dispose() {
    Monetization.accessStatus.removeListener(_accessChanged);
    super.dispose();
  }

  Future<void> _createStory() async {
    if (_busy) return;
    setState(() => _busy = true);
    bool allowed = false;
    try { allowed = await Monetization.hasFullVersion(); } catch (_) {}
    if (!mounted) return;
    if (allowed && Monetization.accessStatus.value.isVerified) {
      setState(() {
        _story = FamilyStoryBook.create(_hero, _place, _mission);
        _choice = null;
        _busy = false;
      });
    } else {
      setState(() { _story = null; _choice = null; _busy = false; });
    }
  }

  void _changeSelection(VoidCallback change) {
    if (!Monetization.accessStatus.value.isVerified) return;
    setState(() { change(); _story = null; _choice = null; });
  }

  @override
  Widget build(BuildContext context) {
    final allowed = Monetization.accessStatus.value.isVerified;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFFFF8E8),
        appBar: AppBar(
          title: const Text('قصه‌ساز خانوادگی'),
          backgroundColor: const Color(0xFF174E43),
          foregroundColor: Colors.white,
        ),
        body: SafeArea(
          child: !_ready
            ? const Center(child: CircularProgressIndicator())
            : !allowed
              ? const Center(child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text('🔒 این بخش ویژه خریداران نسخه کامل است. برای خرید یا بازیابی به قصه‌خانه برگردید.',
                    textAlign: TextAlign.center, style: TextStyle(fontSize: 18)),
                ))
              : ListView(
                  padding: const EdgeInsets.all(18),
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: const Color(0xFF174E43),
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: const Padding(
                        padding: EdgeInsets.all(20),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('🌰 قصه‌ات را بساز!', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900, color: Colors.white)),
                          SizedBox(height: 8),
                          Text('یک دوست، یک جای تازه و یک ماجرا انتخاب کن. با مامان یا بابا قصه‌تان را بخوانید.',
                            style: TextStyle(color: Colors.white, fontSize: 16, height: 1.6)),
                          Text('⭐ ویژه نسخه کامل • کاملاً آفلاین', style: TextStyle(color: Color(0xFFFFE6A3), fontWeight: FontWeight.bold)),
                        ]),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _choices('۱. قهرمان', StoryHero.values, _hero, (v) => '${v.emoji} ${v.label}', (v) => _changeSelection(() => _hero = v)),
                    _choices('۲. جای ماجرا', StoryPlace.values, _place, (v) => '${v.emoji} ${v.label}', (v) => _changeSelection(() => _place = v)),
                    _choices('۳. موضوع ماجرا', StoryMission.values, _mission, (v) => '${v.emoji} ${v.label}', (v) => _changeSelection(() => _mission = v)),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      key: const ValueKey('family_story_generate'),
                      style: FilledButton.styleFrom(backgroundColor: const Color(0xFF1F7257), minimumSize: const Size.fromHeight(54)),
                      onPressed: _busy ? null : _createStory,
                      icon: const Icon(Icons.auto_stories_rounded),
                      label: Text(_busy ? 'در حال بررسی…' : 'قصه من را بساز', style: const TextStyle(fontSize: 18)),
                    ),
                    if (_story != null) ..._storyWidgets(_story!),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _choices<T>(String title, List<T> values, T current, String Function(T) label, ValueChanged<T> choose) =>
      Card(
        color: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final v in values)
                ChoiceChip(label: Text(label(v)), selected: v == current,
                  onSelected: (_) => choose(v)),
            ]),
          ]),
        ),
      );

  List<Widget> _storyWidgets(FamilyStory story) => [
    const SizedBox(height: 20),
    Text(story.title, key: const ValueKey('family_story_title'),
      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
    for (var i = 0; i < story.pages.length; i++)
      Card(color: Colors.white, child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('بخش ${i + 1}', style: const TextStyle(color: Color(0xFF174E43), fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(story.pages[i], style: const TextStyle(fontSize: 19, height: 1.8)),
        ]),
      )),
    Card(color: const Color(0xFFEDF8E9), child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('🧩 ${story.question}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        const SizedBox(height: 8),
        for (var i = 0; i < story.options.length; i++)
          Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: OutlinedButton(
            onPressed: () {
              if (Monetization.accessStatus.value.isVerified) setState(() => _choice = i);
            },
            child: Text(story.options[i], textAlign: TextAlign.center),
          )),
        if (_choice != null)
          Text(_choice == story.correctIndex ? 'آفرین! خوب به قصه گوش دادی.' : 'یه بار دیگه فکر کن، می‌تونی!',
            style: const TextStyle(fontWeight: FontWeight.bold)),
      ]),
    )),
    Card(color: const Color(0xFFFFEAC5), child: Padding(
      padding: const EdgeInsets.all(16),
      child: Text('👨‍👩‍👧‍👦 وقت گفت‌وگوی خانوادگی\n${story.parentPrompt}', style: const TextStyle(fontSize: 17, height: 1.6)),
    )),
  ];
}
