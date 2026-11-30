import auth0, { type Credentials } from 'react-native-auth0';

/**
 * Auth0 priemonių integracija (React Native).
 */
export class Auth0Service {
  private readonly auth0 = auth0;

  private credentials: Credentials | null = null;

  async login(): Promise<Credentials> {
    this.credentials = await this.auth0.webAuth.authorize({
      scope: 'openid profile email',
      audience: 'https://demo-api.example.com',
    });
    return this.credentials;
  }

  async logout(): Promise<void> {
    await this.auth0.webAuth.clearSession();
    this.credentials = null;
  }

  get operatorId(): string {
    return this.credentials?.idToken ?? 'anonymous';
  }

  get isAuthenticated(): boolean {
    return this.credentials !== null;
  }
}
