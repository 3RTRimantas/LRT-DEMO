import 'package:auth0_flutter/auth0_flutter.dart';

/// Auth0 priemonių integracija (OAuth / OIDC prisijungimas).
class Auth0Service {
  Auth0Service({
    this.domain = 'YOUR_AUTH0_DOMAIN.auth0.com',
    this.clientId = 'YOUR_AUTH0_CLIENT_ID',
  });

  final String domain;
  final String clientId;

  late final Auth0 _auth0 = Auth0(domain, clientId);
  UserProfile? _profile;

  UserProfile? get profile => _profile;

  Future<UserProfile> login() async {
    final result = await _auth0.webAuthentication().login();
    _profile = result.user;
    return result.user;
  }

  Future<void> logout() async {
    await _auth0.webAuthentication().logout();
    _profile = null;
  }

  String get userId => _profile?.sub ?? 'anonymous';
}
