import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../bloc/onboarding_bloc.dart';
import '../bloc/onboarding_event.dart';
import '../bloc/onboarding_state.dart';
import '../../domain/entities/onboarding_message.dart';
import '../widgets/onboarding_chat_bubble.dart';
import '../widgets/typing_indicator_bubble.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      context
          .read<OnboardingBloc>()
          .add(OnboardingStarted(authState.user.uid));
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    return BlocConsumer<OnboardingBloc, OnboardingState>(
      listener: (context, state) {
        if (state is OnboardingInProgress || state is OnboardingError) {
          _scrollToBottom();
        }
      },
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: false,
            title: Text(
              localizations.appName,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            centerTitle: true,
            backgroundColor: Colors.transparent,
            elevation: 0,
          ),
          body: Column(
            children: [
              Expanded(child: _buildMessageList(context, state)),
              _buildInputBar(context, state),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMessageList(BuildContext context, OnboardingState state) {
    final messages = switch (state) {
      OnboardingInProgress(messages: final msgs) => msgs,
      OnboardingError(messages: final msgs) => msgs,
      _ => <OnboardingMessage>[],
    };
    final isLoading = state is OnboardingLoading;

    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      itemCount: messages.length + (isLoading ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == messages.length && isLoading) {
          return const TypingIndicatorBubble();
        }
        return OnboardingChatBubble(
          message: messages[index],
          onEvent: (event) => _handleCatalogEvent(context, event),
        );
      },
    );
  }

  Widget _buildInputBar(BuildContext context, OnboardingState state) {
    final canInput = state is OnboardingInProgress;
    final localizations = AppLocalizations.of(context)!;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                enabled: canInput,
                textInputAction: TextInputAction.send,
                decoration: InputDecoration(
                  hintText: localizations.onboardingHint,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                ),
                onSubmitted: canInput ? _sendMessage : null,
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filled(
              onPressed:
                  canInput ? () => _sendMessage(_controller.text) : null,
              icon: const Icon(Icons.send_rounded),
            ),
          ],
        ),
      ),
    );
  }

  void _sendMessage(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    _controller.clear();
    context.read<OnboardingBloc>().add(OnboardingUserMessageSent(trimmed));
  }

  void _handleCatalogEvent(
    BuildContext context,
    Map<String, dynamic> event,
  ) {
    final type = event['type'] as String?;
    switch (type) {
      case 'choice_selected':
        final values = (event['values'] as List).cast<String>();
        context.read<OnboardingBloc>().add(OnboardingChipSelected(values));
      case 'skipped':
        context.read<OnboardingBloc>().add(OnboardingQuestionSkipped());
    }
  }
}
