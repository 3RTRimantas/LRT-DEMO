import { NativeModules, Platform } from 'react-native';

import { RestApiService } from './restApi';

interface GemiusModuleNative {
  setup(siteId: string): Promise<void>;
  trackEvent(eventName: string, payload: Record<string, string | number>): Promise<string>;
}

const GemiusModule = NativeModules.GemiusModule as GemiusModuleNative | undefined;

/**
 * Gemius priemonių demo integracija:
 * pirminis kelias – natyvus modulis (JAVA / Objective-C),
 * atsarginis kelias – REST hit į duomenų rinkimo galinį tašką.
 */
export class GemiusService {
  private readonly rest = new RestApiService();
  private readonly siteId = 'DEMO_GEMIUS_SITE_ID';

  async setup(): Promise<void> {
    if (GemiusModule) {
      await GemiusModule.setup(this.siteId);
    }
  }

  async trackEvent(eventName: string, payload: Record<string, string | number> = {}): Promise<void> {
    const hit = {
      siteId: this.siteId,
      event: eventName,
      platform: Platform.OS,
      timestamp: new Date().toISOString(),
      ...payload,
    };

    if (GemiusModule) {
      await GemiusModule.trackEvent(eventName, payload);
    } else {
      await this.rest.submitGemiusHit(hit);
    }
  }
}
