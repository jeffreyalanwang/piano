import 'package:collection/collection.dart';
import 'package:flutter/widget_previews.dart';
import 'package:material_ui/material_ui.dart';

import 'note_position.dart';
import 'note_range.dart';

typedef OnKeyTapped = void Function(NotePosition);

/// Renders a scrollable interactive piano.
///
/// See individual parameters for more information. The only required parameter
/// is `noteRange`. Since the widget wraps a scroll view and therefore has no
/// "intrinsic" size, be sure to use inside a parent that specifies one.
///
/// For example:
/// ```
/// SizedBox(
///   width: 300,
///   height: 100,
///   child: InteractivePiano(
///     noteRange: NoteRange.forClefs(
///       [Clef.Treble],
///       extended: true
///     )
///   )
/// )
/// ```
///
/// Normally you'll want to pass `keyWidth`—if you don't, the entire range of notes
/// will be squashed into the width of the widget.
class const InteractivePiano({
  super.key,

  /// The range of notes to create interactive keys for.
  required final NoteRange noteRange,

  /// The range of notes to highlight.
  final List<NotePosition> highlightedNotes = const [],

  /// The color with which to draw highlighted notes; blended with the color of the key.
  final Color highlightColor = Colors.red,

  /// Color to render "natural" notes—typically white.
  final Color naturalColor = Colors.white,

  /// Color to render "accidental" notes (sharps and flats)—typically black.
  final Color accidentalColor = Colors.black,

  /// Whether to apply a repeating press animation to highlighted notes.
  final bool animateHighlightedNotes = false,

  /// Whether to treat tapped notes as flats instead of sharps. Affects the value passed to `onNotePositionTapped`.
  final bool useAlternativeAccidentals = false,

  /// Whether to hide note names on keys.
  final bool hideNoteNames = false,

  /// Whether to hide the scroll bar, that appears below the keys.
  final bool hideScrollbar = false,

  /// Leave as `null` to have keys sized automatically to fit the width of the widget.
  final double? keyWidth,

  /// Callback for interacting with piano keys.
  final OnKeyTapped? onKeyTapped,

  /// Set and change at any time (i.e. with `setState`) to cause the piano to scroll so that the desired note is centered.
  final NotePosition? noteToScrollTo,
}) extends StatefulWidget {
  @override
  InteractivePianoState createState() => InteractivePianoState();

  @Preview(name: 'InteractivePiano')
  static Widget preview() {
    return InteractivePiano(
      highlightedNotes: [NotePosition(note: Note.C, octave: 3)],
      keyWidth: 60,
      noteRange: .new(.middleC, .new(note: .C, octave: 6)),
      onKeyTapped: (_) {},
    );
  }
}

class InteractivePianoState extends State<InteractivePiano> {
  /// We group notes into blocks of contiguous accidentals, since they need to be stacked
  late List<List<NotePosition>> _noteGroups;

  ScrollController? _scrollController;
  double _lastWidth = 0.0, _lastKeyWidth = 0.0;

  @override
  void initState() {
    _updateNotePositions();
    super.initState();
  }

  @override
  void dispose() {
    _scrollController?.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant InteractivePiano oldWidget) {
    if (oldWidget.noteRange != widget.noteRange ||
        oldWidget.useAlternativeAccidentals !=
            widget.useAlternativeAccidentals) {
      _updateNotePositions();
    }

    final noteToScrollTo = widget.noteToScrollTo;
    if (noteToScrollTo != null && oldWidget.noteToScrollTo != noteToScrollTo) {
      _scrollController?.animateTo(
        _computeScrollOffsetForNotePosition(noteToScrollTo),
        duration: Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }

    super.didUpdateWidget(oldWidget);
  }

  double _computeScrollOffsetForNotePosition(NotePosition notePosition) {
    final closestNatural = notePosition.copyWith(accidental: Accidental.none);

    final int index = widget.noteRange.naturalPositions.indexOf(closestNatural);

    if (index == -1 || _lastWidth == 0.0 || _lastKeyWidth == 0.0) {
      return 0.0;
    }

    return (index * _lastKeyWidth + _lastKeyWidth / 2 - _lastWidth / 2);
  }

  void _updateNotePositions() {
    final notePositions = widget.noteRange.allPositions;

    if (widget.useAlternativeAccidentals) {
      for (int i = 0; i < notePositions.length; i++) {
        notePositions[i] =
            notePositions[i].alternativeAccidental ?? notePositions[i];
      }
    }

    _noteGroups = notePositions
        .splitBeforeIndexed(
          (index, x) =>
              x.accidental == Accidental.none &&
              notePositions[index - 1].accidental == Accidental.none,
        )
        .toList();
  }

  /// Brightens the scrollbar theme to account for the black background.
  ScrollbarThemeData _scrollbarTheme(BuildContext context) {
    final ancestor = ScrollbarTheme.of(context);
    final ancestorThumbColor = ancestor.thumbColor;
    return ancestor.copyWith(
      thumbColor: .resolveWith((states) {
        final ancestorValue = ancestorThumbColor?.resolve(states);
        return .lerp(ancestorValue, Colors.white, .5);
      }),
    );
  }

  @override
  Widget build(BuildContext context) => Container(
    color: Colors.black,
    padding: EdgeInsets.only(top: 2, bottom: 10),
    child: ScrollbarTheme(
      data: _scrollbarTheme(context),
      child: Center(
        child: LayoutBuilder(
          builder: (context, constraints) {
            _lastWidth = constraints.maxWidth;

            final numberOfKeys = widget.noteRange.naturalPositions.length;
            _lastKeyWidth = widget.keyWidth ?? (_lastWidth - 2) / numberOfKeys;

            if (_scrollController == null) {
              double scrollOffset = _computeScrollOffsetForNotePosition(
                widget.noteToScrollTo ?? NotePosition.middleC,
              );
              _scrollController = ScrollController(
                initialScrollOffset: scrollOffset,
              );
            }

            final showScrollbar =
                !widget.hideScrollbar &&
                (numberOfKeys * _lastKeyWidth) > _lastWidth;

            return _MaybeScrollbar(
              scrollController: showScrollbar ? _scrollController : null,
              child: ListView.builder(
                shrinkWrap: true,
                physics: widget.hideScrollbar
                    ? NeverScrollableScrollPhysics()
                    : ClampingScrollPhysics(),
                itemCount: _noteGroups.length,
                controller: _scrollController,
                scrollDirection: Axis.horizontal,
                itemBuilder: (BuildContext context, int index) {
                  final naturals = _noteGroups[index].where(
                    (x) => x.accidental == Accidental.none,
                  );
                  final accidentals = _noteGroups[index].where(
                    (x) => x.accidental != Accidental.none,
                  );

                  return Stack(
                    children: [
                      Row(
                        children: naturals
                            .map(
                              (note) => _PianoKey(
                                key: ValueKey(note),
                                notePosition: note,
                                color: widget.naturalColor,
                                hideNoteName: widget.hideNoteNames,
                                isAnimated:
                                    widget.animateHighlightedNotes &&
                                    widget.highlightedNotes.contains(note),
                                highlightColor:
                                    widget.highlightedNotes.contains(note)
                                    ? widget.highlightColor
                                    : null,
                                keyWidth: _lastKeyWidth,
                                onTap: _onNoteTapped(note),
                              ),
                            )
                            .toList(),
                      ),
                      Positioned(
                        top: 0.0,
                        bottom: 0.0,
                        left: _lastKeyWidth / 2.0 + (_lastKeyWidth * 0.02),
                        child: FractionallySizedBox(
                          alignment: Alignment.topCenter,
                          heightFactor: 0.55,
                          child: Row(
                            children: accidentals
                                .map(
                                  (note) => _PianoKey(
                                    notePosition: note,
                                    color: widget.accidentalColor,
                                    hideNoteName: widget.hideNoteNames,
                                    isAnimated:
                                        widget.animateHighlightedNotes &&
                                        widget.highlightedNotes.contains(note),
                                    highlightColor:
                                        widget.highlightedNotes.contains(note)
                                        ? widget.highlightColor
                                        : null,
                                    keyWidth: _lastKeyWidth,
                                    onTap: _onNoteTapped(note),
                                  ),
                                )
                                .toList(),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            );
          },
        ),
      ),
    ),
  );

  void Function()? _onNoteTapped(NotePosition note) =>
      widget.onKeyTapped == null ? null : () => widget.onKeyTapped!(note);
}

// ignore: prefer_const_constructors_in_immutables | needs non-const initializers
class _PianoKey({
  super.key,
  required final NotePosition notePosition,
  required final double keyWidth,
  required final bool hideNoteName,
  required final VoidCallback? onTap,
  required final bool isAnimated,
  required Color color,
  Color? highlightColor,
}) extends StatefulWidget {
  final _borderRadius = BorderRadius.only(
    bottomLeft: Radius.circular(keyWidth * 0.2),
    bottomRight: Radius.circular(keyWidth * 0.2),
  );

  final _color = (highlightColor != null)
      ? Color.lerp(color, highlightColor, 0.5) ?? highlightColor
      : color;

  @override
  __PianoKeyState createState() => __PianoKeyState();
}

class __PianoKeyState extends State<_PianoKey>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();

    final animationBegin = 1.0;
    final animationEnd = 0.95;
    _controller = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    _animation = TweenSequence(<TweenSequenceItem<double>>[
      TweenSequenceItem<double>(
        tween: Tween<double>(
          begin: animationBegin,
          end: animationEnd,
        ).chain(CurveTween(curve: Curves.decelerate)),
        weight: 30.0,
      ),
      TweenSequenceItem<double>(
        tween: Tween<double>(
          begin: animationEnd,
          end: animationBegin,
        ).chain(CurveTween(curve: Curves.bounceOut)),
        weight: 20.0,
      ),
      TweenSequenceItem(tween: ConstantTween(animationBegin), weight: 50),
    ]).animate(_controller);

    _startOrStopAnimation();
  }

  @override
  void didUpdateWidget(covariant _PianoKey oldWidget) {
    if (widget.isAnimated != oldWidget.isAnimated) {
      _startOrStopAnimation();
    }
    super.didUpdateWidget(oldWidget);
  }

  @override
  void dispose() {
    _controller.dispose();

    super.dispose();
  }

  void _startOrStopAnimation() {
    if (widget.isAnimated) {
      _controller.repeat(reverse: false);
    } else {
      _controller.reset();
    }
  }

  @override
  Widget build(BuildContext context) => Container(
    width: widget.keyWidth,
    padding: EdgeInsets.symmetric(
      horizontal:
          (widget.keyWidth *
                  (widget.notePosition.accidental == Accidental.none
                      ? 0.02
                      : 0.04))
              .ceilToDouble(),
    ),
    child: ScaleTransition(
      scale: _animation,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Semantics(
            button: true,
            hint: widget.notePosition.name,
            child: Material(
              borderRadius: widget._borderRadius,
              elevation: widget.notePosition.accidental != Accidental.none
                  ? 3.0
                  : 0.0,
              shadowColor: Colors.black,
              color: widget._color,
              child: InkWell(
                borderRadius: widget._borderRadius,
                highlightColor: Colors.grey,
                onTap: widget.onTap == null ? null : () {},
                onTapDown: widget.onTap == null
                    ? null
                    : (_) {
                        widget.onTap!();
                      },
              ),
            ),
          ),
          Positioned(
            left: 0.0,
            right: 0.0,
            bottom: widget.keyWidth / 3,
            child: IgnorePointer(
              child: Container(
                decoration: (widget.notePosition == NotePosition.middleC)
                    ? BoxDecoration(color: Colors.red, shape: BoxShape.circle)
                    : null,
                child: widget.hideNoteName
                    ? SizedBox(
                        width: widget.keyWidth / 2,
                        height: widget.keyWidth / 2,
                      )
                    : Padding(
                        padding: EdgeInsets.all(2),
                        child: Text(
                          widget.notePosition.name,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: widget.keyWidth / 3.5,
                            color:
                                widget.notePosition.accidental ==
                                    Accidental.none
                                ? (widget.notePosition == NotePosition.middleC)
                                      ? Colors.white
                                      : Colors.black
                                : Colors.white,
                          ),
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class const _MaybeScrollbar({
  super.key,
  required final ScrollController? scrollController,
  required final Widget child,
}) extends StatelessWidget {
  double _scrollbarPaddingThickness(BuildContext context) {
    final scrollbarThickness =
        ScrollbarTheme.of(context).thickness?.resolve({.pressed})
        // 8.0 is big enough for any default (4.0 - 8.0)
        ??
        8.0;
    return scrollbarThickness * 1.5;
  }

  @override
  Widget build(BuildContext context) => (scrollController == null)
      ? Container(child: child)
      : Scrollbar(
          thumbVisibility: true,
          controller: scrollController,
          child: Container(
            padding: EdgeInsets.only(
              bottom: _scrollbarPaddingThickness(context),
            ),
            child: child,
          ),
        );
}
