import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:manga_kuru/data/provider/onboarding_provider.dart";
import "package:manga_kuru/data/provider/settings_provider.dart";
import "package:manga_kuru/model/publisher.dart";
import "package:manga_kuru/ui/pages/home_page.dart";

class _SourceTemplate {
  final String id;
  final String label;
  final String subtitle;
  final Publisher publisher;
  final bool recommended;
  const _SourceTemplate({
    required this.id,
    required this.label,
    required this.subtitle,
    required this.publisher,
    this.recommended = false,
  });
}

const _templates = [
  _SourceTemplate(
    id: "magapoke",
    label: "MAGAPOKE RSS",
    subtitle: "pocket.shonenmagazine.com",
    publisher: Publisher.magaPoke,
    recommended: true,
  ),
  _SourceTemplate(
    id: "jumpplus",
    label: "JUMP+ RSS",
    subtitle: "shonenjumpplus.com",
    publisher: Publisher.shonenJumpPlus,
    recommended: true,
  ),
  _SourceTemplate(
    id: "sunday",
    label: "SUNDAY WEBRY RSS",
    subtitle: "sunday-webry.com",
    publisher: Publisher.sundayWebry,
  ),
  _SourceTemplate(
    id: "comicdays",
    label: "COMIC DAYS RSS",
    subtitle: "comic-days.com",
    publisher: Publisher.comicDays,
  ),
  _SourceTemplate(
    id: "kurage",
    label: "KURAGE BUNCH RSS",
    subtitle: "kuragebunch.com",
    publisher: Publisher.kurageBunch,
  ),
  _SourceTemplate(
    id: "kadocomi",
    label: "KADOCOMI",
    subtitle: "comic-walker.com",
    publisher: Publisher.kadoComi,
  ),
];

class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});
  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  int _step = 0;
  final Set<Publisher> _selected = {};

  Future<void> _finish() async {
    // Save selected publishers
    final notifier = ref.read(settingsProvider.notifier);
    // First clear all
    for (final p in Publisher.values) {
      if (_selected.contains(p)) {
        if (!notifier.state.enabledPublishers.contains(p)) {
          await notifier.togglePublisher(p);
        }
      } else {
        if (notifier.state.enabledPublishers.contains(p)) {
          await notifier.togglePublisher(p);
        }
      }
    }
    // Mark onboarding complete
    await completeOnboarding();
    // Navigate to home
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomePage()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF141414),
      body: SafeArea(
        child: _step == 0
            ? _buildWelcome()
            : _step == 1
            ? _buildSelect()
            : _buildComplete(),
      ),
    );
  }

  Widget _buildWelcome() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.auto_stories, color: Color(0xFFE50914), size: 64),
          const SizedBox(height: 16),
          const Text(
            "MONITOR",
            style: TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.w800,
              letterSpacing: 4,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            "select sources to monitor",
            style: TextStyle(
              color: Colors.grey.shade500,
              fontSize: 12,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 40),
          _RedButton(label: "START", onTap: () => setState(() => _step = 1)),
        ],
      ),
    );
  }

  Widget _buildSelect() {
    return Column(
      children: [
        const SizedBox(height: 16),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          height: 2,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFFE50914),
                Color(0xFF8B0000),
                Colors.transparent,
              ],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          "SOURCES",
          style: TextStyle(
            color: Colors.grey.shade400,
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 4),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: _templates.map((t) => _buildTemplateTile(t)).toList(),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.grey.shade400,
                    side: BorderSide(color: Colors.grey.shade700),
                  ),
                  onPressed: () => _finish(),
                  child: const Text("SKIP", style: TextStyle(fontSize: 12)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _RedButton(
                  label: "DONE",
                  onTap: _selected.isEmpty
                      ? null
                      : () => setState(() => _step = 2),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTemplateTile(_SourceTemplate t) {
    final isSelected = _selected.contains(t.publisher);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: isSelected
            ? const Color(0xFFE50914).withValues(alpha: 0.1)
            : const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isSelected ? const Color(0xFFE50914) : Colors.transparent,
          width: 1,
        ),
      ),
      child: InkWell(
        onTap: () {
          setState(() {
            if (isSelected) {
              _selected.remove(t.publisher);
            } else {
              _selected.add(t.publisher);
            }
          });
        },
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Icon(
                isSelected ? Icons.check_circle : Icons.radio_button_unchecked,
                color: isSelected
                    ? const Color(0xFFE50914)
                    : Colors.grey.shade600,
                size: 22,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t.label,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      t.subtitle,
                      style: TextStyle(
                        color: Colors.grey.shade500,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
              if (t.recommended)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE50914),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    "REC",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 8,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildComplete() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.check_circle, color: Color(0xFFE50914), size: 64),
          const SizedBox(height: 16),
          Text(
            "${_selected.length} SOURCES",
            style: TextStyle(
              color: Colors.grey.shade400,
              fontSize: 13,
              fontWeight: FontWeight.w700,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 32),
          _RedButton(label: "START", onTap: () => _finish()),
        ],
      ),
    );
  }
}

class _RedButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  const _RedButton({required this.label, this.onTap});
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 200,
      height: 42,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFE50914),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        ),
        onPressed: onTap,
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            letterSpacing: 2,
          ),
        ),
      ),
    );
  }
}
