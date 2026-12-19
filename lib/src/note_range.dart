import 'package:collection/collection.dart';

import 'note_position.dart';

class NoteRange(
  final NotePosition firstPosition,
  final NotePosition lastPosition, {
  Accidental accidentals = Accidental.sharp,
}) {
  final List<NotePosition> allPositions = _positions(
    firstPosition,
    lastPosition,
    accidentals: accidentals,
  );
  final List<NotePosition> naturalPositions = _positions(
    firstPosition,
    lastPosition,
    accidentals: Accidental.none,
  );

  bool contains(NotePosition notePosition) =>
      allPositions.firstWhereOrNull(
        (x) => x == notePosition || x.alternativeAccidental == notePosition,
      ) !=
      null;

  static List<NotePosition> _positions(
    NotePosition from,
    NotePosition to, {
    required Accidental accidentals,
  }) {
    final List<NotePosition> positions = [];

    final fromFirstOctave = Note.values.skip(Note.values.indexOf(from.note));
    positions.addAll(
      fromFirstOctave.map((x) => NotePosition(note: x, octave: from.octave)),
    );

    if (to.octave > from.octave + 1) {
      for (int octave = from.octave + 1; octave < to.octave; octave++) {
        positions.addAll(
          Note.values.map((x) => NotePosition(note: x, octave: octave)),
        );
      }
    }

    final toLastOctave = Note.values.sublist(
      0,
      Note.values.indexOf(to.note) + 1,
    );
    positions.addAll(
      toLastOctave.map((x) => NotePosition(note: x, octave: to.octave)),
    );

    if (accidentals != Accidental.none) {
      int length = positions.length;
      int index = 0;

      // Until the note before the final note (since we can't finish on an accidental)
      while (index < length - 1) {
        switch (positions[index].note) {
          case Note.C:
          case Note.D:
          case Note.F:
          case Note.G:
          case Note.A:
            var accidental = NotePosition(
              note: positions[index].note,
              octave: positions[index].octave,
              accidental: Accidental.sharp,
            );

            if (accidentals == Accidental.flat) {
              accidental = accidental.alternativeAccidental ?? accidental;
            }

            positions.insert(index + 1, accidental);
            index += 1; // skip over inserted note
            length += 1; // one note was added
            break;
          default:
            break;
        }
        index += 1;
      }
    }

    return positions;
  }
}
