// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'note_position.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$NotePosition {


/// Create a copy of NotePosition
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NotePositionCopyWith<NotePosition> get copyWith => _$NotePositionCopyWithImpl<NotePosition>(this as NotePosition, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as NotePosition;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NotePosition&&(identical(other.note, _this.note) || other.note == _this.note)&&(identical(other.octave, _this.octave) || other.octave == _this.octave)&&(identical(other.accidental, _this.accidental) || other.accidental == _this.accidental));
}


@override
int get hashCode {
  final _this = this as NotePosition;
  return Object.hash(runtimeType,_this.note,_this.octave,_this.accidental);
}

@override
String toString() {
  final _this = this as NotePosition;
  return 'NotePosition(note: ${_this.note}, octave: ${_this.octave}, accidental: ${_this.accidental})';
}


}

/// @nodoc
abstract mixin class $NotePositionCopyWith<$Res>  {
  factory $NotePositionCopyWith(NotePosition value, $Res Function(NotePosition) _then) = _$NotePositionCopyWithImpl;
@useResult
$Res call({
 Note note, int octave, Accidental accidental
});




}
/// @nodoc
class _$NotePositionCopyWithImpl<$Res>
    implements $NotePositionCopyWith<$Res> {
  _$NotePositionCopyWithImpl(this._self, this._then);

  final NotePosition _self;
  final $Res Function(NotePosition) _then;

/// Create a copy of NotePosition
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? note = null,Object? octave = null,Object? accidental = null,}) {
  return _then(NotePosition(
note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as Note,octave: null == octave ? _self.octave : octave // ignore: cast_nullable_to_non_nullable
as int,accidental: null == accidental ? _self.accidental : accidental // ignore: cast_nullable_to_non_nullable
as Accidental,
  ));
}

}



// dart format on
