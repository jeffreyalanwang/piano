import 'package:freezed_annotation/freezed_annotation.dart';

part 'note_position.freezed.dart';

enum const Note(
  /// The number to add to 24 to get the MIDI pitch in octave 1.
  final int pitchOffset,
) {
  C(0),
  D(2),
  E(4),
  F(5),
  G(7),
  A(9),
  B(11),
}

enum const Accidental(
  final String symbol,

  /// The number to add to the natural note's MIDI pitch to account for the accidental.
  final int pitchOffset,
) {
  sharp("♯", 1),
  flat("♭", -1),
  none("", 0),
}

extension NoteAccidentals on Note {
  List<Accidental> get accidentals {
    switch (this) {
      case Note.C:
        return [Accidental.sharp];
      case Note.D:
        return [Accidental.flat, Accidental.sharp];
      case Note.E:
        return [Accidental.flat];
      case Note.F:
        return [Accidental.sharp];
      case Note.G:
        return [Accidental.flat, Accidental.sharp];
      case Note.A:
        return [Accidental.flat, Accidental.sharp];
      case Note.B:
        return [Accidental.flat];
    }
  }

  Note get previous =>
      (this == Note.C) ? Note.B : Note.values[Note.values.indexOf(this) - 1];

  Note get next =>
      (this == Note.B) ? Note.C : Note.values[Note.values.indexOf(this) + 1];
}

@freezed
class const NotePosition({
  required final Note note,
  final int octave = 4,
  final Accidental accidental = .none,
}) with _$NotePosition implements Comparable<NotePosition> {
  static NotePosition get middleC => NotePosition(note: Note.C, octave: 4);

  @override
  int compareTo(NotePosition other) => Comparable.compare(pitch, other.pitch);

  String get name => "${note.name}${accidental.symbol}$octave";

  /// Corresponds to the MIDI note number.
  int get pitch =>
      note.pitchOffset + ((octave + 1) * 12) + accidental.pitchOffset;

  NotePosition? get alternativeAccidental {
    switch (accidental) {
      case Accidental.none:
        return null;
      case Accidental.sharp:
        // A flat is always the next note after a sharp, in the same octave
        return NotePosition(
          note: note.next,
          accidental: Accidental.flat,
          octave: octave,
        );
      case Accidental.flat:
        // A sharp is always the previous note before a flat, in the same octave
        return NotePosition(
          note: note.previous,
          accidental: Accidental.sharp,
          octave: octave,
        );
    }
  }

  bool equalsAccidentalInsensitive(NotePosition another) =>
      note == another.note && octave == another.octave;
}
