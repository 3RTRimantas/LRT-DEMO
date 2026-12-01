import React, { useCallback, useState } from 'react';
import { SafeAreaView, StyleSheet, Text, TouchableOpacity, View } from 'react-native';

import { Auth0Service } from './src/services/auth0';
import { GemiusService } from './src/services/gemius';
import { CollectScreen } from './src/screens/CollectScreen';
import { LoginScreen } from './src/screens/LoginScreen';
import { MediaScreen } from './src/screens/MediaScreen';

type ScreenName = 'collect' | 'media';

export default function App(): React.JSX.Element {
  const [auth] = useState(() => new Auth0Service());
  const [gemius] = useState(() => new GemiusService());
  const [loggedIn, setLoggedIn] = useState(false);
  const [screen, setScreen] = useState<ScreenName>('collect');

  const handleLogin = useCallback(async () => {
    try {
      await auth.login();
    } catch (_) {
      // Demo režimas: Auth0 nekonfigūruotas — tęsiama be realaus prisijungimo
    }
    try {
      await gemius.setup();
      await gemius.trackEvent('login_success');
    } catch (_) {
      // Gemius / REST galiniai taškai demo režimu gali būti nepasiekiami
    }
    setLoggedIn(true);
  }, [auth, gemius]);

  if (!loggedIn) {
    return <LoginScreen onLogin={handleLogin} />;
  }

  return (
    <SafeAreaView style={styles.root}>
      <View style={styles.tabs}>
        <TouchableOpacity
          style={[styles.tab, screen === 'collect' && styles.tabActive]}
          onPress={() => setScreen('collect')}>
          <Text style={styles.tabText}>Rinkimas</Text>
        </TouchableOpacity>
        <TouchableOpacity
          style={[styles.tab, screen === 'media' && styles.tabActive]}
          onPress={() => setScreen('media')}>
          <Text style={styles.tabText}>Media</Text>
        </TouchableOpacity>
      </View>
      {screen === 'collect' ? <CollectScreen auth={auth} gemius={gemius} /> : <MediaScreen />}
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  root: { flex: 1, backgroundColor: '#fff' },
  tabs: { flexDirection: 'row', borderBottomWidth: StyleSheet.hairlineWidth, borderColor: '#ddd' },
  tab: { flex: 1, padding: 14, alignItems: 'center' },
  tabActive: { backgroundColor: '#eef' },
  tabText: { fontSize: 15 },
});
