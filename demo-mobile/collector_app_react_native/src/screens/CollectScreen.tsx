import React, { useState } from 'react';
import {
  Button,
  ScrollView,
  StyleSheet,
  Switch,
  Text,
  TextInput,
  View,
} from 'react-native';

import { Auth0Service } from '../services/auth0';
import { GemiusService } from '../services/gemius';
import { NoSqlStore } from '../services/noSqlStore';
import { RestApiService } from '../services/restApi';
import { CollectedSample } from '../types';

interface Props {
  auth: Auth0Service;
  gemius: GemiusService;
}

export function CollectScreen({ auth, gemius }: Props): React.JSX.Element {
  const [value, setValue] = useState('');
  const [isGeo, setIsGeo] = useState(false);
  const [store] = useState(() => new NoSqlStore());
  const [rest] = useState(() => new RestApiService());

  const handleSubmit = async (): Promise<void> => {
    const sample: CollectedSample = {
      id: `sample-${Date.now()}`,
      sampleType: isGeo ? 'geo' : 'text',
      value,
      collectedAt: new Date().toISOString(),
      operatorId: auth.operatorId,
    };

    try {
      await gemius.trackEvent('sample_submitted', { sampleType: sample.sampleType });
    } catch (_) {
      // Demo galiniai taškai gali būti nepasiekiami
    }
    try {
      await store.saveSample(sample);
    } catch (_) {
      // Cloud Firestore be konfigūracijos — lieka lokali saugykla
    }
    await store.cacheLocally(sample.id, JSON.stringify(sample));
    try {
      await rest.submitSample(sample);
    } catch (_) {
      // REST API demo režimu gali būti nepasiekiamas
    }
    setValue('');
  };

  return (
    <ScrollView contentContainerStyle={styles.container}>
      <Text style={styles.label}>Duomenų reikšmė</Text>
      <TextInput
        style={styles.input}
        value={value}
        onChangeText={setValue}
        placeholder="Įveskite duomenis..."
        multiline
      />
      <View style={styles.row}>
        <Text>Geo duomenys</Text>
        <Switch value={isGeo} onValueChange={setIsGeo} />
      </View>
      <Button title="Išsaugoti (NoSQL + REST)" onPress={() => void handleSubmit()} />
    </ScrollView>
  );
}

const styles = StyleSheet.create({
  container: { padding: 16, gap: 12 },
  label: { fontSize: 14, fontWeight: '600' },
  input: { borderWidth: 1, borderColor: '#ccc', borderRadius: 8, padding: 10, minHeight: 80 },
  row: { flexDirection: 'row', alignItems: 'center', justifyContent: 'space-between' },
});
