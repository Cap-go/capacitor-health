import { registerPlugin } from '@capacitor/core';

import type { HealthPlugin } from './definitions.js';

const Health = registerPlugin<HealthPlugin>('Health', {
  web: () => import('./web.js').then((m) => new m.HealthWeb()),
});

export * from './definitions.js';
export { Health };
