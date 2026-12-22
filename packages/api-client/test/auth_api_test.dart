import 'package:test/test.dart';
import 'package:solace_api/solace_api.dart';


/// tests for AuthApi
void main() {
  final instance = SolaceApi().getAuthApi();

  group(AuthApi, () {
    // Request a password reset. Always returns success to prevent account enumeration.
    //
    //Future<EmptyEnvelope> forgotPassword(ForgotPasswordRequest forgotPasswordRequest) async
    test('test forgotPassword', () async {
      // TODO
    });

    // The authenticated user. The client routes on `role`.
    //
    //Future<GetMe200Response> getMe() async
    test('test getMe', () async {
      // TODO
    });

    // Exchange a one-time Google callback code for native session tokens.
    //
    //Future<AuthEnvelope> googleOAuthExchange(GoogleOAuthExchangeRequest googleOAuthExchangeRequest) async
    test('test googleOAuthExchange', () async {
      // TODO
    });

    // Start Google Authorization Code + PKCE flow.
    //
    //Future googleOAuthStart({ String role }) async
    test('test googleOAuthStart', () async {
      // TODO
    });

    // List active sessions for the current user.
    //
    //Future<ListSessions200Response> listSessions() async
    test('test listSessions', () async {
      // TODO
    });

    // Exchange credentials for an access and refresh token.
    //
    //Future<AuthEnvelope> login(LoginRequest loginRequest) async
    test('test login', () async {
      // TODO
    });

    // Revoke the current session.
    //
    //Future<EmptyEnvelope> logout({ LogoutRequest logoutRequest }) async
    test('test logout', () async {
      // TODO
    });

    // Rotate a refresh token. Reuse revokes the whole session family.
    //
    //Future<AuthEnvelope> refresh(RefreshRequest refreshRequest) async
    test('test refresh', () async {
      // TODO
    });

    // Consume a reset token and set a new native password.
    //
    //Future<EmptyEnvelope> resetPassword(ResetPasswordRequest resetPasswordRequest) async
    test('test resetPassword', () async {
      // TODO
    });

    // Revoke one session by id.
    //
    //Future<EmptyEnvelope> revokeSession(String id) async
    test('test revokeSession', () async {
      // TODO
    });

    // Create a patient or therapist account. Age 18+ is enforced server-side (OD-3). Role defaults to patient.
    //
    //Future<AuthEnvelope> signup(SignupRequest signupRequest) async
    test('test signup', () async {
      // TODO
    });

  });
}
