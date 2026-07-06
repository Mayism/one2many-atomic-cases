# "我的" (Mine) Page -- Complete Dependency & Structure Analysis

## 1. FILE INVENTORY (business_mine module)

All source files in the `features/business_mine` feature module:

```
features/business_mine/
├── Index.ets                          (1 line  -- exports MinePageBuilder)
├── oh-package.json5                   (18 lines -- module dependencies)
├── build-profile.json5                (31 lines -- build config)
├── BuildProfile.ets                   (17 lines -- auto-generated build constants)
├── consumer-rules.txt
├── obfuscation-rules.txt
├── LICENSE
├── .gitignore
├── hvigorfile.ts
├── oh-package-lock.json5
├── src/
│   ├── main/
│   │   ├── module.json5              (10 lines -- HAR module config, routerMap reference)
│   │   ├── ets/
│   │   │   ├── pages/
│   │   │   │   ├── MinePage.ets       (200 lines -- **main UI**)
│   │   │   │   ├── HistoryPage.ets
│   │   │   │   ├── MarkPage.ets
│   │   │   │   ├── LikePage.ets
│   │   │   │   ├── MyComment.ets
│   │   │   │   ├── MessageSystemPage.ets
│   │   │   │   ├── MessageSingleCommentList.ets
│   │   │   │   ├── MessageIMListPage.ets
│   │   │   │   ├── MessageIMChatPage.ets
│   │   │   │   ├── MyCachePage.ets
│   │   │   │   ├── CachedPage.ets
│   │   │   │   └── CachingPage.ets
│   │   │   ├── viewmodels/
│   │   │   │   ├── MineVM.ets          (76 lines -- **main ViewModel**)
│   │   │   │   ├── HistoryVM.ets
│   │   │   │   ├── MarkVM.ets
│   │   │   │   ├── LikeVM.ets
│   │   │   │   ├── MyCommentVM.ets
│   │   │   │   ├── MyCacheVM.ets
│   │   │   │   ├── MessageSystemVM.ets
│   │   │   │   ├── MessageSingleCommentVM.ets
│   │   │   │   ├── MessageIMListVM.ets
│   │   │   │   ├── MessageIMChatVM.ets
│   │   │   │   ├── CachingViewModel.ets
│   │   │   │   └── CachedViewModel.ets
│   │   │   ├── constants/
│   │   │   │   └── Constants.ets       (41 lines -- mineGridList, WebIdMap)
│   │   │   ├── types/
│   │   │   │   └── Types.ets           (50 lines -- MineGridItem, MineMsgMenuType, etc.)
│   │   │   ├── components/
│   │   │   │   ├── SetReadIcon.ets
│   │   │   │   ├── MessageItem.ets
│   │   │   │   ├── IMItem.ets
│   │   │   │   ├── CommentSub.ets
│   │   │   │   └── CommentRoot.ets
│   │   │   └── common/
│   │   │       └── ObservedModel.ets
│   │   └── resources/
│   │       ├── base/
│   │       │   ├── profile/
│   │       │   │   └── route_map.json  (59 lines -- 10 named routes)
│   │       │   ├── element/
│   │       │   │   ├── string.json
│   │       │   │   ├── float.json
│   │       │   │   └── color.json
│   │       │   └── media/              (various icons)
│   │       ├── dark/media/             (dark-mode icons)
│   │       └── rawfile/chat.html
│   ├── ohosTest/
│   │   ├── module.json5
│   │   └── ets/test/
│   │       ├── Ability.test.ets
│   │       └── List.test.ets
│   └── test/
│       ├── LocalUnit.test.ets
│       └── List.test.ets
```

---

## 2. MinePage.ets -- FULL CONTENTS (200 lines)

**File:** `C:\Users\HW\Desktop\one2many\CaseWindowAndDirectionLandscape\features\business_mine\src\main\ets\pages\MinePage.ets`

```typescript
  1: import { CircleShape } from '@kit.ArkUI';
  2: import { CommonConstants, RouterMap, RouterUtils } from 'lib_common';
  3: import { NavHeaderBar } from 'lib_widget';
  4: import { SettingCard } from 'business_setting';
  5: import { mineGridList } from '../constants/Constants';
  6: import { MineGridItem } from '../types/Types';
  7: import { MineViewModel } from '../viewmodels/MineVM';
  8: 
  9: @Builder
 10: export function MinePageBuilder() {
 11:   MinePage()
 12: }
 13: 
 14: @ComponentV2
 15: struct MinePage {
 16:   @Local vm: MineViewModel = new MineViewModel();
 17: 
 18:   build() {
 19:     NavDestination() {
 20:       Column() {
 21:         NavHeaderBar({
 22:           title: '我的',
 23:           isSubTitle: false,
 24:         })
 25:         Scroll() {
 26:           Column({ space: CommonConstants.SPACE_M }) {
 27:             this.loginCard()
 28:             this.gridCard()
 29:             this.listCard()
 30:           }
 31:         }
 32:         .layoutWeight(1)
 33:         .align(Alignment.Top)
 34:         .scrollBar(BarState.Off)
 35:         .edgeEffect(EdgeEffect.Spring, { alwaysEnabled: true })
 36:         .padding({
 37:           left: CommonConstants.PADDING_PAGE,
 38:           right: CommonConstants.PADDING_PAGE,
 39:           top: CommonConstants.SPACE_M,
 40:         })
 41:       }
 42:       .width(CommonConstants.FULL_PERCENT)
 43:       .height(CommonConstants.FULL_PERCENT)
 44:     }
 45:     .hideTitleBar(true)
 46:     .backgroundColor($r('sys.color.background_secondary'))
 47:   }
 48: 
 49:   @Builder
 50:   loginCard() {
 51:     Column() {
 52:       if (this.vm.userInfoModel.isLogin) {
 53:         Column() {
 54:           Row({ space: CommonConstants.SPACE_L }) {
 55:             Image(this.vm.userIcon)
 56:               .width($r('app.float.user_icon_width'))
 57:               .height($r('app.float.user_icon_width'))
 58:               .clipShape(new CircleShape({ width: 48, height: 48 }))
 59:               .draggable(false)
 60:             Column({ space: CommonConstants.SPACE_XXS }) {
 61:               Text(this.vm.userInfoModel.authorNickName)
 62:                 .fontSize(18 * this.vm.settingInfo.fontSizeRatio)
 63:                 .fontColor($r('sys.color.font_primary'))
 64:                 .fontWeight(FontWeight.Medium)
 65:               Row({ space: CommonConstants.SPACE_XS }) {
 66:                 Text('uid')
 67:                   .fontSize(12 * this.vm.settingInfo.fontSizeRatio)
 68:                   .fontColor($r('sys.color.font_secondary'))
 69:                 Text(this.vm.userInfoModel.authorUid)
 70:                   .fontSize(12 * this.vm.settingInfo.fontSizeRatio)
 71:                   .fontColor($r('sys.color.font_secondary'))
 72:               }
 73:             }
 74:             .layoutWeight(1)
 75:             .alignItems(HorizontalAlign.Start)
 76: 
 77:             Image($r('app.media.ic_right'))
 78:               .width($r('app.float.arrow_right_w'))
 79:               .draggable(false)
 80:           }
 81:           .borderRadius($r('app.float.large_radius'))
 82:           .padding(CommonConstants.PADDING_S)
 83:           .stateStyles({
 84:             normal: this.normalStyles,
 85:             pressed: this.pressedStyles,
 86:           })
 87:           .onClick(() => {
 88:             RouterUtils.pushPathByName(RouterMap.SETTING_PERSONAL);
 89:           })
 90:         }
 91: 
 92:       } else {
 93:         Row({ space: CommonConstants.SPACE_L }) {
 94:           Image($r('app.media.ic_user_unlogin'))
 95:             .width($r('app.float.user_icon_width'))
 96:             .draggable(false)
 97:           Column({ space: CommonConstants.SPACE_XXS }) {
 98:             Text('点击登录')
 99:               .fontSize(18 * this.vm.settingInfo.fontSizeRatio)
100:               .fontColor($r('sys.color.font_primary'))
101:               .fontWeight(FontWeight.Medium)
102: 
103:             Text('登录后享受更多服务')
104:               .fontSize(12 * this.vm.settingInfo.fontSizeRatio)
105:               .fontColor($r('sys.color.font_primary'))
106:           }
107:           .layoutWeight(1)
108:           .alignItems(HorizontalAlign.Start)
109: 
110:           Image($r('app.media.ic_right'))
111:             .width($r('app.float.arrow_right_w'))
112:             .draggable(false)
113:         }
114:         .borderRadius($r('app.float.large_radius'))
115:         .padding(CommonConstants.PADDING_S)
116:         .stateStyles({
117:           normal: this.normalStyles,
118:           pressed: this.pressedStyles,
119:         })
120:         .onClick(() => {
121:           this.vm.jumpLogin();
122:         })
123:       }
124: 
125:     }
126:     .backgroundColor($r('sys.color.comp_background_primary'))
127:     .width(CommonConstants.FULL_PERCENT)
128:     .padding(CommonConstants.PADDING_XS)
129:     .borderRadius($r('app.float.large_radius'))
130:   }
131: 
132:   @Builder
133:   gridCard() {
134:     Column() {
135:       Grid() {
136:         ForEach(mineGridList, (v: MineGridItem) => {
137:           GridItem() {
138:             Column() {
139:               Image(v.icon)
140:                 .width($r('app.float.grid_icon_width'))
141:                 .height($r('app.float.grid_icon_width'))
142:                 .draggable(false)
143:               Text(v.label)
144:                 .fontSize(11 * this.vm.settingInfo.fontSizeRatio)
145:                 .fontColor($r('sys.color.font_primary'))
146:             }
147:             .height(CommonConstants.FULL_PERCENT)
148:             .justifyContent(FlexAlign.SpaceBetween)
149:           }
150:           .borderRadius($r('app.float.large_radius'))
151:           .stateStyles({
152:             normal: this.normalStyles,
153:             pressed: this.pressedStyles,
154:           })
155:           .padding({
156:             top: CommonConstants.PADDING_L,
157:             bottom: CommonConstants.PADDING_L,
158:             left: CommonConstants.PADDING_XS,
159:             right: CommonConstants.PADDING_XS,
160:           })
161:           .onClick(() => {
162:             this.vm.gridClick(v);
163:           })
164:         }, (v: MineGridItem) => v.label as string)
165:       }
166:       .width(CommonConstants.FULL_PERCENT)
167:       .height(76)
168:       .columnsTemplate('1fr 1fr 1fr 1fr')
169:     }
170:     .padding({
171:       top: CommonConstants.PADDING_XS,
172:       bottom: CommonConstants.PADDING_XS,
173:       left: CommonConstants.PADDING_XS,
174:       right: CommonConstants.PADDING_XS,
175:     })
176:     .backgroundColor($r('sys.color.comp_background_primary'))
177:     .borderRadius($r('app.float.large_radius'))
178:   }
179: 
180:   @Builder
181:   listCard() {
182:     Column({ space: CommonConstants.SPACE_M }) {
183:       SettingCard({
184:         list: this.vm.serviceList,
185:       })
186:     }
187:     .margin({ top: CommonConstants.PADDING_XS })
188:     .alignItems(HorizontalAlign.Start)
189:   }
190: 
191:   @Styles
192:   normalStyles() {
193:     .backgroundColor($r('sys.color.comp_background_primary'))
194:   }
195: 
196:   @Styles
197:   pressedStyles(): void {
198:     .backgroundColor($r('sys.color.interactive_pressed'))
199:   }
200: }
```

### MinePage Structure Summary:
- **Lines 1-7:** Imports from `@kit.ArkUI`, `lib_common`, `lib_widget`, `business_setting`, local constants, types, and ViewModel.
- **Lines 9-12:** `@Builder MinePageBuilder()` -- exported builder for the page router.
- **Lines 14-200:** `@ComponentV2 struct MinePage`
  - **Lines 49-130 `loginCard()`** -- Shows logged-in user info (avatar, nickname, uid, arrow) or "点击登录" prompt.
  - **Lines 132-178 `gridCard()`** -- 4-column grid of shortcuts (播放历史, 我的收藏, 我的缓存, 我的点赞).
  - **Lines 180-189 `listCard()`** -- `SettingCard` from `business_setting` rendering 4 service items.
  - **Lines 191-198:** Normal/pressed `@Styles`.

---

## 3. MineVM.ets -- FULL CONTENTS (76 lines)

**File:** `C:\Users\HW\Desktop\one2many\CaseWindowAndDirectionLandscape\features\business_mine\src\main\ets\viewmodels\MineVM.ets`

```typescript
  1: import { BaseViewModel, RouterMap, RouterUtils } from 'lib_common';
  2: import { SettingItem } from 'business_setting';
  3: import { MineGridItem } from '../types/Types';
  4: import { promptAction } from '@kit.ArkUI';
  5: 
  6: @ObservedV2
  7: export class MineViewModel extends BaseViewModel {
  8:   @Trace feedbackItem: SettingItem = new SettingItem({
  9:     icon: $r('app.media.my_suggest'),
 10:     label: '意见反馈',
 11:     routerName: RouterMap.FEEDBACK_PAGE,
 12:     routerParams: {
 13:       windowTopPadding: this.windowModel.windowTopPadding,
 14:       windowBottomPadding: this.windowModel.windowBottomPadding,
 15:       fontSizeRatio: this.settingInfo.fontSizeRatio,
 16:     } as ESObject,
 17:   });
 18:   serviceList: SettingItem[] = [
 19:     new SettingItem({
 20:       icon: $r('app.media.ic_message'),
 21:       label: '我的评论',
 22:       routerName: RouterMap.MY_COMMENT,
 23:       onClick: () => {
 24:         if (this.userInfoModel.isLogin) {
 25:           RouterUtils.pushPathByName(RouterMap.MY_COMMENT);
 26:         } else {
 27:           promptAction.showToast({ message: '请先登录' });
 28:         }
 29:       },
 30:     }),
 31:     new SettingItem({
 32:       icon: $r('app.media.my'),
 33:       label: '消息中心',
 34:       // routerName: RouterMap. RouterMap.MINE_MSG_SYSTEM,
 35:       onClick: () => {
 36:         if (this.userInfoModel.isLogin) {
 37:           RouterUtils.pushPathByName(RouterMap.MINE_MSG_SYSTEM);
 38:         } else {
 39:           promptAction.showToast({ message: '请先登录' });
 40:         }
 41:       },
 42:     }),
 43:     this.feedbackItem,
 44:     new SettingItem({
 45:       icon: $r('app.media.ic_public_setting'),
 46:       label: '我的设置',
 47:       routerName: RouterMap.SETTING_PAGE,
 48:     }),
 49:   ];
 50: 
 51:   @Computed
 52:   get userIcon() {
 53:     return this.userInfoModel.authorIcon || $r('app.media.ic_user_default');
 54:   }
 55: 
 56:   @Monitor('settingInfo.fontSizeRatio')
 57:   onFontRatioChange() {
 58:     this.feedbackItem.routerParams = {
 59:       windowTopPadding: this.windowModel.windowTopPadding,
 60:       windowBottomPadding: this.windowModel.windowBottomPadding,
 61:       fontSizeRatio: this.settingInfo.fontSizeRatio,
 62:     } as ESObject
 63:   }
 64: 
 65:   jumpLogin() {
 66:     RouterUtils.pushPathByName(RouterMap.HUAWEI_LOGIN_PAGE);
 67:   }
 68: 
 69:   jumpProfile() {
 70:     RouterUtils.pushPathByName(RouterMap.PROFILE_HOME);
 71:   }
 72: 
 73:   gridClick(v: MineGridItem) {
 74:     RouterUtils.pushPathByName(v.routerName);
 75:   }
 76: }
```

### MineVM Key Details:
- **Line 7:** Extends `BaseViewModel` from `lib_common`.
- **Lines 8-17:** `@Trace feedbackItem` -- "意见反馈" configured with routerParams.
- **Lines 18-49:** `serviceList` array of 4 `SettingItem`s:
  1. 我的评论 (MY_COMMENT) -- login-gated, shows toast if not logged in.
  2. 消息中心 (MINE_MSG_SYSTEM) -- login-gated, shows toast if not logged in.
  3. 意见反馈 (FEEDBACK_PAGE) -- always accessible, reuses `this.feedbackItem`.
  4. 就的设置 (SETTING_PAGE) -- always accessible.
- **Lines 51-54:** `@Computed get userIcon()` -- returns author avatar or default icon.
- **Lines 56-63:** `@Monitor` on `settingInfo.fontSizeRatio` -- updates `feedbackItem.routerParams`.
- **Lines 65-67:** `jumpLogin()` -- navigates to `HUAWEI_LOGIN_PAGE`.
- **Lines 69-71:** `jumpProfile()` -- navigates to `PROFILE_HOME` (unused in current UI).
- **Lines 73-75:** `gridClick(v)` -- navigates to the routerName stored in the grid item.

### Inherited from BaseViewModel (C:\Users\HW\Desktop\one2many\CaseWindowAndDirectionLandscape\commons\lib_common\src\main\ets\utils\BaseViewModel.ets):

```typescript
  1: import { AppStorageV2, PersistenceV2 } from '@kit.ArkUI';
  2: import { TabModel } from '../models/TabModel';
  3: import { UserInfoModel } from '../models/UserInfoModel';
  4: import { WindowModel } from '../models/WindowModel';
  5: import { SettingModel } from '../models/SettingModel';
  6: import { NavRouteModel } from '../models/NavRouteModel';
  7: import { WindowStageModel } from '../models/WindowStageModel';
  8: import { BreakpointModel } from '../models/BreakpointModel';
  9: import { NetworkModel } from '../models/NetworkModel';
 10:
 11: /**
 12:  * All ViewModels' base class, supports UI dynamic observation
 13:  */
 14: @ObservedV2
 15: export abstract class BaseViewModel {
 16:   @Trace windowModel: WindowModel = AppStorageV2.connect(WindowModel, () => new WindowModel())!;
 17:   @Trace userInfoModel: UserInfoModel = PersistenceV2.connect(UserInfoModel, () => new UserInfoModel())!;
 18:   @Trace tabModel: TabModel = AppStorageV2.connect(TabModel, () => new TabModel())!;
 19:   @Trace navRouteModel: NavRouteModel = AppStorageV2.connect(NavRouteModel, () => new NavRouteModel())!;
 20:   @Trace settingInfo: SettingModel = PersistenceV2.connect(SettingModel, () => new SettingModel())!;
 21:   @Trace windowStageModel: WindowStageModel = AppStorageV2.connect(WindowStageModel, () => new WindowStageModel())!;
 22:   @Trace breakPointModel: BreakpointModel = AppStorageV2.connect(BreakpointModel, () => new BreakpointModel())!;
 23:   @Trace networkModel: NetworkModel = AppStorageV2.connect(NetworkModel, () => NetworkModel.getInstance())!;
 24: }
```

BaseViewModel provides 8 reactive models:
- `windowModel` (WindowModel) -- window padding/insets
- `userInfoModel` (UserInfoModel) -- login state, authorNickName, authorUid, authorIcon, isLogin
- `tabModel` (TabModel) -- selectedIndex, tabHeight, showTabBar
- `navRouteModel` (NavRouteModel)
- `settingInfo` (SettingModel) -- fontSizeRatio, teenagersSwitch
- `windowStageModel` (WindowStageModel)
- `breakPointModel` (BreakpointModel)
- `networkModel` (NetworkModel)

---

## 4. IndexPage.ets -- FULL CONTENTS (75 lines)

**File:** `C:\Users\HW\Desktop\one2many\CaseWindowAndDirectionLandscape\products\phone\src\main\ets\pages\IndexPage.ets`

```typescript
  1: import { CommonConstants } from 'lib_common';
  2: import { HomePageBuilder } from 'business_home';
  3: import { MinePageBuilder } from 'business_mine';
  4: import { CustomTabBar } from '../components/CustomTabBar';
  5: import { IndexPageViewModel } from '../viewmodels/IndexPageVM';
  6: 
  7: /**
  8:  * index page
  9:  */
 10: @Builder
 11: export function IndexPageBuilder() {
 12:   IndexPage()
 13: }
 14: 
 15: @ComponentV2
 16: struct IndexPage {
 17:   @Local vm: IndexPageViewModel = new IndexPageViewModel();
 18:   @Provider() selectedIndex: number = 0;
 19: 
 20:   aboutToAppear(): void {
 21:     this.vm.refreshUserInfo();
 22:   }
 23: 
 24:   @Monitor('selectedIndex')
 25:   onChangeTabIndex() {
 26:     this.vm.tabModel.selectedIndex = this.selectedIndex;
 27:   }
 28: 
 29:   build() {
 30:     NavDestination() {
 31:       Stack({ alignContent: Alignment.Bottom }) {
 32:         Tabs({ index: $$this.selectedIndex }) {
 33:           TabContent() {
 34:             HomePageBuilder()
 35:           }
 36:           .padding({
 37:             bottom: this.vm.tabPaddingBottom
 38:           })
 39: 
 40:           TabContent() {
 41:             MinePageBuilder()
 42:           }
 43:           .padding({
 44:             bottom: this.vm.tabPaddingBottom
 45:           })
 46:         }
 47:         .width(CommonConstants.FULL_PERCENT)
 48:         .barHeight(0)
 49:         .scrollable(false)
 50:         .onChange((index) => {
 51:           this.selectedIndex = index;
 52:         })
 53: 
 54:         CustomTabBar({
 55:           fontSizeRatio: this.vm.settingInfo.fontSizeRatio,
 56:         })
 57:           .translate({ x: 0, y: this.vm.translateY })
 58:           .animation({ duration: 200, curve: Curve.EaseInOut })
 59:           .onAreaChange((ov: Area, nv: Area) => {
 60:             this.vm.tabPaddingBottom = nv.height;
 61:             this.vm.tabModel.tabHeight = nv.height
 62:           })
 63:       }
 64:       .height(CommonConstants.FULL_PERCENT)
 65:       .width(CommonConstants.FULL_PERCENT)
 66:     }
 67:     .hideTitleBar(true)
 68:     .onReady((context: NavDestinationContext) => {
 69:       this.vm.onReady(context);
 70:     })
 71:     .onBackPressed(() => {
 72:       return this.vm.onBackPressed();
 73:     })
 74:   }
 75: }
```

### Key Observations:
- **Line 3:** Imports `MinePageBuilder` from `business_mine`.
- **Line 40-45:** Second `TabContent` (tab index 1) renders `MinePageBuilder()`.
- Uses `@Provider() selectedIndex` to sync tab state with `CustomTabBar`.
- `IndexPageViewModel` handles user info refresh, tab bar show/hide animation, and back-press logic.

---

## 5. CustomTabBar.ets -- FULL CONTENTS (43 lines)

**File:** `C:\Users\HW\Desktop\one2many\CaseWindowAndDirectionLandscape\products\phone\src\main\ets\components\CustomTabBar.ets`

```typescript
  1: import { AppStorageV2 } from '@kit.ArkUI';
  2: import { CommonConstants, TabModel, WindowModel } from 'lib_common';
  3: import { TabBarItem, TabBarType, TABS_INFO } from '../common/Constants';
  4: 
  5: @ComponentV2
  6: export struct CustomTabBar {
  7:   @Param fontSizeRatio: number = 0;
  8:   @Consumer() selectedIndex: number = TabBarType.HOME;
  9:   windowModel: WindowModel = AppStorageV2.connect(WindowModel, () => new WindowModel())!;
 10:   tabModel: TabModel = AppStorageV2.connect(TabModel, () => new TabModel())!;
 11: 
 12:   getTabColor(id: number): ResourceColor {
 13:     if (this.selectedIndex === id) {
 14:       return '#FFFD603E'
 15:     }
 16:     return $r('sys.color.font_tertiary')
 17:   }
 18: 
 19:   build() {
 20:     Row() {
 21:       ForEach(TABS_INFO, (item: TabBarItem) => {
 22:         Column({ space: CommonConstants.SPACE_XS }) {
 23:           Image((this.selectedIndex === item.id ? item.selectIcon : item.activeIcon))
 24:             .width($r('app.float.normal_img_size'))
 25:             .draggable(false)
 26:             .fillColor(this.getTabColor(item.id))
 27:             .objectFit(ImageFit.Contain)
 28:           Text(item.title)
 29:             .fontSize(10 * this.fontSizeRatio)
 30:             .fontColor(this.getTabColor(item.id))
 31:         }
 32:         .layoutWeight(1)
 33:         .padding({ top: CommonConstants.PADDING_XS, bottom: CommonConstants.PADDING_XS })
 34:         .onClick(() => {
 35:           this.selectedIndex = item.id;
 36:         })
 37:       }, (v: TabBarItem) => v.id.toString())
 38:     }
 39:     .backgroundColor($r('sys.color.background_primary'))
 40:     .width(CommonConstants.FULL_PERCENT)
 41:     .padding({ bottom: this.windowModel.windowBottomPadding })
 42:   }
 43: }
```

- Iterates over `TABS_INFO` from phone Constants (which includes "首页" and "我的").
- Clicking sets `this.selectedIndex` which is `@Consumer` from IndexPage's `@Provider`.

---

## 6. Constants.ets (phone) -- FULL CONTENTS (46 lines)

**File:** `C:\Users\HW\Desktop\one2many\CaseWindowAndDirectionLandscape\products\phone\src\main\ets\common\Constants.ets`

```typescript
  1: import { RouterMap } from 'lib_common';
  2: 
  3: export interface TabBarItem {
  4:   id: TabBarType;
  5:   title: ResourceStr;
  6:   activeIcon: ResourceStr;
  7:   selectIcon: ResourceStr;
  8: }
  9: 
 10: export enum TabBarType {
 11:   HOME = 0,
 12:   MINE
 13: }
 14: 
 15: export const TABS_INFO: TabBarItem[] = [
 16:   {
 17:     id: TabBarType.HOME,
 18:     title: '首页',
 19:     activeIcon: $r('app.media.ic_tab_home'),
 20:     selectIcon: $r('app.media.tab_home'),
 21:   },
 22:   {
 23:     id: TabBarType.MINE,
 24:     title: '我的',
 25:     activeIcon: $r('app.media.ic_tab_mine'),
 26:     selectIcon: $r('app.media.face_smiling'),
 27:   },
 28: ]
 29: 
 30: /**
 31:  * Pages requiring login
 32:  */
 33: export const REQUIRE_LOGIN_PAGE_LIST: RouterMap[] = [
 34:   RouterMap.MINE_MARK_PAGE,
 35:   RouterMap.MINE_LIKE_PAGE,
 36:   RouterMap.FEEDBACK_PAGE,
 37:   RouterMap.MINE_MSG_IM_CHAT,
 38:   RouterMap.MINE_MSG_IM_CHAT,
 39: ];
 40: 
 41: export const SOURCE_FORM_CARD: string = 'FormCard';
 42: 
 43: export const NEWS_DETAIL_PAGE: string = 'NewsDetailPage';
 44: 
 45: export const DOWNLOAD_TASK_LIST: string = 'DownloadTaskList';
 46: ```

---

## 7. build-profile.json5 (business_mine) -- FULL CONTENTS (31 lines)

**File:** `C:\Users\HW\Desktop\one2many\CaseWindowAndDirectionLandscape\features\business_mine\build-profile.json5`

```json5
  1: {
  2:   "apiType": "stageMode",
  3:   "buildOption": {
  4:   },
  5:   "buildOptionSet": [
  6:     {
  7:       "name": "release",
  8:       "arkOptions": {
  9:         "obfuscation": {
 10:           "ruleOptions": {
 11:             "enable": false,
 12:             "files": [
 13:               "./obfuscation-rules.txt"
 14:             ]
 15:           },
 16:           "consumerFiles": [
 17:             "./consumer-rules.txt"
 18:           ]
 19:         }
 20:       },
 21:     },
 22:   ],
 23:   "targets": [
 24:     {
 25:       "name": "default"
 26:     },
 27:     {
 28:       "name": "ohosTest"
 29:     }
 30:   ]
 31: }
```

---

## 8. oh-package.json5 (business_mine) -- FULL CONTENTS (18 lines)

**File:** `C:\Users\HW\Desktop\one2many\CaseWindowAndDirectionLandscape\features\business_mine\oh-package.json5`

```json5
  1: {
  2:   "name": "business_mine",
  3:   "version": "1.0.0",
  4:   "description": "Please describe the basic information.",
  5:   "main": "Index.ets",
  6:   "author": "",
  7:   "license": "Apache-2.0",
  8:   "dependencies": {
  9:     "@hw-agconnect/fast-web": "1.0.1",
 10:     "lib_common": "file:../../commons/lib_common",
 11:     "lib_widget": "file:../../commons/lib_widget",
 12:     "lib_account": "file:../../commons/lib_account",
 13:     "lib_video_api": "file:../../commons/lib_video_api",
 14:     "module_imagepreview": "file:../../components/module_imagepreview",
 15:     "business_setting": "file:../business_setting",
 16:     "video_interaction": "file:../../components/video_interaction"
 17:   }
 18: }
```

### Direct dependencies used by MinePage/MineVM:
- **lib_common** (line 10) -- BaseViewModel, RouterMap, RouterUtils, CommonConstants
- **lib_widget** (line 11) -- NavHeaderBar
- **business_setting** (line 15) -- SettingCard, SettingItem
- **lib_account** (line 12) -- indirectly via BaseViewModel->AccountApi (used in IndexPageVM, not MineVM directly)
- **@hw-agconnect/fast-web** (line 9) -- HUAWEI AGC cloud services
- **lib_video_api** (line 13) -- shared video API
- **module_imagepreview** (line 14) -- image preview component
- **video_interaction** (line 16) -- comment/like/share components

---

## 9. module.json5 (business_mine) -- FULL CONTENTS (10 lines)

**File:** `C:\Users\HW\Desktop\one2many\CaseWindowAndDirectionLandscape\features\business_mine\src\main\module.json5`

```json5
  1: {
  2:   "module": {
  3:     "name": "business_mine",
  4:     "type": "har",
  5:     "routerMap": "$profile:route_map",
  6:     "deviceTypes": [
  7:       "default"
  8:     ]
  9:   }
 10: }
```

Module type is `har` (Harmony Archive). The router map is defined in `resources/base/profile/route_map.json`.

---

## 10. route_map.json (business_mine) -- FULL CONTENTS (59 lines)

**File:** `C:\Users\HW\Desktop\one2many\CaseWindowAndDirectionLandscape\features\business_mine\src\main\resources\base\profile\route_map.json`

```json
  1: {
  2:   "routerMap": [
  3:     {
  4:       "name": "MinePage",
  5:       "pageSourceFile": "src/main/ets/pages/MinePage.ets",
  6:       "buildFunction": "MinePageBuilder"
  7:     },
  8:     {
  9:       "name": "HistoryPage",
 10:       "pageSourceFile": "src/main/ets/pages/HistoryPage.ets",
 11:       "buildFunction": "HistoryPageBuilder"
 12:     },
 13:     {
 14:       "name": "MarkPage",
 15:       "pageSourceFile": "src/main/ets/pages/MarkPage.ets",
 16:       "buildFunction": "MarkPageBuilder"
 17:     },
 18:     {
 19:       "name": "LikePage",
 20:       "pageSourceFile": "src/main/ets/pages/LikePage.ets",
 21:       "buildFunction": "LikePageBuilder"
 22:     },
 23:     {
 24:       "name": "MyComment",
 25:       "pageSourceFile": "src/main/ets/pages/MyComment.ets",
 26:       "buildFunction": "MyCommentBuilder"
 27:     },
 28:     {
 29:       "name": "MessageSingleCommentList",
 30:       "pageSourceFile": "src/main/ets/pages/MessageSingleCommentList.ets",
 31:       "buildFunction": "MsgSingleCommentListBuilder"
 32:     },
 33:     {
 34:       "name": "MessageIMChatPage",
 35:       "pageSourceFile": "src/main/ets/pages/MessageIMChatPage.ets",
 36:       "buildFunction": "MsgIMChatPageBuilder"
 37:     },
 38:     {
 39:       "name": "MessageSystemPage",
 40:       "pageSourceFile": "src/main/ets/pages/MessageSystemPage.ets",
 41:       "buildFunction": "MsgSystemPageBuilder"
 42:     },
 43:     {
 44:       "name": "MyCachePage",
 45:       "pageSourceFile": "src/main/ets/pages/MyCachePage.ets",
 46:       "buildFunction": "MyCachePageBuilder"
 47:     },
 48:     {
 49:       "name": "CachedPage",
 50:       "pageSourceFile": "src/main/ets/pages/CachedPage.ets",
 51:       "buildFunction": "CachedPageBuilder"
 52:     },
 53:     {
 54:       "name": "CachingPage",
 55:       "pageSourceFile": "src/main/ets/pages/CachingPage.ets",
 56:       "buildFunction": "CachingPageBuilder"
 57:     }
 58:   ]
 59: }
```

All 10 routes (plus MinePage = 11 total) registered in business_mine's router map. Each one points to a page component and its builder function.

---

## 11. Index.ets (business_mine) -- FULL CONTENTS (1 line)

**File:** `C:\Users\HW\Desktop\one2many\CaseWindowAndDirectionLandscape\features\business_mine\Index.ets`

```typescript
export { MinePageBuilder } from './src/main/ets/pages/MinePage';
```

Only ONE public export from the entire business_mine module.

---

## 12. Constants.ets (business_mine) -- FULL CONTENTS (41 lines)

**File:** `C:\Users\HW\Desktop\one2many\CaseWindowAndDirectionLandscape\features\business_mine\src\main\ets\constants\Constants.ets`

```typescript
  1: import { RouterMap } from 'lib_common';
  2: import { IMineMsgMenuItem, MineGridItem, MineMsgMenuType } from '../types/Types';
  3: 
  4: export const mineGridList: MineGridItem[] = [
  5:   {
  6:     icon: $r('app.media.my_list'),
  7:     label: '播放历史',
  8:     routerName: RouterMap.MINE_HISTORY_PAGE,
  9:   },
 10:   {
 11:     icon: $r('app.media.my_celect'),
 12:     label: '我的收藏',
 13:     routerName: RouterMap.MINE_MARK_PAGE,
 14:   },
 15:   {
 16:     icon: $r('app.media.my_Cache'),
 17:     label: '我的缓存',
 18:     routerName: RouterMap.MINE_CACHE_PAGE,
 19:   },
 20:   {
 21:     icon: $r('app.media.my_Invoicing'),
 22:     label: '我的点赞',
 23:     routerName: RouterMap.MINE_LIKE_PAGE,
 24:   },
 25: ];
 26: 
 27: /**
 28:  * Offline WebID mapping table
 29:  */
 30: export enum WebIdMap {
 31:   ChatWebId = 'webId1',
 32: }
 33: 
 34: export class Constants {
 35:   public static readonly NEWS_IMAGE_WIDTH: number = 96;
 36:   public static readonly NEWS_IMAGE_HEIGHT: number = 72;
 37:   public static readonly NORMAL_BTN_H: number = 40;
 38:   public static readonly SMALL_BTN_W: number = 72;
 39:   public static readonly SMALL_BTN_H: number = 28;
 40: }
 41: 
```

---

## 13. Types.ets (business_mine) -- FULL CONTENTS (50 lines)

**File:** `C:\Users\HW\Desktop\one2many\CaseWindowAndDirectionLandscape\features\business_mine\src\main\ets\types\Types.ets`

```typescript
  1: import { RouterMap } from 'lib_common';
  2: 
  3: /**
  4:  * Mine GridItem type
  5:  */
  6: export interface MineGridItem {
  7:   icon: ResourceStr;
  8:   label: ResourceStr;
  9:   routerName: RouterMap;
 10: }
 11: 
 12: /**
 13:  * Message menu type
 14:  */
 15: export enum MineMsgMenuType {
 16:   Comment = 1,
 17:   IM,
 18:   Fan,
 19:   System,
 20: }
 21: 
 22: /**
 23:  * Mine message menu item
 24:  */
 25: export interface IMineMsgMenuItem {
 26:   type: MineMsgMenuType
 27:   menuIcon: ResourceStr
 28:   menuTitle: string
 29:   routerName: RouterMap
 30: }
 31: 
 32: @ObservedV2
 33: export class MineMsgMenuItem implements IMineMsgMenuItem {
 34:   @Trace type: MineMsgMenuType = MineMsgMenuType.System
 35:   @Trace menuIcon: ResourceStr = ''
 36:   @Trace menuTitle: string = ''
 37:   @Trace routerName: RouterMap = RouterMap.INDEX_PAGE
 38:   @Trace routerOnPop: () => void = () => {}
 39:   @Trace latestNews: ResourceStr = ''
 40:   @Trace allUnreadCount: number = 0
 41:   @Trace receiveTime: number = 0
 42: 
 43:   constructor(v: IMineMsgMenuItem) {
 44:     this.type = v.type;
 45:     this.menuIcon = v.menuIcon;
 46:     this.menuTitle = v.menuTitle;
 47:     this.routerName = v.routerName;
 48:   }
 49: }
 50: 
```

---

## 14. RouterMap.ets (lib_common) -- FULL CONTENTS (49 lines)

**File:** `C:\Users\HW\Desktop\one2many\CaseWindowAndDirectionLandscape\commons\lib_common\src\main\ets\constants\RouterMap.ets`

```typescript
  1: export enum RouterMap {
  2:   // phone module
  3:   INDEX_PAGE = 'IndexPage',
  4:   START_PAGE = 'StartPage',
  5:   MINE_PAGE = 'MinePage',
  6:   // home module
  7:   HOME_PAGE = 'HomePage',
  8:   ALL_PAGE = 'ALLPage',
  9:   MORE_PAGE = 'MorePage',
 10:   NEWS_SEARCH = 'NewsSearch',
 11:   // play module
 12:   PLAY_PAGE = 'PlayPage',
 13:   SCREEN_MIRRORING_PAGE = 'ScreenMirroringPage',
 14:   // account module
 15:   HUAWEI_LOGIN_PAGE = 'HuaweiLoginPage',
 16:   OTHER_LOGIN_PAGE = 'OtherLoginPage',
 17:   PROTOCOL_WEBVIEW = 'ProtocolWebView',
 18:   // mine module
 19:   MINE_MARK_PAGE = 'MarkPage',
 20:   MINE_LIKE_PAGE = 'LikePage',
 21:   MINE_HISTORY_PAGE = 'HistoryPage',
 22:   MINE_CACHE_PAGE = 'MyCachePage',
 23:   MINE_CACHED_PAGE = 'CachedPage',
 24:   MINE_CACHING_PAGE = 'CachingPage',
 25:   MY_COMMENT = 'MyComment',
 26:   MINE_MSG_COMMENT_DETAIL = 'MessageSingleCommentList',
 27:   MINE_MSG_FANS = 'MessageFansPage',
 28:   MINE_MSG_IM = 'MessageIMPage',
 29:   MINE_MSG_SYSTEM = 'MessageSystemPage',
 30:   MINE_MSG_IM_CHAT = 'MessageIMChatPage',
 31:   // settings module
 32:   NOTIFICATION_PAGE = 'NotificationSettings',
 33:   SETTING_PAGE = 'SettingPage',
 34:   LOGIN_PASSWORD = 'LoginPassword',
 35:   SETTING_PERSONAL = 'SettingPersonal',
 36:   SETTING_PHONE = 'SettingPhone',
 37:   SETTING_ACCOUNT_SECURITY = 'AccountSecurity',
 38:   SETTING_PRIVACY = 'SettingPrivacy',
 39:   SETTING_ABOUT = 'SettingAbout',
 40:   SETTING_H5 = 'SettingH5',
 41:   // profile module
 42:   PROFILE_HOME = 'PersonalHomePage',
 43:   PROFILE_WATCH = 'WatchPage',
 44:   PROFILE_FOLLOWER = 'FollowerPage',
 45:   // feedback module
 46:   FEEDBACK_PAGE = 'FeedbackPage',
 47: }
```

---

## 15. BuildProfile.ets (business_mine) -- FULL CONTENTS (17 lines)

**File:** `C:\Users\HW\Desktop\one2many\CaseWindowAndDirectionLandscape\features\business_mine\BuildProfile.ets`

```typescript
  1: /**
  2:  * Use these variables when you tailor your ArkTS code. They must be of the const type.
  3:  */
  4: export const HAR_VERSION = '1.0.0';
  5: export const BUILD_MODE_NAME = 'test';
  6: export const DEBUG = true;
  7: export const TARGET_NAME = 'default';
  8: 
  9: /**
 10:  * BuildProfile Class is used only for compatibility purposes.
 11:  */
 12: export default class BuildProfile { 
 13: 	static readonly HAR_VERSION = HAR_VERSION;
 14: 	static readonly BUILD_MODE_NAME = BUILD_MODE_NAME;
 15: 	static readonly DEBUG = DEBUG;
 16: 	static readonly TARGET_NAME = TARGET_NAME;
 17: }
```

---

## 16. SettingCard.ets (business_setting) -- FULL CONTENTS (158 lines)

**File:** `C:\Users\HW\Desktop\one2many\CaseWindowAndDirectionLandscape\features\business_setting\src\main\ets\components\SettingCard.ets`

This is the reusable list component used by MinePage's `listCard()`. It renders a list of `SettingItem` objects with icon, label, and routing/click behavior.

---

## 17. IndexPageVM.ets -- FULL CONTENTS (45 lines)

**File:** `C:\Users\HW\Desktop\one2many\CaseWindowAndDirectionLandscape\products\phone\src\main\ets\viewmodels\IndexPageVM.ets`

```typescript
  1: import { AppStorageV2, promptAction } from '@kit.ArkUI';
  2: import { BaseViewModel } from 'lib_common';
  3: import { AccountApi } from 'lib_account';
  4: import { FormCardRouterModel } from '../common/Types';
  5: 
  6: @ObservedV2
  7: export class IndexPageViewModel extends BaseViewModel {
  8:   @Trace translateY: string | number = '';
  9:   @Trace tabPaddingBottom: Length = '';
 10:   @Trace firstBackTime: number = 0;
 11:   public pageId: number = -1;
 12:   @Trace formCardRouter: FormCardRouterModel =
 13:     AppStorageV2.connect(FormCardRouterModel, () => new FormCardRouterModel())!;
 14: 
 15:   @Monitor('tabModel.showTabBar')
 16:   onChangeShowTabBar(monitor: IMonitor) {
 17:     let isShowCustomTabBar = monitor.value()?.now as boolean
 18:     if (isShowCustomTabBar) {
 19:       this.translateY = ''
 20:     } else {
 21:       this.translateY = '100%'
 22:     }
 23:   }
 24: 
 25:   refreshUserInfo() {
 26:     new AccountApi().queryUserInfo();
 27:   }
 28: 
 29:   onReady(context: NavDestinationContext) {
 30:     if (context.pathStack.getAllPathName()?.length) {
 31:       this.pageId = context.pathStack.getAllPathName().length - 1;
 32:     }
 33:   }
 34: 
 35:   onBackPressed() {
 36:     let nowTime = Date.now();
 37:     if (nowTime - this.firstBackTime < 1500) {
 38:       return false;
 39:     } else {
 40:       this.firstBackTime = nowTime;
 41:       promptAction.showToast({ message: '再按一次退出' });
 42:       return true;
 43:     }
 44:   }
 45: }
```

---

## 18. COMPLETE DEPENDENCY GRAPH

### Who references business_mine / MinePage / MinePageBuilder:

```
products/phone/src/main/ets/pages/IndexPage.ets
  Line 3:   import { MinePageBuilder } from 'business_mine';
  Line 41:  MinePageBuilder()                    <-- renders as TabContent[1]

products/phone/oh-package.json5
  Line 15:  "business_mine": "file:../../features/business_mine",

features/business_mine/Index.ets
  Line 1:   export { MinePageBuilder }           <-- the only public export
```

### Who MinePage imports (7 imports):

```
@kit.ArkUI             -> CircleShape
lib_common             -> CommonConstants, RouterMap, RouterUtils
lib_widget             -> NavHeaderBar
business_setting       -> SettingCard
./constants/Constants  -> mineGridList
./types/Types          -> MineGridItem
./viewmodels/MineVM    -> MineViewModel
```

### Who MineVM imports (4 imports):

```
lib_common             -> BaseViewModel, RouterMap, RouterUtils
business_setting       -> SettingItem
./types/Types          -> MineGridItem
@kit.ArkUI             -> promptAction
```

### MineVM inherits from BaseViewModel (lib_common) which provides:

```
windowModel: WindowModel          (AppStorageV2.connect)
userInfoModel: UserInfoModel      (PersistenceV2.connect)
tabModel: TabModel                (AppStorageV2.connect)
navRouteModel: NavRouteModel      (AppStorageV2.connect)
settingInfo: SettingModel         (PersistenceV2.connect)
windowStageModel: WindowStageModel(AppStorageV2.connect)
breakPointModel: BreakpointModel  (AppStorageV2.connect)
networkModel: NetworkModel        (AppStorageV2.connect)
```

### RouterMap enum entries referenced by Mine module:

| Enum Name          | String Value            | Used In         |
|--------------------|------------------------|-----------------|
| MINE_PAGE          | 'MinePage'             | route_map.json  |
| MINE_MARK_PAGE     | 'MarkPage'             | mineGridList    |
| MINE_LIKE_PAGE     | 'LikePage'             | mineGridList    |
| MINE_HISTORY_PAGE  | 'HistoryPage'          | mineGridList    |
| MINE_CACHE_PAGE    | 'MyCachePage'          | mineGridList    |
| MY_COMMENT         | 'MyComment'            | serviceList     |
| MINE_MSG_SYSTEM    | 'MessageSystemPage'    | serviceList     |
| FEEDBACK_PAGE      | 'FeedbackPage'         | feedbackItem    |
| SETTING_PAGE       | 'SettingPage'          | serviceList     |
| SETTING_PERSONAL   | 'SettingPersonal'      | loginCard       |
| HUAWEI_LOGIN_PAGE  | 'HuaweiLoginPage'      | jumpLogin()     |
| PROFILE_HOME       | 'PersonalHomePage'     | jumpProfile()   |

### All files referencing "MinePage", "MineVM", "MineViewModel", "business_mine" (source only, excluding build artifacts):

| File                                                                    | Lines                  |
|-------------------------------------------------------------------------|------------------------|
| products/phone/src/main/ets/pages/IndexPage.ets                         | Lines 3, 41            |
| features/business_mine/src/main/ets/pages/MinePage.ets                  | Lines 7, 10-11, 15-16  |
| features/business_mine/src/main/ets/viewmodels/MineVM.ets               | Line 7                 |
| features/business_mine/Index.ets                                        | Line 1                 |
| products/phone/src/main/ets/common/Constants.ets                        | Lines 12, 23-27        |
| commons/lib_common/src/main/ets/constants/RouterMap.ets                 | Line 5                 |
| features/business_mine/oh-package.json5                                 | Line 2                 |
| features/business_mine/src/main/module.json5                            | Line 3                 |
| products/phone/oh-package.json5                                         | Line 15                |
| build-profile.json5                                                     | Lines 61-62            |

---

## 19. WHAT TO MODIFY TO STRIP ALL MINE FUNCTIONALITY

### Files to modify:

1. **`products/phone/src/main/ets/pages/IndexPage.ets`**
   - Line 3: Remove `import { MinePageBuilder } from 'business_mine';`
   - Lines 40-45: Remove the second `TabContent` containing `MinePageBuilder()`.

2. **`products/phone/src/main/ets/common/Constants.ets`**
   - Line 12: Remove `MINE` from `TabBarType` enum.
   - Lines 22-27: Remove the "我的" tab entry from `TABS_INFO`.
   - Lines 33-39: Remove mine-related entries from `REQUIRE_LOGIN_PAGE_LIST`.

3. **`products/phone/oh-package.json5`**
   - Line 15: Remove `"business_mine": "file:../../features/business_mine"`.

4. **`build-profile.json5` (root)**
   - Lines 61-62: Remove the `business_mine` module registration.

5. **`commons/lib_common/src/main/ets/constants/RouterMap.ets`**
   - Line 5: Remove `MINE_PAGE = 'MinePage'`.
   - Lines 19-32: Remove all MINE_-prefixed entries (MINE_MARK_PAGE through MINE_MSG_IM_CHAT) and MY_COMMENT.

6. **`.hvigor/dependencyMap/dependencyMap.json5`**
   - Remove `"business_mine"` from the `"modules"` array and `"dependencyMap"` object.

7. **`features/business_mine/` directory**
   - Can be deleted entirely, or excluded from the build. The module is a HAR that is only consumed by the `phone` product.

### Total impact: 6-7 files changed + 1 directory removed.
