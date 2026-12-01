import React, { useEffect, useRef, useState } from 'react';
import {
  Button,
  ScrollView,
  StyleSheet,
  Text,
  View,
} from 'react-native';
import Video, { VideoRef } from 'react-native-video';
import YoutubePlayer from 'react-native-youtube-iframe';
import TrackPlayer, { Capability } from 'react-native-track-player';

const ABOUT_YOUTUBE_VIDEO_ID = 'vgwe2jNPmEo';

/**
 * Video media player implementacija (react-native-video),
 * YouTube grotuvas (react-native-youtube-iframe + WebView)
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
    <ScrollView contentContainerStyle={styles.container}>
      <Text style={styles.sectionTitle}>YouTube įrašas (react-native-youtube-iframe)</Text>
      <YoutubePlayer height={220} videoId={ABOUT_YOUTUBE_VIDEO_ID} />

      <Text style={styles.sectionTitle}>Tiesioginis video (react-native-video)</Text>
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
    </ScrollView>
  );
}

const styles = StyleSheet.create({
  container: { paddingVertical: 16, gap: 16 },
  sectionTitle: { fontSize: 14, fontWeight: '600', textAlign: 'center' },
  video: { width: '100%', aspectRatio: 16 / 9 },
  audioControls: { flexDirection: 'row', justifyContent: 'center', gap: 12 },
});
