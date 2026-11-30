import axios, { AxiosInstance } from 'axios';

import { CollectedSample } from '../types';

/**
 * REST API priemonių pavyzdys (TypeScript + axios).
 */
export class RestApiService {
  private readonly client: AxiosInstance;

  constructor(baseUrl: string = 'https://demo-api.example.com/v1') {
    this.client = axios.create({
      baseURL: baseUrl,
      timeout: 10_000,
      headers: { 'Content-Type': 'application/json' },
    });
  }

  async fetchSamples(): Promise<CollectedSample[]> {
    const { data } = await this.client.get<CollectedSample[]>('/samples');
    return data;
  }

  async submitSample(sample: CollectedSample): Promise<void> {
    await this.client.post('/samples', sample);
  }

  async submitGemiusHit(payload: Record<string, unknown>): Promise<void> {
    await this.client.post('/gemius/hits', payload);
  }
}
