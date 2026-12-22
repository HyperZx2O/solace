//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'signup_request.g.dart';

/// SignupRequest
///
/// Properties:
/// * [email] 
/// * [password] 
/// * [ageConfirmed] 
/// * [role] 
/// * [appVersion] 
@BuiltValue()
abstract class SignupRequest implements Built<SignupRequest, SignupRequestBuilder> {
  @BuiltValueField(wireName: r'email')
  String get email;

  @BuiltValueField(wireName: r'password')
  String get password;

  @BuiltValueField(wireName: r'ageConfirmed')
  bool get ageConfirmed;

  @BuiltValueField(wireName: r'role')
  SignupRequestRoleEnum? get role;
  // enum roleEnum {  patient,  therapist,  };

  @BuiltValueField(wireName: r'appVersion')
  String? get appVersion;

  SignupRequest._();

  factory SignupRequest([void updates(SignupRequestBuilder b)]) = _$SignupRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SignupRequestBuilder b) => b
      ..role = const SignupRequestRoleEnum._('patient');

  @BuiltValueSerializer(custom: true)
  static Serializer<SignupRequest> get serializer => _$SignupRequestSerializer();
}

class _$SignupRequestSerializer implements PrimitiveSerializer<SignupRequest> {
  @override
  final Iterable<Type> types = const [SignupRequest, _$SignupRequest];

  @override
  final String wireName = r'SignupRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SignupRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'email';
    yield serializers.serialize(
      object.email,
      specifiedType: const FullType(String),
    );
    yield r'password';
    yield serializers.serialize(
      object.password,
      specifiedType: const FullType(String),
    );
    yield r'ageConfirmed';
    yield serializers.serialize(
      object.ageConfirmed,
      specifiedType: const FullType(bool),
    );
    if (object.role != null) {
      yield r'role';
      yield serializers.serialize(
        object.role,
        specifiedType: const FullType(SignupRequestRoleEnum),
      );
    }
    if (object.appVersion != null) {
      yield r'appVersion';
      yield serializers.serialize(
        object.appVersion,
        specifiedType: const FullType(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    SignupRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SignupRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'email':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.email = valueDes;
          break;
        case r'password':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.password = valueDes;
          break;
        case r'ageConfirmed':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.ageConfirmed = valueDes;
          break;
        case r'role':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(SignupRequestRoleEnum),
          ) as SignupRequestRoleEnum;
          result.role = valueDes;
          break;
        case r'appVersion':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.appVersion = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  SignupRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SignupRequestBuilder();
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

class SignupRequestRoleEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'patient')
  static const SignupRequestRoleEnum patient = _$signupRequestRoleEnum_patient;
  @BuiltValueEnumConst(wireName: r'therapist')
  static const SignupRequestRoleEnum therapist = _$signupRequestRoleEnum_therapist;

  static Serializer<SignupRequestRoleEnum> get serializer => _$signupRequestRoleEnumSerializer;

  const SignupRequestRoleEnum._(String name): super(name);

  static BuiltSet<SignupRequestRoleEnum> get values => _$signupRequestRoleEnumValues;
  static SignupRequestRoleEnum valueOf(String name) => _$signupRequestRoleEnumValueOf(name);
}

