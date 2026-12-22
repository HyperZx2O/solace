//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:solace_api/src/model/survey_response.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/json_object.dart';
import 'package:solace_api/src/model/success_envelope.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'submit_survey_responses200_response.g.dart';

/// SubmitSurveyResponses200Response
///
/// Properties:
/// * [success] 
/// * [data] 
/// * [timestamp] 
/// * [error] 
@BuiltValue()
abstract class SubmitSurveyResponses200Response implements SuccessEnvelope, Built<SubmitSurveyResponses200Response, SubmitSurveyResponses200ResponseBuilder> {
  SubmitSurveyResponses200Response._();

  factory SubmitSurveyResponses200Response([void updates(SubmitSurveyResponses200ResponseBuilder b)]) = _$SubmitSurveyResponses200Response;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SubmitSurveyResponses200ResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<SubmitSurveyResponses200Response> get serializer => _$SubmitSurveyResponses200ResponseSerializer();
}

class _$SubmitSurveyResponses200ResponseSerializer implements PrimitiveSerializer<SubmitSurveyResponses200Response> {
  @override
  final Iterable<Type> types = const [SubmitSurveyResponses200Response, _$SubmitSurveyResponses200Response];

  @override
  final String wireName = r'SubmitSurveyResponses200Response';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SubmitSurveyResponses200Response object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'data';
    yield object.data == null ? null : serializers.serialize(
      object.data,
      specifiedType: const FullType.nullable(JsonObject),
    );
    yield r'error';
    yield object.error == null ? null : serializers.serialize(
      object.error,
      specifiedType: const FullType.nullable(JsonObject),
    );
    yield r'success';
    yield serializers.serialize(
      object.success,
      specifiedType: const FullType(SuccessEnvelopeSuccessEnum),
    );
    yield r'timestamp';
    yield serializers.serialize(
      object.timestamp,
      specifiedType: const FullType(DateTime),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    SubmitSurveyResponses200Response object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SubmitSurveyResponses200ResponseBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'data':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(JsonObject),
          ) as JsonObject?;
          if (valueDes == null) continue;
          result.data = valueDes;
          break;
        case r'error':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(JsonObject),
          ) as JsonObject?;
          if (valueDes == null) continue;
          result.error = valueDes;
          break;
        case r'success':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(SuccessEnvelopeSuccessEnum),
          ) as SuccessEnvelopeSuccessEnum;
          result.success = valueDes;
          break;
        case r'timestamp':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.timestamp = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  SubmitSurveyResponses200Response deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SubmitSurveyResponses200ResponseBuilder();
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

class SubmitSurveyResponses200ResponseSuccessEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'true')
  static const SubmitSurveyResponses200ResponseSuccessEnum true_ = _$submitSurveyResponses200ResponseSuccessEnum_true_;

  static Serializer<SubmitSurveyResponses200ResponseSuccessEnum> get serializer => _$submitSurveyResponses200ResponseSuccessEnumSerializer;

  const SubmitSurveyResponses200ResponseSuccessEnum._(String name): super(name);

  static BuiltSet<SubmitSurveyResponses200ResponseSuccessEnum> get values => _$submitSurveyResponses200ResponseSuccessEnumValues;
  static SubmitSurveyResponses200ResponseSuccessEnum valueOf(String name) => _$submitSurveyResponses200ResponseSuccessEnumValueOf(name);
}

