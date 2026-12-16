import 'package:google_sign_in/google_sign_in.dart';

class GoogleSignInService {
  GoogleSignInService({
    GoogleSignIn? googleSignIn,
    String serverClientId = _defaultServerClientId,
  }) : _googleSignIn = googleSignIn ?? GoogleSignIn.instance,
       _serverClientId = serverClientId;

  static const _defaultServerClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
  );

  final GoogleSignIn _googleSignIn;
  final String _serverClientId;
  Future<void>? _initialization;

  bool get isConfigured => _serverClientId.isNotEmpty;

  Future<GoogleSignInAccount?> authenticate({
    List<String> scopeHint = const [],
  }) async {
    await (_initialization ??= _googleSignIn.initialize(
      serverClientId: _serverClientId.isEmpty ? null : _serverClientId,
    ));
    try {
      return await _googleSignIn.authenticate(scopeHint: scopeHint);
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled) return null;
      rethrow;
    }
  }
}
