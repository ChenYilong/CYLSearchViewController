import { CYL_DEMO_FLAT_STYLE_KEY } from '../common/DemoAppearance';
import { common } from '@kit.AbilityKit';
import {
  CYLConfiguredTabBarItem,
  CYLPlusButton,
  CYLPlusButtonPageIndex,
  CYLTabBarConfiguration,
  CYLTabBarConfigurationResult,
  CYLTabBarController,
  CYLTabBarItemAttributes,
  CYLTabBarStyleType
} from 'cyl-tab-bar-controller';
import {
  cylAppText,
  CYLDemoRoute,
  CYLMaterialSampleParam,
  CYLPlaceholderDetailParam,
  CYLSearchSecondLevelParam,
  CYL_TAB_ICON_SOURCE_KEY,
  CYL_PLUS_IMAGE_SIZE,
  cylDemoBottomOverlay
} from '../common/DemoCommon';
import { SearchExamplePage, SearchExampleView } from '../demos/SearchExample';
import { ExamplesMenuView, PlaceholderDetailPage, PlaceholderGalleryPage } from '../demos/ExamplesMenu';
import { PortsMenuPage, SearchBarDemoPage, SearchBarDemoView } from '../demos/SearchBarDemo';
import { MaterialMenuPage, MaterialMenuView, MaterialSamplePage } from '../demos/MaterialSearch';
import { LapismPage, MultiSearchDemoPage, RevealPage, YechaoaPage } from '../demos/Ports';
import { DiscoverEntryView, DiscoverPage } from '../demos/Discover';
import { SearchSecondLevelPage } from '../demos/FirstLevel';
import { SearchBarStylesPage, SearchControllerPage } from '../demos/SearchController';
import { BottomSearchBarPage } from '../demos/BottomSearchBar';
import { PageLoadErrorPage } from '../demos/PageLoadError';
import { AddressPage } from '../demos/AddressPage';
import {
  CYLContactListPage,
  CYLContactListParam,
  CYLContactRemarkPage,
  CYLContactTagEditorPage,
  CYLContactTagEditorParam
} from '../demos/contacttags/CYLContactTagsPages';

/**
 * The tab icons of CYLTabBarConfiguration.json ("system:<SF Symbol>"), drawn in the unselected and selected colors
 * of UITabBar; a selected image name carries "#selected" (see `cylMarkSelectedImages`).
 */
function cylTabImage(name: string): ResourceStr | undefined {
  const selected = name.endsWith('#selected');
  const symbol = name.replace('#selected', '').replace('system:', '');
  const images: Record<string, Resource[]> = {
    'magnifyingglass': [$r('app.media.tab_magnifyingglass_normal'), $r('app.media.tab_magnifyingglass_selected')],
    'list.bullet': [$r('app.media.tab_list_bullet_normal'), $r('app.media.tab_list_bullet_selected')],
    'tag': [$r('app.media.tab_tag_normal'), $r('app.media.tab_tag_selected')],
    'tag.fill': [$r('app.media.tab_tag_fill_normal'), $r('app.media.tab_tag_fill_selected')],
    'sparkle.magnifyingglass': [$r('app.media.tab_sparkle_magnifyingglass_normal'),
      $r('app.media.tab_sparkle_magnifyingglass_selected')],
    'plus.circle.fill': [$r('app.media.tab_plus_circle_fill_normal'), $r('app.media.tab_plus_circle_fill_selected')]
  };
  const pair = images[symbol];
  return pair === undefined ? undefined : pair[selected ? 1 : 0];
}

// Selected images are tinted on iOS; the resolver only gets a name, so the selected names are marked.
function cylMarkSelectedImages(configuration: Record<string, Object>): void {
  const items = configuration['CYLTabBarControllerTabBarItemsAttributes'] as Record<string, Object>[] | undefined;
  items?.forEach((item: Record<string, Object>) => {
    const selected = item['CYLTabBarItemSelectedImage'];
    if (typeof selected === 'string') {
      item['CYLTabBarItemSelectedImage'] = selected + '#selected';
    }
  });
}

/**
 * The example app (iOS `CYLSearchExampleAppDelegate`): CYLTabBarController (its HarmonyOS library `cyltabbar`, pinned
 * in harmonyos/oh-package.json5) configured by the iOS example's CYLTabBarConfiguration.json, with Search, Examples,
 * the plus button (Search bar page), Tag style and Discover; the titles come from the CYLSearchTabs table, and each
 * page lives in its own navigation stack, as the iOS pages live in navigation controllers.
 */
@Entry
@Component
struct Index {
  @State selectedIndex: number = 0;
  // The `CYLDemoTab` launch parameter (EntryAbility stores it), also when the app is already running.
  @StorageLink('CYLDemoTab') @Watch('demoTabChanged') demoTab: number = -1;
  // Where the tab icons come from (iOS `CYLDemoTabIconSource`): the Examples page's "Tab icons: …" button switches it.
  @StorageLink(CYL_TAB_ICON_SOURCE_KEY) @Watch('iconSourceChanged') iconSource: number = 0;
  // The example's look (Liquid Glass first): the Examples page's style button switches it.
  @StorageLink(CYL_DEMO_FLAT_STYLE_KEY) @Watch('lookChanged') flatStyle: boolean = false;
  private context: common.Context = this.getUIContext().getHostContext() as common.Context;
  @State private items: CYLConfiguredTabBarItem[] = [];
  private plusButton: CYLPlusButton | undefined = undefined;
  private result: CYLTabBarConfigurationResult | undefined = undefined;
  private stacks: Record<string, NavPathStack> = {};

  aboutToAppear(): void {
    CYLTabBarConfiguration.imageResolver = cylTabImage;
    this.loadTabs();
    // `aa start ... --pi CYLDemoTab 1` selects that tab, for screenshots (iOS `-CYLDemoTab 1`).
    this.demoTabChanged();
  }

  private iconSourceChanged(): void {
    this.loadTabs();
  }

  // The pages are rebuilt with the new look, each from its root.
  private lookChanged(): void {
    this.stacks = {};
  }

  /**
   * The tabs for the icon source, as iOS `+tabBarControllerForIconSource:`: 2 reads CYLTabBarConfiguration_svga.json
   * (CYLTabBarSVGAFilePath); 1 writes the SVGA files in code (the initialization keys: CYLTabBarSVGAFilePath,
   * CYLTabBarSVGASize 28, a dark file for Search and Discover); 0 reads CYLTabBarConfiguration.json (the symbols).
   */
  private loadTabs(): void {
    const file = this.iconSource === 2 ? 'CYLTabBarConfiguration_svga.json' : 'CYLTabBarConfiguration.json';
    try {
      const configuration = CYLTabBarConfiguration.configurationWithRawFile(this.context, file);
      cylMarkSelectedImages(configuration);
      this.result = CYLTabBarConfiguration.resultWithConfiguration(configuration, '1.0.0', false);
      // CYLTabBarLocalizationTableName "CYLSearchTabs": the titles are keys of that table.
      this.items = this.result.items.map((item: CYLConfiguredTabBarItem) => {
        const title = typeof item.title === 'string' ? cylAppText(this.context, item.title.replace('.', '_')) : item.title;
        const localized: CYLConfiguredTabBarItem = {
          title: title,
          image: item.image,
          selectedImage: item.selectedImage,
          identifier: item.identifier,
          pageIdentifier: item.pageIdentifier,
          titlePositionAdjustment: item.titlePositionAdjustment,
          svgaFilePath: item.svgaFilePath,
          svgaURL: item.svgaURL,
          svgaDarkFilePath: item.svgaDarkFilePath,
          svgaDarkURL: item.svgaDarkURL,
          svgaSize: item.svgaSize
        };
        if (this.iconSource === 1) {
          // The initialization keys of iOS: the same tabs, each with its SVGA file set in code.
          const files: Record<string, string[]> = {
            'search': ['svga/tab_search.svga', 'svga/tab_activity.svga'],
            'examples': ['svga/tab_list.svga'],
            'tagStyle': ['svga/tab_chat.svga'],
            'discover': ['svga/tab_home.svga', 'svga/tab_profile.svga']
          };
          const pair = files[item.identifier ?? ''];
          if (pair !== undefined) {
            localized.svgaFilePath = pair[0];
            localized.svgaDarkFilePath = pair.length > 1 ? pair[1] : undefined;
            localized.svgaSize = 28;
          }
        }
        return localized;
      });
      // CYLTabBarControllerPlusButton: a selectable plus button with its own page.
      const plus = configuration['CYLTabBarControllerPlusButton'] as Record<string, Object> | undefined;
      if (plus !== undefined) {
        this.plusButton = {
          image: cylTabImage(plus['CYLTabBarItemImage'] as string) ?? '',
          selectedImage: cylTabImage((plus['CYLTabBarItemImage'] as string) + '#selected'),
          title: cylAppText(this.context, (plus['CYLTabBarItemTitle'] as string).replace('.', '_')),
          identifier: plus['CYLTabBarItemPageIdentifier'] as string,
          // The raised plus button of the iOS example (and its mini program copy): 56 vp, its top above the bar (the
          // title stays aligned with the tab titles; AGENTS.md, "Example layer, raised plus button").
          imageSize: CYL_PLUS_IMAGE_SIZE,
          selectable: true
        };
      }
    } catch (error) {
      console.error(`${file}: ${JSON.stringify(error)}`);
    }
  }

  // As iOS `-CYLDemoTab <n>`: n counts the tab bar's view controllers, the plus button's page included in its slot
  // (0 Search, 1 Examples, 2 the plus page, 3 Tag style, 4 Discover).
  private demoTabChanged(): void {
    const slot = this.demoTab;
    const plusSlot = this.plusButton === undefined ? -1 : Math.floor(this.items.length / 2);
    if (slot < 0 || slot > this.items.length + (plusSlot >= 0 ? 0 : -1)) {
      return;
    }
    if (slot === plusSlot) {
      this.selectedIndex = CYLPlusButtonPageIndex;
    } else {
      this.selectedIndex = plusSlot >= 0 && slot > plusSlot ? slot - 1 : slot;
    }
  }

  private stack(identifier: string): NavPathStack {
    if (this.stacks[identifier] === undefined) {
      this.stacks[identifier] = new NavPathStack();
    }
    return this.stacks[identifier];
  }

  private currentIdentifier(): string {
    if (this.selectedIndex === CYLPlusButtonPageIndex) {
      return this.plusButton?.identifier ?? 'plus';
    }
    return this.items[this.selectedIndex]?.pageIdentifier ?? '';
  }

  @Builder
  route(name: string, param: Object) {
    if (name === CYLDemoRoute.reproduction) {
      SearchExamplePage({ stack: this.stack(this.currentIdentifier()) })
    } else if (name === CYLDemoRoute.styles) {
      PlaceholderGalleryPage({ stack: this.stack(this.currentIdentifier()) })
    } else if (name === CYLDemoRoute.placeholderDetail) {
      PlaceholderDetailPage({ stack: this.stack(this.currentIdentifier()), param: param as CYLPlaceholderDetailParam })
    } else if (name === CYLDemoRoute.searchBar) {
      SearchBarDemoPage({ stack: this.stack(this.currentIdentifier()) })
    } else if (name === CYLDemoRoute.ports) {
      PortsMenuPage({ stack: this.stack(this.currentIdentifier()) })
    } else if (name === CYLDemoRoute.materialMenu) {
      MaterialMenuPage({ stack: this.stack(this.currentIdentifier()) })
    } else if (name === CYLDemoRoute.materialSample) {
      MaterialSamplePage({ stack: this.stack(this.currentIdentifier()), param: param as CYLMaterialSampleParam })
    } else if (name === CYLDemoRoute.lapism) {
      LapismPage({ stack: this.stack(this.currentIdentifier()) })
    } else if (name === CYLDemoRoute.yechaoa) {
      YechaoaPage({ stack: this.stack(this.currentIdentifier()) })
    } else if (name === CYLDemoRoute.reveal) {
      RevealPage({ stack: this.stack(this.currentIdentifier()) })
    } else if (name === CYLDemoRoute.multiSearch) {
      MultiSearchDemoPage({ stack: this.stack(this.currentIdentifier()) })
    } else if (name === CYLDemoRoute.searchController) {
      SearchControllerPage({ stack: this.stack(this.currentIdentifier()) })
    } else if (name === CYLDemoRoute.searchBarStyles) {
      SearchBarStylesPage({ stack: this.stack(this.currentIdentifier()) })
    } else if (name === CYLDemoRoute.bottomSearchBar) {
      BottomSearchBarPage({ stack: this.stack(this.currentIdentifier()) })
    } else if (name === CYLDemoRoute.pageLoadError) {
      PageLoadErrorPage({ stack: this.stack(this.currentIdentifier()) })
    } else if (name === CYLDemoRoute.addressPage) {
      AddressPage({ stack: this.stack(this.currentIdentifier()) })
    } else if (name === CYLDemoRoute.contactTags) {
      CYLContactRemarkPage({ stack: this.stack(this.currentIdentifier()) })
    } else if (name === CYLDemoRoute.contactTagEditor) {
      CYLContactTagEditorPage({ stack: this.stack(this.currentIdentifier()), param: param as CYLContactTagEditorParam })
    } else if (name === CYLDemoRoute.searchSecondLevel) {
      SearchSecondLevelPage({ stack: this.stack(this.currentIdentifier()), param: param as CYLSearchSecondLevelParam })
    } else if (name === CYLDemoRoute.discover) {
      DiscoverPage({ stack: this.stack(this.currentIdentifier()) })
    } else if (name === CYLDemoRoute.contactList) {
      CYLContactListPage({ stack: this.stack(this.currentIdentifier()), param: param as CYLContactListParam })
    }
  }

  // The page providers of CYLTabBarPageRegistry, by CYLTabBarItemPageIdentifier.
  @Builder
  rootPage(identifier: string) {
    if (identifier === 'search') {
      SearchExampleView({ stack: this.stack(identifier) })
    } else if (identifier === 'examples') {
      ExamplesMenuView({ stack: this.stack(identifier) })
    } else if (identifier === 'plus') {
      SearchBarDemoView({ stack: this.stack(identifier) })
    } else if (identifier === 'tagStyle') {
      MaterialMenuView({ stack: this.stack(identifier), tags: true })
    } else if (identifier === 'discover') {
      DiscoverEntryView({ stack: this.stack(identifier) })
    }
  }

  @Builder
  page(index: number, identifier: string) {
    Navigation(this.stack(index === CYLPlusButtonPageIndex ? identifier : (this.items[index]?.pageIdentifier ?? identifier))) {
      this.rootPage(index === CYLPlusButtonPageIndex ? identifier : (this.items[index]?.pageIdentifier ?? identifier))
    }
    .hideTitleBar(true)
    .hideToolBar(true)
    .mode(NavigationMode.Stack)
    .navDestination(this.route)
  }

  build() {
    Column() {
      // Keyed by the look: switching it builds the tab bar and its pages again.
      ForEach([this.flatStyle], (flat: boolean) => {
        CYLTabBarController({
          tabBarItemsAttributes: this.items as CYLTabBarItemAttributes[],
          plusButton: this.plusButton,
          selectedIndex: $selectedIndex,
          tintColor: '#007AFF',
          tabBarStyleType: flat ? CYLTabBarStyleType.FlatDesign : CYLTabBarStyleType.LiquidGlass,
          unselectedColor: '#8E8E93',
          tabBarBackgroundColor: $r('sys.color.background_primary'),
          titlePositionAdjustment: this.result?.titlePositionAdjustment ?? { horizontal: 0, vertical: 0 },
          onBottomOverlayInsetChange: (inset: number) => {
            cylDemoBottomOverlay.inset = inset;
          },
          pageBuilder: (index: number, identifier: string) => {
            this.page(index, identifier)
          }
        })
      }, (flat: boolean) => 'look' + flat)
    }
    .width('100%')
    .height('100%')
  }

  // The system Back gesture: a search page closes first (each page handles it), then the tab's stack pops.
  onBackPress(): boolean {
    const stack = this.stack(this.currentIdentifier());
    if (stack.size() > 0) {
      stack.pop();
      return true;
    }
    return false;
  }
}
