import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../auth/login_page.dart';
import '../auth/register_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _topKey = GlobalKey();
  final _howItWorksKey = GlobalKey();
  final _benefitsKey = GlobalKey();

  Future<void> _openLogin() async {
    await Navigator.of(context)
        .push<void>(MaterialPageRoute<void>(builder: (_) => const LoginPage()));
  }

  Future<void> _openRegistration() async {
    await Navigator.of(
      context,
    ).push<void>(MaterialPageRoute<void>(builder: (_) => const RegisterPage()));
  }

  Future<void> _scrollTo(GlobalKey key) async {
    final targetContext = key.currentContext;
    if (targetContext == null) return;

    await Scrollable.ensureVisible(
      targetContext,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeInOut,
      alignment: 0.04,
    );
  }

  void _onMenuSelected(String value) {
    switch (value) {
      case 'how':
        unawaited(_scrollTo(_howItWorksKey));
      case 'benefits':
        unawaited(_scrollTo(_benefitsKey));
      case 'login':
        unawaited(_openLogin());
      case 'join':
        unawaited(_openRegistration());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FC),
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.white, Color(0xFFF2F7FF)],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              children: [
                KeyedSubtree(key: _topKey, child: _buildNavigation()),
                _buildHero(),
                _buildValueStrip(),
                KeyedSubtree(key: _howItWorksKey, child: _buildHowItWorks()),
                KeyedSubtree(key: _benefitsKey, child: _buildBenefits()),
                _buildClosingCallToAction(),
                _buildFooter(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavigation() {
    return _content(
      LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 760;
          return SizedBox(
            height: 76,
            child: Row(
              children: [
                _BrandButton(onPressed: () => unawaited(_scrollTo(_topKey))),
                const Spacer(),
                if (isWide) ...[
                  TextButton(
                    onPressed: () => unawaited(_scrollTo(_howItWorksKey)),
                    child: const Text('How it works'),
                  ),
                  TextButton(
                    onPressed: () => unawaited(_scrollTo(_benefitsKey)),
                    child: const Text('What you can get help with'),
                  ),
                  const SizedBox(width: 12),
                  OutlinedButton(
                    onPressed: () => unawaited(_openLogin()),
                    child: const Text('Sign in'),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton(
                    onPressed: () => unawaited(_openRegistration()),
                    child: const Text('Join Day1Connect'),
                  ),
                ] else
                  PopupMenuButton<String>(
                    tooltip: 'Open navigation menu',
                    onSelected: _onMenuSelected,
                    itemBuilder: (context) => const [
                      PopupMenuItem(value: 'how', child: Text('How it works')),
                      PopupMenuItem(
                        value: 'benefits',
                        child: Text('What you can get help with'),
                      ),
                      PopupMenuItem(value: 'login', child: Text('Sign in')),
                      PopupMenuItem(
                        value: 'join',
                        child: Text('Join Day1Connect'),
                      ),
                    ],
                    child: const Padding(
                      padding: EdgeInsets.all(12),
                      child: Icon(Icons.menu_rounded),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
      horizontalPadding: 28,
      verticalPadding: 8,
    );
  }

  Widget _buildHero() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF2FF),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: const Color(0xFFDCE8FB)),
      ),
      child: _content(
        LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 760;
            final intro = _buildHeroIntro(isCompact: !isWide);
            final preview = const _MentorshipPreview();

            if (!isWide) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [intro, const SizedBox(height: 36), preview],
              );
            }

            return Row(
              children: [
                Expanded(flex: 6, child: intro),
                const SizedBox(width: 48),
                const Expanded(flex: 5, child: _MentorshipPreview()),
              ],
            );
          },
        ),
        horizontalPadding: 44,
        verticalPadding: 52,
      ),
    );
  }

  Widget _buildHeroIntro({required bool isCompact}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(30),
          ),
          child: const Text(
            'MENTORSHIP FOR YOUR NEXT CHALLENGE',
            style: TextStyle(
              color: AppColors.primaryDark,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
            ),
          ),
        ),
        const SizedBox(height: 22),
        Text.rich(
          TextSpan(
            children: [
              const TextSpan(text: 'Start strong.\n'),
              TextSpan(
                text: 'Grow with a guide.',
                style: TextStyle(color: AppColors.primary),
              ),
            ],
          ),
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: isCompact ? 42 : 56,
            fontWeight: FontWeight.w800,
            height: 1.06,
            letterSpacing: -1.6,
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'Get practical, one-to-one guidance from professionals who understand the challenges of building a career.',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 17,
            height: 1.6,
          ),
        ),
        const SizedBox(height: 28),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            ElevatedButton.icon(
              onPressed: () => unawaited(_openLogin()),
              icon: const Icon(Icons.search_rounded),
              label: const Text('Find your mentor'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 17,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            OutlinedButton.icon(
              onPressed: () => unawaited(_openRegistration()),
              icon: const Icon(Icons.volunteer_activism_outlined),
              label: const Text('Become a mentor'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.textPrimary,
                side: const BorderSide(color: Color(0xFFCBD5E1)),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 17,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        TextButton.icon(
          onPressed: () => unawaited(_scrollTo(_howItWorksKey)),
          style: TextButton.styleFrom(
            foregroundColor: AppColors.primaryDark,
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          ),
          icon: const Icon(Icons.arrow_downward_rounded, size: 18),
          label: const Text('See how Day1Connect works'),
        ),
      ],
    );
  }

  Widget _buildValueStrip() {
    return _content(
      const Wrap(
        alignment: WrapAlignment.center,
        spacing: 30,
        runSpacing: 18,
        children: [
          _ValueItem(
            icon: Icons.handshake_outlined,
            label: 'Human, one-to-one guidance',
          ),
          _ValueItem(
            icon: Icons.work_outline_rounded,
            label: 'Built around real work',
          ),
          _ValueItem(
            icon: Icons.trending_up_rounded,
            label: 'Progress at your pace',
          ),
        ],
      ),
      verticalPadding: 24,
    );
  }

  Widget _buildHowItWorks() {
    return Container(
      width: double.infinity,
      color: Colors.white,
      child: _content(
        LayoutBuilder(
          builder: (context, constraints) {
            final cardWidth = constraints.maxWidth < 560
                ? constraints.maxWidth
                : 320.0;
            return Column(
              children: [
                const _SectionHeading(
                  eyebrow: 'A CLEARER WAY FORWARD',
                  title: 'Good guidance starts with a conversation.',
                  description: 'A simple path from the question on your mind to a practical next step.',
                ),
                const SizedBox(height: 38),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 20,
                  runSpacing: 20,
                  children: [
                    _StepCard(
                      width: cardWidth,
                      number: '01',
                      icon: Icons.edit_note_rounded,
                      title: 'Share your challenge',
                      description: 'Tell us what you are working through and what kind of guidance would help.',
                    ),
                    _StepCard(
                      width: cardWidth,
                      number: '02',
                      icon: Icons.people_alt_outlined,
                      title: 'Connect with a mentor',
                      description: 'Find an experienced professional who can offer a useful perspective.',
                    ),
                    _StepCard(
                      width: cardWidth,
                      number: '03',
                      icon: Icons.emoji_events_outlined,
                      title: 'Move forward with confidence',
                      description: 'Turn the conversation into clear actions for your work and career.',
                    ),
                  ],
                ),
              ],
            );
          },
        ),
        verticalPadding: 76,
      ),
    );
  }

  Widget _buildBenefits() {
    return _content(
      LayoutBuilder(
        builder: (context, constraints) {
          final cardWidth = constraints.maxWidth < 560
              ? constraints.maxWidth
              : 320.0;
          return Column(
            children: [
              const _SectionHeading(
                eyebrow: 'SUPPORT THAT MEETS YOU WHERE YOU ARE',
                title: 'Bring the questions that matter to you.',
                description: 'Day1Connect is a place to get thoughtful support for the moments that shape your professional life.',
              ),
              const SizedBox(height: 38),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 20,
                runSpacing: 20,
                children: [
                  _BenefitCard(
                    width: cardWidth,
                    icon: Icons.lightbulb_outline_rounded,
                    title: 'Workplace questions',
                    description: 'Talk through a tough conversation, a new responsibility, or an unfamiliar challenge.',
                  ),
                  _BenefitCard(
                    width: cardWidth,
                    icon: Icons.route_outlined,
                    title: 'Career direction',
                    description: 'Explore your next steps with someone who has navigated professional growth.',
                  ),
                  _BenefitCard(
                    width: cardWidth,
                    icon: Icons.volunteer_activism_outlined,
                    title: 'Meaningful mentorship',
                    description: 'Share what you know and help another professional feel less alone at work.',
                  ),
                ],
              ),
            ],
          );
        },
      ),
      verticalPadding: 76,
    );
  }

  Widget _buildClosingCallToAction() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 40),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1D4ED8), Color(0xFF6D4AFF)],
        ),
        borderRadius: BorderRadius.circular(28),
      ),
      child: _content(
        LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 720;
            final copy = const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Your next step does not have to be a solo one.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                ),
                SizedBox(height: 12),
                Text(
                  'Start a conversation, find perspective, and keep growing.',
                  style: TextStyle(
                    color: Color(0xFFE0E7FF),
                    fontSize: 16,
                    height: 1.5,
                  ),
                ),
              ],
            );
            final actions = Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                ElevatedButton(
                  onPressed: () => unawaited(_openLogin()),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.primaryDark,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 16,
                    ),
                  ),
                  child: const Text('Find your mentor'),
                ),
                OutlinedButton(
                  onPressed: () => unawaited(_openRegistration()),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white70),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 16,
                    ),
                  ),
                  child: const Text('Join as a mentor'),
                ),
              ],
            );

            if (!isWide) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [copy, const SizedBox(height: 24), actions],
              );
            }
            return Row(
              children: [
                Expanded(child: copy),
                const SizedBox(width: 32),
                actions,
              ],
            );
          },
        ),
        horizontalPadding: 36,
        verticalPadding: 42,
      ),
    );
  }

  Widget _buildFooter() {
    return Container(
      width: double.infinity,
      color: const Color(0xFF0F172A),
      child: _content(
        LayoutBuilder(
          builder: (context, constraints) {
            final links = Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                TextButton(
                  onPressed: () => unawaited(_openLogin()),
                  style: TextButton.styleFrom(foregroundColor: Colors.white),
                  child: const Text('Sign in'),
                ),
                TextButton(
                  onPressed: () => unawaited(_openRegistration()),
                  style: TextButton.styleFrom(foregroundColor: Colors.white),
                  child: const Text('Create an account'),
                ),
                TextButton(
                  onPressed: () => unawaited(_scrollTo(_topKey)),
                  style: TextButton.styleFrom(foregroundColor: Colors.white),
                  child: const Text('Back to top'),
                ),
              ],
            );

            if (constraints.maxWidth < 900) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _FooterBrand(),
                  const SizedBox(height: 18),
                  links,
                  const SizedBox(height: 16),
                  const Text(
                    '© Day1Connect',
                    style: TextStyle(color: Color(0xFFCBD5E1)),
                  ),
                ],
              );
            }
            return Row(
              children: [
                const Expanded(child: _FooterBrand()),
                links,
                const SizedBox(width: 16),
                const Text(
                  '© Day1Connect',
                  style: TextStyle(color: Color(0xFFCBD5E1)),
                ),
              ],
            );
          },
        ),
        horizontalPadding: 28,
        verticalPadding: 28,
      ),
    );
  }

  Widget _content(
    Widget child, {
    double horizontalPadding = 28,
    double verticalPadding = 36,
  }) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1200),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: horizontalPadding,
            vertical: verticalPadding,
          ),
          child: child,
        ),
      ),
    );
  }
}

class _BrandButton extends StatelessWidget {
  const _BrandButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: AppColors.textPrimary,
        padding: EdgeInsets.zero,
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.all(Radius.circular(12)),
            ),
            child: SizedBox(
              width: 40,
              height: 40,
              child: Icon(Icons.forum_rounded, color: Colors.white, size: 22),
            ),
          ),
          SizedBox(width: 10),
          Text(
            'Day1Connect',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _MentorshipPreview extends StatelessWidget {
  const _MentorshipPreview();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        boxShadow: const [
          BoxShadow(
            color: Color(0x140F172A),
            blurRadius: 32,
            offset: Offset(0, 16),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF2FF),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(
                  Icons.auto_awesome_rounded,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Your growth, in focus',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'A little guidance goes a long way',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFFF7F9FC),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'A practical next step',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Bring a real question. Leave with perspective you can put to work.',
                  style: TextStyle(color: AppColors.textSecondary, height: 1.5),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const _PreviewStep(
            icon: Icons.chat_bubble_outline_rounded,
            text: 'Talk through what is on your mind',
          ),
          const SizedBox(height: 14),
          const _PreviewStep(
            icon: Icons.lightbulb_outline_rounded,
            text: 'Explore a fresh perspective',
          ),
          const SizedBox(height: 14),
          const _PreviewStep(
            icon: Icons.check_circle_outline_rounded,
            text: 'Choose a next step that fits you',
          ),
        ],
      ),
    );
  }
}

class _PreviewStep extends StatelessWidget {
  const _PreviewStep({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.primary),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
          ),
        ),
      ],
    );
  }
}

class _ValueItem extends StatelessWidget {
  const _ValueItem({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: AppColors.primary, size: 21),
        const SizedBox(width: 9),
        Flexible(
          child: Text(
            label,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({
    required this.eyebrow,
    required this.title,
    required this.description,
  });

  final String eyebrow;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          eyebrow,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.primary,
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 12),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 34,
              fontWeight: FontWeight.w800,
              height: 1.2,
              letterSpacing: -0.8,
            ),
          ),
        ),
        const SizedBox(height: 12),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 660),
          child: Text(
            description,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 16,
              height: 1.6,
            ),
          ),
        ),
      ],
    );
  }
}

class _StepCard extends StatelessWidget {
  const _StepCard({
    required this.width,
    required this.number,
    required this.icon,
    required this.title,
    required this.description,
  });

  final double width;
  final String number;
  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, color: AppColors.primary, size: 28),
                Text(
                  number,
                  style: const TextStyle(
                    color: Color(0xFF94A3B8),
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              title,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 19,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              description,
              style: const TextStyle(
                color: AppColors.textSecondary,
                height: 1.55,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BenefitCard extends StatelessWidget {
  const _BenefitCard({
    required this.width,
    required this.icon,
    required this.title,
    required this.description,
  });

  final double width;
  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0C0F172A),
              blurRadius: 24,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0xFFEAF2FF),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(icon, color: AppColors.primary),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 19,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              description,
              style: const TextStyle(
                color: AppColors.textSecondary,
                height: 1.55,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FooterBrand extends StatelessWidget {
  const _FooterBrand();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Day1Connect',
          style: TextStyle(
            color: Colors.white,
            fontSize: 19,
            fontWeight: FontWeight.w800,
          ),
        ),
        SizedBox(height: 6),
        Text('Never start alone.', style: TextStyle(color: Color(0xFFCBD5E1))),
      ],
    );
  }
}
