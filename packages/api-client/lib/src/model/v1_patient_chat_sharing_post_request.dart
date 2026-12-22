//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'v1_patient_chat_sharing_post_request.g.dart';

/// V1PatientChatSharingPostRequest
///
/// Properties:
/// * [mode] 
@BuiltValue()
abstract class V1PatientChatSharingPostRequest implements Built<V1PatientChatSharingPostRequest, V1PatientChatSharingPostRequestBuilder> {
  @BuiltValueField(wireName: r'mode')
  V1PatientChatSharingPostRequestModeEnum get mode;
  // enum modeEnum {  disabled,  summary_only,  approved_excerpts,  };

  V1PatientChatSharingPostRequest._();

  factory V1PatientChatSharingPostRequest([void updates(V1PatientChatSharingPostRequestBuilder b)]) = _$V1PatientChatSharingPostRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(V1PatientChatSharingPostRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<V1PatientChatSharingPostRequest> get serializer => _$V1PatientChatSharingPostRequestSerializer();
}

class _$V1PatientChatSharingPostRequestSerializer implements PrimitiveSerializer<V1PatientChatSharingPostRequest> {
  @override
  final Iterable<Type> types = const [V1PatientChatSharingPostRequest, _$V1PatientChatSharingPostRequest];

  @override
  final String wireName = r'V1PatientChatSharingPostRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    V1PatientChatSharingPostRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'mode';
    yield serializers.serialize(
      object.mode,
      specifiedType: const FullType(V1PatientChatSharingPostRequestModeEnum),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    V1PatientChatSharingPostRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required V1PatientChatSharingPostRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'mode':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(V1PatientChatSharingPostRequestModeEnum),
          ) as V1PatientChatSharingPostRequestModeEnum;
          result.mode = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  V1PatientChatSharingPostRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = V1PatientChatSharingPostRequestBuilder();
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

class V1PatientChatSharingPostRequestModeEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'disabled')
  static const V1PatientChatSharingPostRequestModeEnum disabled = _$v1PatientChatSharingPostRequestModeEnum_disabled;
  @BuiltValueEnumConst(wireName: r'summary_only')
  static const V1PatientChatSharingPostRequestModeEnum summaryOnly = _$v1PatientChatSharingPostRequestModeEnum_summaryOnly;
  @BuiltValueEnumConst(wireName: r'approved_excerpts')
  static const V1PatientChatSharingPostRequestModeEnum approvedExcerpts = _$v1PatientChatSharingPostRequestModeEnum_approvedExcerpts;

  static Serializer<V1PatientChatSharingPostRequestModeEnum> get serializer => _$v1PatientChatSharingPostRequestModeEnumSerializer;

  const V1PatientChatSharingPostRequestModeEnum._(String name): super(name);

  static BuiltSet<V1PatientChatSharingPostRequestModeEnum> get values => _$v1PatientChatSharingPostRequestModeEnumValues;
  static V1PatientChatSharingPostRequestModeEnum valueOf(String name) => _$v1PatientChatSharingPostRequestModeEnumValueOf(name);
}

