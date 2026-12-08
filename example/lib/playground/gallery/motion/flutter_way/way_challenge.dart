import 'package:material_ui/material_ui.dart';

class WayChallenge extends StatefulWidget {
  const WayChallenge({super.key});

  @override
  State<WayChallenge> createState() => _WayChallengeState();
}

class _WayChallengeState extends State<WayChallenge>
    with SingleTickerProviderStateMixin {
  late final _transition = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );
  final _name = TextEditingController();
  final _form = ValueNotifier(false);
  final _complete = ValueNotifier(false);
  final _error = ValueNotifier<String?>(null);

  void _showForm(bool show) {
    FocusScope.of(context).unfocus();
    _form.value = show;
    _complete.value = false;
    _error.value = null;
    if (MediaQuery.disableAnimationsOf(context)) {
      _transition.value = show ? 1 : 0;
    } else {
      _transition.animateTo(show ? 1 : 0, curve: Curves.easeInOutCubic);
    }
  }

  void _createProfile() {
    if (_name.text.trim().isEmpty) {
      _error.value = 'Enter a display name.';
      return;
    }
    FocusScope.of(context).unfocus();
    _complete.value = true;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context) && _transition.isAnimating) {
      _transition.value = _form.value ? 1 : 0;
    }
  }

  @override
  void dispose() {
    _transition.dispose();
    _name.dispose();
    _form.dispose();
    _complete.dispose();
    _error.dispose();
    super.dispose();
  }

  Widget _panel({required bool shownOnForm, required Widget child}) {
    final amount = shownOnForm ? _transition : ReverseAnimation(_transition);
    final active = shownOnForm == _form.value;
    return ExcludeSemantics(
      excluding: !active,
      child: ExcludeFocus(
        excluding: !active,
        child: IgnorePointer(
          ignoring: !active,
          child: SizeTransition(
            sizeFactor: amount,
            alignment: Alignment.topCenter,
            child: SlideTransition(
              position: Tween(
                begin: Offset(shownOnForm ? .22 : -.22, 0),
                end: Offset.zero,
              ).animate(amount),
              textDirection: Directionality.of(context),
              child: FadeTransition(opacity: amount, child: child),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: ColoredBox(
            color: colors.primaryContainer,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AnimatedBuilder(
                  animation: _transition,
                  child: Image.asset(
                    'assets/coast.jpg',
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: 235,
                    excludeFromSemantics: true,
                  ),
                  builder: (context, photo) => ClipRect(
                    child: Align(
                      alignment: Alignment.center,
                      heightFactor: 1 - .57 * _transition.value,
                      child: photo,
                    ),
                  ),
                ),
                Material(
                  color: colors.surfaceContainer,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(24),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                    child: ListenableBuilder(
                      listenable: Listenable.merge([_form, _complete]),
                      builder: (_, _) => Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.graphic_eq, color: colors.primary),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Sound atlas',
                                  style: theme.textTheme.labelLarge,
                                ),
                              ),
                              if (_form.value && !_complete.value)
                                IconButton(
                                  tooltip: 'Back to introduction',
                                  icon: const Icon(Icons.arrow_back),
                                  onPressed: () => _showForm(false),
                                ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          if (_complete.value) ...[
                            Semantics(
                              liveRegion: true,
                              child: Text(
                                'Welcome, ${_name.text.trim()}',
                                style: theme.textTheme.headlineSmall,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text('Your local listener profile is ready.'),
                            const SizedBox(height: 20),
                            OutlinedButton(
                              onPressed: () => _showForm(true),
                              child: const Text('Edit profile'),
                            ),
                          ] else ...[
                            _panel(
                              shownOnForm: false,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text(
                                    'Listen to the coast',
                                    style: theme.textTheme.headlineMedium,
                                  ),
                                  const SizedBox(height: 8),
                                  const Text(
                                    'Start a sound journal for birdsong, waves and field recordings.',
                                  ),
                                ],
                              ),
                            ),
                            _panel(
                              shownOnForm: true,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text(
                                    'Your listener profile',
                                    style: theme.textTheme.headlineSmall,
                                  ),
                                  const SizedBox(height: 8),
                                  const Text(
                                    'Choose the name to display on your field notes in this demo.',
                                  ),
                                  const SizedBox(height: 16),
                                  ValueListenableBuilder(
                                    valueListenable: _error,
                                    builder: (_, error, _) => TextField(
                                      controller: _name,
                                      decoration: InputDecoration(
                                        labelText: 'Display name',
                                        errorText: error,
                                        border: const OutlineInputBorder(),
                                      ),
                                      textInputAction: TextInputAction.done,
                                      onSubmitted: (_) => _createProfile(),
                                      onChanged: (_) {
                                        if (_error.value != null) {
                                          _error.value = null;
                                        }
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 20),
                            FilledButton.icon(
                              onPressed: _form.value
                                  ? _createProfile
                                  : () => _showForm(true),
                              icon: Icon(
                                _form.value
                                    ? Icons.person_add_alt
                                    : Icons.arrow_forward,
                              ),
                              label: Text(
                                _form.value ? 'Create profile' : 'Get started',
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
