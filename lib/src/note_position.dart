import 'package:freezed_annotation/freezed_annotation.dart';

part 'note_position.freezed.dart';

enum Note { C, D, E, F, G, A, B }

enum const Accidental(final String symbol) {
  sharp("♯"),
  flat("♭"),
  none(""),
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
  int get pitch {
    int offset;
    switch (note) {
      case Note.C:
        offset = 24; // C1
        break;
      case Note.D:
        offset = 26;
        break;
      case Note.E:
        offset = 28;
        break;
      case Note.F:
        offset = 29;
        break;
      case Note.G:
        offset = 31;
        break;
      case Note.A:
        offset = 33;
        break;
      case Note.B:
        offset = 35;
    }
    if (accidental == Accidental.flat) {
      offset -= 1;
    } else if (accidental == Accidental.sharp) {
      offset += 1;
    }
    return offset + ((octave - 1) * 12);
  }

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
