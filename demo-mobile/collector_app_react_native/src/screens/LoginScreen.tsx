import React from 'react';
import { Button, StyleSheet, Text, View } from 'react-native';

interface Props {
  onLogin: () => Promise<void>;
}

export function LoginScreen({ onLogin }: Props): React.JSX.Element {
  return (
    <View style={styles.container}>
      <Text style={styles.title}>Duomenų rinkimo demo</Text>
      <Text style={styles.subtitle}>Prisijungimas per Auth0</Text>
      <Button title="Prisijungti su Auth0" onPress={() => void onLogin()} />
    </View>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, justifyContent: 'center', padding: 24, gap: 12 },
  title: { fontSize: 22, fontWeight: '600', textAlign: 'center' },
  subtitle: { fontSize: 14, color: '#666', textAlign: 'center', marginBottom: 8 },
});
