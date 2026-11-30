import firestore from '@react-native-firebase/firestore';
import analytics from '@react-native-firebase/analytics';
import AsyncStorage from '@react-native-async-storage/async-storage';

import { CollectedSample } from '../types';

/**
 * Firebase integracijos: Cloud Firestore (NoSQL), Firebase Analytics
 * ir lokali NoSQL saugykla (AsyncStorage).
 */
export class NoSqlStore {
  async saveSample(sample: CollectedSample): Promise<void> {
    await firestore().collection('samples').doc(sample.id).set(sample);
    await analytics().logEvent('sample_collected', { sample_type: sample.sampleType });
  }

  async listSamples(): Promise<CollectedSample[]> {
    const snapshot = await firestore().collection('samples').limit(100).get();
    return snapshot.docs.map(doc => doc.data() as CollectedSample);
  }

  async cacheLocally(key: string, value: string): Promise<void> {
    await AsyncStorage.setItem(key, value);
  }

  async readLocally(key: string): Promise<string | null> {
    return AsyncStorage.getItem(key);
  }
}
