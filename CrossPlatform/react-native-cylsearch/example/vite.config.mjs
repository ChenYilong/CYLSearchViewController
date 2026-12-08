import path from 'node:path';
import { defineConfig, mergeConfig } from 'vite';

import config from 'react-native-builder-bob/vite-config';
import pack from '../package.json' with { type: 'json' };

export default defineConfig((env) =>
  mergeConfig(config(env), {
    resolve: {
      alias: {
        [pack.name]: path.resolve(import.meta.dirname, '..'),
      },
      conditions: ['cyl-search-view-controller-react-native-source'],
      dedupe: Object.keys(pack.peerDependencies),
    },
  })
);
