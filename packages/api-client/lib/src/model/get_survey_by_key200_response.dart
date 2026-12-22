//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:solace_api/src/model/survey.dart';
import 'package:built_value/json_object.dart';
import 'package:solace_api/src/model/success_envelope.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'get_survey_by_key200_response.g.dart';

/// GetSurveyByKey200Response
///
/// Properties:
/// * [success] 
/// * [data] 
/// * [timestamp] 
/// * [error] 
@BuiltValue()
abstract class GetSurveyByKey200Response implements SuccessEnvelope, Built<GetSurveyByKey200Response, GetSurveyByKey200ResponseBuilder> {
  GetSurveyByKey200Response._();

  factory GetSurveyByKey200Response([void updates(GetSurveyByKey200ResponseBuilder b)]) = _$GetSurveyByKey200Response;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(GetSurveyByKey200ResponseBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<GetSurveyByKey200Response> get serializer => _$GetSurveyByKey200ResponseSerializer();
}

class _$GetSurveyByKey200ResponseSerializer implements PrimitiveSerializer<GetSurveyByKey200Response> {
  @override
  final Iterable<Type> types = const [GetSurveyByKey200Response, _$GetSurveyByKey200Response];

  @override
  final String wireName = r'GetSurveyByKey200Response';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    GetSurveyByKey200Response object, {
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
    GetSurveyByKey200Response object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required GetSurveyByKey200ResponseBuilder result,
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
  GetSurveyByKey200Response deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = GetSurveyByKey200ResponseBuilder();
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

class GetSurveyByKey200ResponseSuccessEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'true')
  static const GetSurveyByKey200ResponseSuccessEnum true_ = _$getSurveyByKey200ResponseSuccessEnum_true_;

  static Serializer<GetSurveyByKey200ResponseSuccessEnum> get serializer => _$getSurveyByKey200ResponseSuccessEnumSerializer;

  const GetSurveyByKey200ResponseSuccessEnum._(String name): super(name);

  static BuiltSet<GetSurveyByKey200ResponseSuccessEnum> get values => _$getSurveyByKey200ResponseSuccessEnumValues;
  static GetSurveyByKey200ResponseSuccessEnum valueOf(String name) => _$getSurveyByKey200ResponseSuccessEnumValueOf(name);
}

