import React, { useEffect, useRef, useState } from 'react';
import { Button, StyleSheet, View } from 'react-native';
import Video, { VideoRef } from 'react-native-video';
import TrackPlayer, { Capability } from 'react-native-track-player';

/**
 * Video media player implementacija (react-native-video)
 * ir Audio media player implementacija (react-native-track-player).
 */
export function MediaScreen(): React.JSX.Element {
  const videoRef = useRef<VideoRef>(null);
  const [audioReady, setAudioReady] = useState(false);

  useEffect(() => {
    const setupAudio = async (): Promise<void> => {
      await TrackPlayer.setupPlayer();
      await TrackPlayer.updateOptions({
        capabilities: [Capability.Play, Capability.Pause, Capability.Stop],
      });
      await TrackPlayer.add([
        {
          id: 'demo-audio',
          url: 'https://demo-cdn.example.com/media/sample.mp3',
          title: 'Demo garso įrašas',
          artist: 'Demo',
        },
      ]);
      setAudioReady(true);
    };
    void setupAudio();
    return () => {
      void TrackPlayer.reset();
    };
  }, []);

  return (
    <View style={styles.container}>
      <Video
        ref={videoRef}
        source={{ uri: 'https://demo-cdn.example.com/media/sample.mp4' }}
        style={styles.video}
        controls
        resizeMode="contain"
      />
      <View style={styles.audioControls}>
        <Button
          title="Audio: groti"
          disabled={!audioReady}
          onPress={() => void TrackPlayer.play()}
        />
        <Button
          title="Audio: pauzė"
          disabled={!audioReady}
          onPress={() => void TrackPlayer.pause()}
        />
      </View>
    </View>
  );
}

const styles = StyleSheet.create({
  container: { flex: 1, justifyContent: 'center', gap: 16 },
  video: { width: '100%', aspectRatio: 16 / 9 },
  audioControls: { flexDirection: 'row', justifyContent: 'center', gap: 12 },
});
