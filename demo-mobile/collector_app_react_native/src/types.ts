export interface CollectedSample {
  readonly id: string;
  readonly sampleType: 'text' | 'geo' | 'media';
  readonly value: string;
  readonly collectedAt: string;
  readonly operatorId: string;
}

export interface ReadingSession {
  readonly articleId: string;
  readonly secondsRead: number;
  readonly syncedAt: string;
}
