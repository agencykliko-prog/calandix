import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';
import '../theme/eventa_colors.dart';

/// Tout élément pressable se tasse légèrement (0.97) : l'interface
/// confirme qu'elle a entendu le doigt, sans effet d'encre.
///
/// Il s'atteint aussi au clavier (Tab, puis Entrée ou Espace) avec un
/// anneau de focus visible, et s'annonce comme bouton, actif ou non.
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.child,
    this.onTap,
    this.scale = 0.97,
    this.haptic = false,
    this.semanticLabel,
    this.hitSlop = 0,
    this.focusRadius = const BorderRadius.all(Radius.circular(14)),
  });

  final Widget child;
  final VoidCallback? onTap;
  final double scale;
  final bool haptic;
  final String? semanticLabel;

  /// Marge invisible ajoutée autour de [child] pour atteindre la cible
  /// tactile minimale (44 pt) sans grossir le dessin.
  final double hitSlop;

  /// Arrondi de l'anneau de focus clavier, calé sur la forme du bouton.
  final BorderRadius focusRadius;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;
  bool _focused = false;

  void _set(bool v) {
    if (widget.onTap == null || _down == v) return;
    setState(() => _down = v);
  }

  void _activate() {
    if (widget.haptic) HapticFeedback.selectionClick();
    widget.onTap!();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    Widget body = AnimatedScale(
      scale: _down ? widget.scale : 1,
      duration: Motion.press,
      curve: Motion.easeOut,
      child: AnimatedContainer(
        duration: Motion.fast,
        foregroundDecoration: _focused
            ? BoxDecoration(
                borderRadius: widget.focusRadius,
                border: Border.all(color: Confetti.violet, width: 2),
              )
            : null,
        child: widget.child,
      ),
    );
    if (widget.hitSlop > 0) {
      body = Padding(padding: EdgeInsets.all(widget.hitSlop), child: body);
    }
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.semanticLabel,
      child: FocusableActionDetector(
        enabled: enabled,
        mouseCursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
        onShowFocusHighlight: (v) => setState(() => _focused = v),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              _activate();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          // Désactivé : aucun geste branché, donc aucune action « toucher »
          // proposée aux lecteurs d'écran.
          onTapDown: enabled ? (_) => _set(true) : null,
          onTapUp: enabled ? (_) => _set(false) : null,
          onTapCancel: enabled ? () => _set(false) : null,
          onTap: enabled ? _activate : null,
          child: body,
        ),
      ),
    );
  }
}
