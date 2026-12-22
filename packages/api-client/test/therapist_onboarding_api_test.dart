import 'package:test/test.dart';
import 'package:solace_api/solace_api.dart';


/// tests for TherapistOnboardingApi
void main() {
  final instance = SolaceApi().getTherapistOnboardingApi();

  group(TherapistOnboardingApi, () {
    // Record DSA, crisis responsibility and emergency statement acknowledgements.
    //
    //Future<EmptyEnvelope> acknowledgeTherapistTerms(AcknowledgeTherapistTermsRequest acknowledgeTherapistTermsRequest) async
    test('test acknowledgeTherapistTerms', () async {
      // TODO
    });

    // Current therapist profile, verification and acknowledgement state.
    //
    //Future<TherapistOnboarding201Response> getTherapistProfile() async
    test('test getTherapistProfile', () async {
      // TODO
    });

    // Create a therapist profile after choosing the therapist role at signup. Verification starts pending.
    //
    //Future<TherapistOnboarding201Response> therapistOnboarding(TherapistOnboardingRequest therapistOnboardingRequest) async
    test('test therapistOnboarding', () async {
      // TODO
    });

  });
}
