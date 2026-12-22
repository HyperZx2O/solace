//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'therapist_profile_acknowledgements.g.dart';

/// TherapistProfileAcknowledgements
///
/// Properties:
/// * [dsa] 
/// * [crisisResponsibilities] 
/// * [emergencyStatement] 
@BuiltValue()
abstract class TherapistProfileAcknowledgements implements Built<TherapistProfileAcknowledgements, TherapistProfileAcknowledgementsBuilder> {
  @BuiltValueField(wireName: r'dsa')
  bool? get dsa;

  @BuiltValueField(wireName: r'crisisResponsibilities')
  bool? get crisisResponsibilities;

  @BuiltValueField(wireName: r'emergencyStatement')
  bool? get emergencyStatement;

  TherapistProfileAcknowledgements._();

  factory TherapistProfileAcknowledgements([void updates(TherapistProfileAcknowledgementsBuilder b)]) = _$TherapistProfileAcknowledgements;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(TherapistProfileAcknowledgementsBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<TherapistProfileAcknowledgements> get serializer => _$TherapistProfileAcknowledgementsSerializer();
}

class _$TherapistProfileAcknowledgementsSerializer implements PrimitiveSerializer<TherapistProfileAcknowledgements> {
  @override
  final Iterable<Type> types = const [TherapistProfileAcknowledgements, _$TherapistProfileAcknowledgements];

  @override
  final String wireName = r'TherapistProfileAcknowledgements';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    TherapistProfileAcknowledgements object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.dsa != null) {
      yield r'dsa';
      yield serializers.serialize(
        object.dsa,
        specifiedType: const FullType(bool),
      );
    }
    if (object.crisisResponsibilities != null) {
      yield r'crisisResponsibilities';
      yield serializers.serialize(
        object.crisisResponsibilities,
        specifiedType: const FullType(bool),
      );
    }
    if (object.emergencyStatement != null) {
      yield r'emergencyStatement';
      yield serializers.serialize(
        object.emergencyStatement,
        specifiedType: const FullType(bool),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    TherapistProfileAcknowledgements object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required TherapistProfileAcknowledgementsBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'dsa':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.dsa = valueDes;
          break;
        case r'crisisResponsibilities':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.crisisResponsibilities = valueDes;
          break;
        case r'emergencyStatement':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.emergencyStatement = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  TherapistProfileAcknowledgements deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = TherapistProfileAcknowledgementsBuilder();
    final serializedList = (serialized as Iterable<Object?>).toList();
    final unhandled = <Object?>[];
    _deserializeProperties(
      serializers,
      serialized,
      specifiedType: specifiedType,
      serializedList: serializedList,
      unhandled: unhandled,
      result: result,
    );
    return result.build();
  }
}

