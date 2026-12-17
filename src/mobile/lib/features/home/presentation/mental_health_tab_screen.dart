import 'package:flutter/material.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/app/theme/design_tokens.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/widgets/app_design_system_components.dart';
import 'package:healthdastaan/core/widgets/clinical_vitality_components.dart';
import 'package:healthdastaan/features/home/presentation/home_shell_screen.dart';

/// Mental Health & Affective Wellness Portal with PHQ-9 Depression and GAD-7 Anxiety Screenings.
/// Features a calm, step-by-step HCI questionnaire flow with instant score interpretation and crisis support.
class MentalHealthTabScreen extends StatefulWidget {
  const MentalHealthTabScreen({super.key});

  @override
  State<MentalHealthTabScreen> createState() => _MentalHealthTabScreenState();
}

class _MentalHealthTabScreenState extends State<MentalHealthTabScreen> {
  int _activeView = 0; // 0: Overview & Wellness Index, 1: PHQ-9, 2: GAD-7

  // Questionnaire state
  bool _isAssessmentActive = false;
  int _currentQuestionIndex = 0;
  List<int?> _userAnswers = [];
  bool _isCompleted = false;

  // Standard PHQ-9 Clinical Questions
  List<String> get _phq9Questions => [
    context.l10n.assessmentPhq1,
    context.l10n.assessmentPhq2,
    context.l10n.assessmentPhq3,
    context.l10n.assessmentPhq4,
    context.l10n.assessmentPhq5,
    context.l10n.assessmentPhq6,
    context.l10n.assessmentPhq7,
    context.l10n.assessmentPhq8,
    context.l10n.assessmentPhq9,
  ];

  // Standard GAD-7 Clinical Questions
  List<String> get _gad7Questions => [
    context.l10n.assessmentGad1,
    context.l10n.assessmentGad2,
    context.l10n.assessmentGad3,
    context.l10n.assessmentGad4,
    context.l10n.assessmentGad5,
    context.l10n.assessmentGad6,
    context.l10n.assessmentGad7,
  ];

  List<String> get _answerOptions => [
    context.l10n.assessmentFrequency1,
    context.l10n.assessmentFrequency2,
    context.l10n.assessmentFrequency3,
    context.l10n.assessmentFrequency4,
  ];

  List<String> get _currentQuestions =>
      _activeView == 1 ? _phq9Questions : _gad7Questions;

  void _startAssessment(int surveyType) {
    setState(() {
      _activeView = surveyType; // 1: PHQ-9, 2: GAD-7
      _isAssessmentActive = true;
      _currentQuestionIndex = 0;
      _isCompleted = false;
      _userAnswers = List<int?>.filled(_currentQuestions.length, null);
    });
  }

  void _resetAssessment() {
    setState(() {
      _isAssessmentActive = false;
      _currentQuestionIndex = 0;
      _isCompleted = false;
      _activeView = 0;
    });
  }

  int get _totalScore {
    return _userAnswers.fold(0, (sum, val) => sum + (val ?? 0));
  }

  String get _scoreSeverityLabel {
    final score = _totalScore;
    if (_activeView == 1) {
      // PHQ-9 Scoring
      if (score <= 4) return context.l10n.mobileMinimalDepression04;
      if (score <= 9) return context.l10n.mobileMildDepression59;
      if (score <= 14) return context.l10n.mobileModerateDepression1014;
      if (score <= 19) return context.l10n.mobileModeratelySevereDepression1519;
      return context.l10n.mobileSevereDepression2027;
    } else {
      // GAD-7 Scoring
      if (score <= 4) return context.l10n.mobileMinimalAnxiety04;
      if (score <= 9) return context.l10n.mobileMildAnxiety59;
      if (score <= 14) return context.l10n.mobileModerateAnxiety1014;
      return context.l10n.mobileSevereAnxiety1521;
    }
  }

  ClinicalChipType get _severityChipType {
    final score = _totalScore;
    if (score <= 4) return ClinicalChipType.normal;
    if (score <= 9) return ClinicalChipType.review;
    return ClinicalChipType.urgent;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final vitality = context.vitality;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: l10n.openNavigationMenu,
          icon: const Icon(Icons.menu_rounded),
          onPressed: () =>
              HomeShellScreen.scaffoldKey.currentState?.openDrawer(),
        ),
        title: Text(l10n.tabMentalHealth),
      ),
      body: ListView(
        padding: const EdgeInsets.all(DesignTokens.space20),
        children: [
          // Always Visible Crisis Support Helpline Banner
          AppCard(
            telemetryState: ClinicalTelemetryState.monitoring,
            child: Row(
              children: [
                Icon(
                  Icons.phone_in_talk_rounded,
                  color: vitality.brandPrimary,
                  size: 24,
                ),
                const SizedBox(width: DesignTokens.space12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.l10n.mentalCrisisLine,
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        context.l10n.mentalCrisisAdvice,
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.outline,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: DesignTokens.space16),

          Semantics(liveRegion: true, child: Text(l10n.assessmentNotSaved)),
          const SizedBox(height: DesignTokens.space8),

          // Overview View (When not in questionnaire mode)
          if (!_isAssessmentActive) ...[
            AppCard(
              telemetryState: ClinicalTelemetryState.cleared,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(DesignTokens.space8),
                        decoration: BoxDecoration(
                          color: colorScheme.surfaceContainer,
                          borderRadius: BorderRadius.circular(
                            DesignTokens.radiusMedium,
                          ),
                        ),
                        child: Icon(
                          Icons.psychology_rounded,
                          color: vitality.brandCyan,
                          size: 28,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: DesignTokens.space16),
                  Text(
                    context.l10n.mentalScreeningsTitle,
                    style: textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    context.l10n.mentalScreeningsDescription,
                    style: textTheme.bodyMedium?.copyWith(
                      color: colorScheme.outline,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: DesignTokens.space16),

            AppEmptyState(
              title: l10n.plannedUnavailable,
              description: l10n.mentalHealthPersistence,
              icon: Icons.event_note_outlined,
            ),
            const SizedBox(height: DesignTokens.space24),

            // Assessment Cards
            AppSectionHeader(
              title: context.l10n.mentalAssessmentTools,
              subtitle: context.l10n.mentalAssessmentSubtitle,
            ),

            // PHQ-9 Card
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        context.l10n.mentalPhqTitle,
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      AppStatusBadge(label: context.l10n.mentalPhqLength),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    context.l10n.mentalPhqDescription,
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.outline,
                    ),
                  ),
                  const SizedBox(height: 14),
                  AppPrimaryButton(
                    onPressed: () => _startAssessment(1),
                    label: context.l10n.mentalPhqStart,
                    icon: Icons.play_arrow_rounded,
                    height: 44,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // GAD-7 Card
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        context.l10n.mentalGadTitle,
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      AppStatusBadge(label: context.l10n.mentalGadLength),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    context.l10n.mentalGadDescription,
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.outline,
                    ),
                  ),
                  const SizedBox(height: 14),
                  AppSecondaryButton(
                    onPressed: () => _startAssessment(2),
                    label: context.l10n.mentalGadStart,
                    icon: Icons.play_arrow_rounded,
                    height: 44,
                  ),
                ],
              ),
            ),
          ],

          // Active Questionnaire Step Wizard
          if (_isAssessmentActive && !_isCompleted) ...[
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _activeView == 1
                            ? context.l10n.mentalPhqAssessment
                            : context.l10n.mentalGadAssessment,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: _resetAssessment,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),

                  // Progress Bar
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(
                            DesignTokens.radiusSmall,
                          ),
                          child: LinearProgressIndicator(
                            value:
                                (_currentQuestionIndex + 1) /
                                _currentQuestions.length,
                            minHeight: 6,
                            backgroundColor: colorScheme.surfaceContainerHigh,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              vitality.brandCyan,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: DesignTokens.space12),
                      Text(
                        '${_currentQuestionIndex + 1}/${_currentQuestions.length}',
                        style: textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: DesignTokens.space20),

                  Text(
                    context.l10n.mentalFrequencyPrompt,
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.outline,
                    ),
                  ),
                  const SizedBox(height: DesignTokens.space8),

                  // Question Text
                  Text(
                    _currentQuestions[_currentQuestionIndex],
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: DesignTokens.space20),

                  // Answer Options
                  Column(
                    children: List.generate(4, (index) {
                      final isSelected =
                          _userAnswers[_currentQuestionIndex] == index;
                      return Padding(
                        padding: const EdgeInsets.only(
                          bottom: DesignTokens.space8,
                        ),
                        child: InkWell(
                          onTap: () {
                            setState(() {
                              _userAnswers[_currentQuestionIndex] = index;
                            });
                          },
                          borderRadius: BorderRadius.circular(
                            DesignTokens.radiusMedium,
                          ),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: DesignTokens.space16,
                              vertical: DesignTokens.space12,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? vitality.brandPrimary.withValues(
                                      alpha: 0.12,
                                    )
                                  : colorScheme.surfaceContainerLowest,
                              borderRadius: BorderRadius.circular(
                                DesignTokens.radiusMedium,
                              ),
                              border: Border.all(
                                color: isSelected
                                    ? vitality.brandPrimary
                                    : colorScheme.outline.withValues(
                                        alpha: 0.3,
                                      ),
                                width: isSelected ? 2 : 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  isSelected
                                      ? Icons.radio_button_checked_rounded
                                      : Icons.radio_button_off_rounded,
                                  color: isSelected
                                      ? vitality.brandPrimary
                                      : colorScheme.outline,
                                  size: 20,
                                ),
                                const SizedBox(width: DesignTokens.space12),
                                Expanded(
                                  child: Text(
                                    _answerOptions[index],
                                    style: textTheme.bodyMedium?.copyWith(
                                      fontWeight: isSelected
                                          ? FontWeight.w700
                                          : FontWeight.w400,
                                      color: isSelected
                                          ? vitality.brandPrimary
                                          : colorScheme.onSurface,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: DesignTokens.space20),

                  // Navigation Controls
                  Row(
                    children: [
                      if (_currentQuestionIndex > 0)
                        OutlinedButton(
                          onPressed: () =>
                              setState(() => _currentQuestionIndex--),
                          child: Text(context.l10n.mentalBack),
                        ),
                      const Spacer(),
                      ElevatedButton(
                        onPressed: _userAnswers[_currentQuestionIndex] == null
                            ? null
                            : () {
                                if (_currentQuestionIndex <
                                    _currentQuestions.length - 1) {
                                  setState(() => _currentQuestionIndex++);
                                } else {
                                  setState(() => _isCompleted = true);
                                }
                              },
                        child: Text(
                          _currentQuestionIndex == _currentQuestions.length - 1
                              ? context.l10n.mentalComplete
                              : context.l10n.mentalContinue,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],

          // Results View
          if (_isAssessmentActive && _isCompleted) ...[
            AppCard(
              telemetryState: ClinicalTelemetryState.cleared,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _activeView == 1
                            ? context.l10n.mentalPhqResults
                            : context.l10n.mentalGadResults,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      AppStatusBadge(
                        label: context.l10n.mentalTotalScore(_totalScore),
                        type: _severityChipType,
                      ),
                    ],
                  ),
                  const SizedBox(height: DesignTokens.space12),
                  Container(
                    padding: const EdgeInsets.all(DesignTokens.space12),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(
                        DesignTokens.radiusMedium,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.l10n.mentalClinicalClassification,
                          style: textTheme.labelSmall?.copyWith(
                            color: colorScheme.outline,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _scoreSeverityLabel,
                          style: textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: vitality.brandPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: DesignTokens.space16),
                  Text(
                    context.l10n.mentalEducationalNote,
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.outline,
                    ),
                  ),
                  const SizedBox(height: DesignTokens.space20),
                  Row(
                    children: [
                      OutlinedButton(
                        onPressed: _resetAssessment,
                        child: Text(context.l10n.mentalReturn),
                      ),
                      const SizedBox(width: DesignTokens.space12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            _startAssessment(_activeView);
                          },
                          child: Text(
                            context.l10n.mentalRetake,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
