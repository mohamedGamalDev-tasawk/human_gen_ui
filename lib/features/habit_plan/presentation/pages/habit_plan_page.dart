import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../../../features/auth/presentation/bloc/auth_state.dart';
import '../../../../l10n/app_localizations.dart';

import '../../../../shared/widgets/error_retry_view.dart';
import '../bloc/habit_plan_bloc.dart';
import '../bloc/habit_plan_event.dart';
import '../bloc/habit_plan_state.dart';
import '../widgets/habit_plan_card_widget.dart';
import '../widgets/habit_plan_edit_sheet.dart';
import '../../domain/entities/habit_plan_proposal.dart';

/// The screen where the user reviews their AI-generated habit plan.
class HabitPlanPage extends StatefulWidget {
  const HabitPlanPage({super.key});

  @override
  State<HabitPlanPage> createState() => _HabitPlanPageState();
}

class _HabitPlanPageState extends State<HabitPlanPage> {
  @override
  void initState() {
    super.initState();
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      context.read<HabitPlanBloc>().add(HabitPlanGenerationStarted(authState.user.uid));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.habitPlanTitle),
        centerTitle: true,
      ),
      body: BlocConsumer<HabitPlanBloc, HabitPlanState>(
        listener: (context, state) {
          if (state is HabitPlanNavigateToHome) {
            // Router will handle redirection via refreshListenable
          }
        },
        builder: (context, state) {
          if (state is HabitPlanInitial || state is HabitPlanGenerating) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(l10n.habitPlanGenerating),
                ],
              ),
            );
          }

          if (state is HabitPlanError) {
            return ErrorRetryView(
              message: state.message,
              onRetry: () {
                final authState = context.read<AuthBloc>().state;
                if (authState is AuthAuthenticated) {
                  context.read<HabitPlanBloc>().add(HabitPlanGenerationStarted(authState.user.uid));
                }
              },
            );
          }

          if (state is HabitPlanLoaded) {
            return _PlanLoadedView(state: state);
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}

class _PlanLoadedView extends StatelessWidget {
  final HabitPlanLoaded state;

  const _PlanLoadedView({required this.state});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: state.proposals.length,
            separatorBuilder: (_, __) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final proposal = state.proposals[index];
              return HabitPlanCardWidget(
                name: proposal.name,
                rationale: proposal.rationale,
                cadence: proposal.cadence,
                customDays: proposal.customDays,
                difficulty: proposal.difficulty,
                targetTime: proposal.targetTime,
                isAccepted: proposal.status == ProposalStatus.accepted,
                isSkipped: proposal.status == ProposalStatus.skipped,
                onAccept: () {
                  context.read<HabitPlanBloc>().add(HabitPlanAccepted(proposal.tempId));
                },
                onAdjust: () {
                  HabitPlanEditSheet.show(
                    context,
                    proposal: proposal,
                    onSave: (cadence, difficulty, targetTime) {
                      context.read<HabitPlanBloc>().add(
                            HabitPlanAdjusted(
                              proposalTempId: proposal.tempId,
                              cadence: cadence,
                              difficulty: difficulty,
                              targetTime: targetTime,
                            ),
                          );
                    },
                    onFreeTextSubmit: (text) {
                      context.read<HabitPlanBloc>().add(
                            HabitPlanFreeTextAdjustRequested(
                              proposalTempId: proposal.tempId,
                              freeText: text,
                            ),
                          );
                    },
                  );
                },
                onSkip: () {
                  context.read<HabitPlanBloc>().add(HabitPlanSkipped(proposal.tempId));
                },
              );
            },
          ),
        ),
        _BottomBar(state: state),
      ],
    );
  }
}

class _BottomBar extends StatelessWidget {
  final HabitPlanLoaded state;

  const _BottomBar({required this.state});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    
    if (state.allSkipped) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          boxShadow: [
            BoxShadow(
              color: theme.colorScheme.shadow.withAlpha(20),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.habitPlanNoneSoundGood,
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    final authState = context.read<AuthBloc>().state;
                    if (authState is AuthAuthenticated) {
                      context.read<HabitPlanBloc>().add(HabitPlanGenerationStarted(authState.user.uid));
                    }
                  },
                  child: Text(l10n.habitPlanGenerateNew),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () {
                    context.read<HabitPlanBloc>().add(HabitPlanContinueToHome());
                  },
                  child: Text(l10n.habitPlanContinueWithout),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (state.hasAcceptedHabits || state.allResolved) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          boxShadow: [
            BoxShadow(
              color: theme.colorScheme.shadow.withAlpha(20),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          child: SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () {
                context.read<HabitPlanBloc>().add(HabitPlanContinueToHome());
              },
              child: Text(l10n.habitPlanContinue),
            ),
          ),
        ),
      );
    }

    return const SizedBox.shrink();
  }
}
