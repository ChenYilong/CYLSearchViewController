// The package entry of cyl-search-view-controller-miniprogram: require('cyl-search-view-controller-miniprogram') resolves to the index.js of the built
// miniprogram_npm folder (the "miniprogram" folder, src/), and Node loads it through package.json "main". It exports
// the three core modules, which keep the iOS names (CYLSearchBarView.swift, CYLSearchView.swift,
// CYLSearchResources.swift). The two components, <cyl-search-bar> and <cyl-search>, are used from WXML
// (usingComponents), not from here.
//
// Each require is a plain statement naming a file: WeChat DevTools keeps only the files its static analysis reaches
// ("filter unused files"), and a mini program resolves no folder to its index.js.
'use strict';

const resources = require('./core/CYLSearchResources');

// The platform names of the HarmonyOS port ($r, animateTo, InputType…) and the default cache store stay internal.
module.exports.CYLSearchResources = resources.CYLSearchResources;
module.exports.CYLSearchSuggestionCachePolicy = resources.CYLSearchSuggestionCachePolicy;
module.exports.CYLSearchSuggestionCache = resources.CYLSearchSuggestionCache;
module.exports.CYLSearchMirroredSuggestionCache = resources.CYLSearchMirroredSuggestionCache;
module.exports.cylFormatString = resources.cylFormatString;
module.exports.cylNavigationMetrics = resources.cylNavigationMetrics;
module.exports.cylNavigationMetricsFrom = resources.cylNavigationMetricsFrom;
Object.assign(module.exports, require('./core/CYLSearchBarView'));
Object.assign(module.exports, require('./core/CYLSearchView'));
Object.assign(module.exports, require('./core/CYLSearchBar'));
Object.assign(module.exports, require('./core/CYLSearchController'));
Object.assign(module.exports, require('./core/CYLSearchNavigationBar'));
Object.assign(module.exports, require('./core/CYLSearchTableViewController'));
Object.assign(module.exports, require('./core/CYLSearchTagListStyle'));
// Web view support (URL field scheme completion, the state machine of a page load), ported from the Android core.
Object.assign(module.exports, require('./core/CYLSearchURLCompletion'));
Object.assign(module.exports, require('./core/CYLSearchPageLoadState'));
Object.assign(module.exports, require('./core/CYLSearchIconEngines'));
Object.assign(module.exports, require('./core/CYLSearchLoadProgressHUD'));
Object.assign(module.exports, require('./core/CYLSearchLoadErrorPage'));
Object.assign(module.exports, require('./core/CYLSearchPageLifecycle'));
Object.assign(module.exports, require('./core/CYLSearchPageLoadCoordinator'));
