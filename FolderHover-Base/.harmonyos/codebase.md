# FoldedHover-BindSheet -- 半模态(BindSheet)与横竖屏适配项目分析

## 1. 项目概览

| 属性 | 值 |
|------|-----|
| **项目名称** | FoldedHover-BindSheet |
| **项目类型** | HarmonyOS (ArkTS) 折叠屏短视频演示应用 |
| **SDK版本** | 5.0.5 (API 17) |
| **设备目标** | 折叠屏手机 (Mate X系列风格) + 直板机 + 平板 |
| **核心功能** | 视频播放 + 评论系统（BindSheet半模态适配横竖屏/折叠态） |
| **入口页面** | `entry/src/main/ets/pages/Index.ets` |

---

## 2. 完整项目结构（文件树）

```
FoldedHover-BindSheet/
├── .harmonyos/
│   └── codebase.md                          # 本分析文档
├── .hvigor/                                 # 构建缓存和报告
├── .idea/                                   # IDE配置
├── AppScope/
│   ├── app.json5                            # 应用级配置 (bundleName: com.huawei.rentandbuy)
│   └── resources/base/
│       ├── element/string.json
│       └── media/app_icon.png
├── build/                                   # 构建输出
├── entry/
│   ├── build-profile.json5                  # entry模块构建配置
│   ├── src/
│   │   ├── main/
│   │   │   ├── module.json5                 # 主模块配置 (deviceTypes: ["phone"])
│   │   │   ├── ets/
│   │   │   │   ├── common/
│   │   │   │   │   ├── CommonConstants.ets           # 常量定义 (断点、播放器参数等)
│   │   │   │   │   └── utils/
│   │   │   │   │       ├── AVPlayerUtil.ets          # AVPlayer播放器工具单例
│   │   │   │   │       ├── DisplayUtil.ets           # 显示器工具 (折叠区域检测)
│   │   │   │   │       └── WindowUtil.ets            # 窗口工具单例 (方向、断点)
│   │   │   │   ├── entryability/
│   │   │   │   │   └── EntryAbility.ets              # 应用入口Ability
│   │   │   │   ├── entrybackupability/
│   │   │   │   │   └── EntryBackupAbility.ets        # 备份扩展
│   │   │   │   ├── pages/
│   │   │   │   │   └── Index.ets                     # 主页面 (入口组件)
│   │   │   │   ├── view/
│   │   │   │   │   ├── basicview/
│   │   │   │   │   │   ├── BackTitleView.ets         # 返回标题栏组件
│   │   │   │   │   │   ├── OperationView.ets         # 操作视图组件 (未使用)
│   │   │   │   │   │   ├── VideoControlView.ets      # 视频控制栏组件
│   │   │   │   │   │   └── VideoPlayView.ets         # 视频播放区域组件
│   │   │   │   │   └── hoverview/
│   │   │   │   │       └── HoverUseFolderStack.ets   # 悬停态页面组件
│   │   │   │   └── viewmodel/
│   │   │   │       ├── CommentViewModel.ets          # 评论ViewModel
│   │   │   │       ├── FoldStateViewModel.ets        # 折叠状态ViewModel
│   │   │   │       └── VideoPlayerViewModel.ets      # 视频播放器ViewModel
│   │   │   └── resources/
│   │   │       ├── base/
│   │   │       │   ├── element/
│   │   │       │   │   ├── color.json
│   │   │       │   │   └── string.json
│   │   │       │   ├── media/                        # 图标和背景资源
│   │   │       │   └── profile/
│   │   │       │       ├── backup_config.json
│   │   │       │       └── main_pages.json
│   │   │       ├── en_US/element/string.json
│   │   │       ├── zh_CN/element/string.json
│   │   │       └── rawfile/product.mp4               # 示例视频
│   │   └── ohosTest/
│   │       ├── module.json5                 # 测试模块配置
│   │       ├── ets/
│   │       │   ├── test/
│   │       │   │   ├── List.test.ets                 # 测试套件入口
│   │       │   │   ├── Main.test.ets                 # 主测试用例 (BindSheet+旋转)
│   │       │   │   └── TestHelper.ets                # 测试辅助工具
│   │       │   └── testability/
│   │       │       └── TestAbility.ets                # 测试Ability
│   │       └── resources/base/profile/test_pages.json
├── build-profile.json5                      # 应用级构建配置
├── hvigor/
│   └── hvigor-config.json5                  # Hvigor构建配置
├── hvigorfile.ts                            # Hvigor入口文件
├── oh-package.json5                         # 包依赖配置
├── 半模态一多适配用例设计（音频类）.md        # 用例设计文档
└── README.md / README.en.md / LICENSE
```

---

## 3. BindSheet (半模态) 相关代码汇总

### 3.1 核心BindSheet使用位置

#### 文件: `C:\Users\HW\Desktop\one2many\FoldedHover-BindSheet\entry\src\main\ets\pages\Index.ets`

**第一处 bindSheet (commentCenterSheet) -- 行505-517:**
```typescript
// 当评论以分栏模式展示时，center sheet作为降级方案
.bindSheet(this.commentVM.isCommentCenterSheetShown, this.CommentSheet(), {
  title: { title: '评论' },
  preferType: SheetType.CENTER,
  height: SheetSize.MEDIUM,
  detents: [SheetSize.MEDIUM, SheetSize.LARGE],
  detentSelection: this.playerVM.commentSheetDetentSelection,
  showClose: true,
  enableHoverMode: true,
  keyboardAvoidMode: SheetKeyboardAvoidMode.TRANSLATE_AND_RESIZE,
  onDisappear: () => {
    this.commentVM.isCommentCenterSheetShown = false;
  }
})
```

**第二处 bindSheet (commentSheet) -- 行532-544:**
```typescript
// 普通半模态评论面板
.bindSheet(this.commentVM.isCommentSheetShown, this.CommentSheet(), {
  title: { title: '评论' },
  preferType: SheetType.CENTER,
  height: SheetSize.MEDIUM,
  detents: [SheetSize.MEDIUM, SheetSize.LARGE],
  detentSelection: this.playerVM.commentSheetDetentSelection,
  showClose: true,
  enableHoverMode: true,
  keyboardAvoidMode: SheetKeyboardAvoidMode.TRANSLATE_AND_RESIZE,
  onDisappear: () => {
    this.commentVM.isCommentSheetShown = false;
  }
})
```

**CommentContent Builder中的 id 标记 -- 行385:**
```typescript
.id("comment_bindSheet")
```

#### 文件: `C:\Users\HW\Desktop\one2many\FoldedHover-BindSheet\entry\src\ohosTest\ets\test\Main.test.ets`

测试用例通过 `ON.id('comment_bindSheet')` 查找BindSheet组件进行验证（共出现约15次）。

### 3.2 BindSheet相关ViewModel逻辑

#### 文件: `C:\Users\HW\Desktop\one2many\FoldedHover-BindSheet\entry\src\main\ets\viewmodel\CommentViewModel.ets`

**控制BindSheet显示的状态变量:**
```typescript
isCommentSheetShown: boolean = false;        // 控制普通半模态sheet
isCommentCenterSheetShown: boolean = false;  // 控制居中半模态sheet
isCommentSplitShown: boolean = false;        // 控制分栏模式
```

**状态切换方法:**
```typescript
showCommentSheet(): void {                    // 行77-80: 底部弹出半模态
  this.isCommentCenterSheetShown = false;
  this.isCommentSheetShown = true;
}

showCommentCenterSheet(): void {              // 行82-85: 居中展示半模态
  this.isCommentSheetShown = false;
  this.isCommentCenterSheetShown = true;
}

dismissSheet(): void {                        // 行126-129: 关闭所有半模态
  this.isCommentSheetShown = false;
  this.isCommentCenterSheetShown = false;
}
```

**断点变化时的半模态切换逻辑 (行113-124):**
```typescript
onBreakpointChange(currentWidthBreakpoint: string, isFoldableDevice: boolean,
  currentFoldStatus: display.FoldStatus): void {
  if (this.shouldShowCommentsInSplit(currentWidthBreakpoint, isFoldableDevice, currentFoldStatus)) {
    // md/lg设备或展开折叠屏 → 从半模态切换到分栏
    if (this.isCommentSheetShown || this.isCommentCenterSheetShown) {
      this.isCommentSheetShown = false;
      this.isCommentCenterSheetShown = false;
      this.showCommentSplit();
    }
    return;
  }
  this.closeCommentSplit();
}
```

#### 文件: `C:\Users\HW\Desktop\one2many\FoldedHover-BindSheet\entry\src\main\ets\viewmodel\VideoPlayerViewModel.ets`

**半模态detentSelection控制 (行11):**
```typescript
commentSheetDetentSelection: SheetSize = SheetSize.MEDIUM;  // 默认MEDIUM档位
```

---

## 4. 横竖屏切换 (Orientation Change) 相关代码汇总

### 4.1 Index.ets -- 屏幕方向同步核心逻辑

#### 文件: `C:\Users\HW\Desktop\one2many\FoldedHover-BindSheet\entry\src\main\ets\pages\Index.ets`

**横竖屏状态 (行33):**
```typescript
@State isLandscape: boolean = false;
```

**syncScreenOrientation -- 同步屏幕方向 (行125-135):**
```typescript
syncScreenOrientation(displayId?: number): void {
  try {
    let orientation: display.Orientation = displayId === undefined ?
      display.getDefaultDisplaySync().orientation : display.getDisplayByIdSync(displayId).orientation;
    this.isLandscape = orientation === display.Orientation.LANDSCAPE ||
      orientation === display.Orientation.LANDSCAPE_INVERTED;
    this.updateCommentSheetDetentSelection();
  } catch (error) {
    hilog.error(0x0000, TAG, `syncScreenOrientation failed: ${JSON.stringify(error)}`);
  }
}
```

**updateCommentSheetDetentSelection -- 根据方向更新半模态档位 (行137-143):**
```typescript
updateCommentSheetDetentSelection(): void {
  if (this.isWindowLandscape()) {
    this.playerVM.commentSheetDetentSelection = SheetSize.LARGE;  // 横屏用LARGE
    return;
  }
  this.playerVM.commentSheetDetentSelection = SheetSize.MEDIUM;   // 竖屏用MEDIUM
}
```

**注册/取消屏幕旋转监听 (行145-159):**
```typescript
registerScreenRotation(): void {
  try {
    display.on('change', this.onDisplayChange);
  } catch (error) { ... }
}

unregisterScreenRotation(): void {
  try {
    display.off('change', this.onDisplayChange);
  } catch (error) { ... }
}
```

**横屏判断逻辑 (行161-176):**
```typescript
shouldShowCommentSheetInLandscape(): boolean {
  return this.isWindowLandscape() && this.isSmallScreenWindow();
}

isWindowLandscape(): boolean {
  // 通过比较windowRect的width和height判断
  try {
    let rect = this.windowUtil?.getMainWindow()?.getWindowProperties().windowRect;
    if (rect === undefined) return this.isLandscape;
    return rect.width > rect.height;
  } catch (error) { return this.isLandscape; }
}
```

**openCommentsFromPlayer -- 横屏特殊处理 (行193-203):**
```typescript
openCommentsFromPlayer(): void {
  this.syncScreenOrientation();
  if (this.shouldShowCommentSheetInLandscape()) {
    this.commentVM.closeCommentSplit();
    this.commentVM.showCommentCenterSheet();   // 横屏sm设备→居中半模态
    return;
  }
  this.commentVM.openComments(...);
}
```

**exitFullScreenToPortrait -- 退出全屏恢复竖屏 (行205-209):**
```typescript
exitFullScreenToPortrait(): void {
  this.playerVM.exitFullScreen(this.currentWidthBreakpoint, this.currentHeightBreakpoint);
  this.commentVM.dismissSheet();
  this.syncScreenOrientation();
}
```

**aboutToAppear中的初始方向设置 (行75-85):**
```typescript
if (this.currentHeightBreakpoint === 'md' && this.currentWidthBreakpoint === 'md') {
  this.windowUtil.setMainWindowOrientation(window.Orientation.AUTO_ROTATION_RESTRICTED);
} else if (this.currentWidthBreakpoint === 'sm' || this.currentHeightBreakpoint === 'sm') {
  this.windowUtil.setMainWindowOrientation(window.Orientation.AUTO_ROTATION_RESTRICTED);
} else {
  this.windowUtil.setMainWindowOrientation(window.Orientation.PORTRAIT);
}
```

### 4.2 VideoPlayerViewModel -- 全屏方向切换

#### 文件: `C:\Users\HW\Desktop\one2many\FoldedHover-BindSheet\entry\src\main\ets\viewmodel\VideoPlayerViewModel.ets`

**进入/退出全屏的方向控制 (行22-38):**
```typescript
enterFullScreen(): void {
  this.isFullScreen = true;
  this.windowUtil?.disableWindowSystemBar();
  this.windowUtil?.setMainWindowOrientation(window.Orientation.LANDSCAPE);
}

exitFullScreen(currentWidthBreakpoint: string, currentHeightBreakpoint: string): void {
  this.isFullScreen = false;
  this.windowUtil?.enableWindowSystemBar();
  if (currentHeightBreakpoint === 'md' && currentWidthBreakpoint === 'md') {
    this.windowUtil?.setMainWindowOrientation(window.Orientation.AUTO_ROTATION_RESTRICTED);
  } else {
    this.windowUtil?.setMainWindowOrientation(window.Orientation.PORTRAIT);
  }
}
```

### 4.3 FoldStateViewModel -- 折叠态+方向联合处理

#### 文件: `C:\Users\HW\Desktop\one2many\FoldedHover-BindSheet\entry\src\main\ets\viewmodel\FoldStateViewModel.ets`

**窗口尺寸变化的方向控制 (行39-62):**
```typescript
onWindowSizeChange(currentWidthBreakpoint: string, currentHeightBreakpoint: string,
  isHover: boolean, isFullScreen: boolean): void {
  // ...
  if (currentHeightBreakpoint === 'md' && currentWidthBreakpoint === 'md') {
    if (isHover || isFullScreen) {
      this.windowUtil?.setMainWindowOrientation(
        window.Orientation.AUTO_ROTATION_LANDSCAPE_RESTRICTED);  // 横屏受限
    } else {
      this.windowUtil?.setMainWindowOrientation(
        window.Orientation.AUTO_ROTATION_RESTRICTED);            // 自动旋转受限
    }
  } else {
    if (!isFullScreen && !isHover) {
      if (currentWidthBreakpoint === 'sm' || currentHeightBreakpoint === 'sm') {
        this.windowUtil?.setMainWindowOrientation(window.Orientation.AUTO_ROTATION_RESTRICTED);
      } else {
        this.windowUtil?.setMainWindowOrientation(window.Orientation.PORTRAIT);  // 竖屏固定
      }
    } else {
      this.windowUtil?.setMainWindowOrientation(
        window.Orientation.AUTO_ROTATION_LANDSCAPE_RESTRICTED);
    }
  }
}
```

**折叠状态变化时结合屏幕方向判断 (行65-86):**
```typescript
onFoldStatusChange(data: display.FoldStatus): void {
  let orientation: display.Orientation = display.getDefaultDisplaySync().orientation;
  
  if (data === display.FoldStatus.FOLD_STATUS_HALF_FOLDED &&
    (orientation === display.Orientation.LANDSCAPE ||
      orientation === display.Orientation.LANDSCAPE_INVERTED)) {
    AppStorage.setOrCreate<boolean>('isHover', true);     // 横屏半折→悬停态
  } else {
    AppStorage.setOrCreate<boolean>('isHover', false);
  }
}
```

**悬停态变化的方向响应 (行114-126):**
```typescript
onHalfFoldedChange(isHover: boolean, currentWidthBreakpoint: string,
  currentHeightBreakpoint: string): void {
  if (isHover) {
    this.windowUtil?.setMainWindowOrientation(
      window.Orientation.AUTO_ROTATION_LANDSCAPE_RESTRICTED);
  } else {
    if (currentHeightBreakpoint === 'md' && currentWidthBreakpoint === 'md') {
      this.windowUtil?.setMainWindowOrientation(window.Orientation.AUTO_ROTATION_RESTRICTED);
    }
  }
}
```

**折叠设备检测 (行103-112):**
```typescript
syncFoldState(): void {
  this.isFoldableDevice = display.isFoldable();
  if (this.isFoldableDevice) {
    this.updateFoldState(display.getFoldStatus());
  }
}
```

### 4.4 HoverUseFolderStack -- 悬停页面方向

#### 文件: `C:\Users\HW\Desktop\one2many\FoldedHover-BindSheet\entry\src\main\ets\view\hoverview\HoverUseFolderStack.ets`

```typescript
.onAppear(() => {
  this.windowUtil.disableWindowSystemBar();
  if (this.currentHeightBreakpoint === 'md' && this.currentWidthBreakpoint === 'md') {
    this.windowUtil.setMainWindowOrientation(window.Orientation.AUTO_ROTATION_RESTRICTED);
  } else {
    this.windowUtil.setMainWindowOrientation(window.Orientation.AUTO_ROTATION_LANDSCAPE_RESTRICTED);
  }
})
.onWillDisappear(() => {
  this.windowUtil.enableWindowSystemBar();
  if (this.currentHeightBreakpoint !== 'md' || this.currentWidthBreakpoint !== 'md') {
    this.windowUtil.setMainWindowOrientation(window.Orientation.PORTRAIT);  // 恢复竖屏
  } else {
    this.windowUtil.setMainWindowOrientation(window.Orientation.AUTO_ROTATION_RESTRICTED);
  }
})
```

### 4.5 WindowUtil -- 窗口方向底层API

#### 文件: `C:\Users\HW\Desktop\one2many\FoldedHover-BindSheet\entry\src\main\ets\common\utils\WindowUtil.ets`

**核心方向设置方法 (行73-90):**
```typescript
setMainWindowOrientation(orientation: window.Orientation): void {
  try {
    if (this.mainWindowClass === undefined) return;
    if (this.getMainWindowOrientation() === orientation) return;  // 避免重复设置
    this.mainWindowClass.setPreferredOrientation(orientation).then(() => {
      hilog.info(0x0000, TAG, 'orientation to ' + orientation.toString());
    })
  } catch (error) { ... }
}
```

**获取当前方向 (行92-103):**
```typescript
getMainWindowOrientation(): window.Orientation {
  return this.mainWindowClass.getPreferredOrientation();
}
```

**断点计算 (行160-205):**
```typescript
updateHeightBp(): void {
  // 根据宽高比判断高度断点: <0.8→sm, 0.8~1.2→md, >1.2→lg
  let aspectRatio: number = windowHeightVp / windowWidthVp;
  // ...
}

updateWidthBp(): void {
  // 根据宽度vp判断宽度断点: <320→xs, 320~600→sm, 600~840→md, 840~1440→lg, ≥1440→xl
}
```

### 4.6 DisplayUtil -- 折叠屏区域检测

#### 文件: `C:\Users\HW\Desktop\one2many\FoldedHover-BindSheet\entry\src\main\ets\common\utils\DisplayUtil.ets`

```typescript
static getFoldCreaseRegion(uiContext?: UIContext): void {
  if (display.isFoldable()) {
    let foldRegion: display.FoldCreaseRegion = display.getCurrentFoldCreaseRegion();
    // 将折叠区域转换为vp并存入AppStorage
    let creaseRegion: number[] = [context.px2vp(rect.top), context.px2vp(rect.height)];
    AppStorage.setOrCreate('creaseRegion', creaseRegion);
  }
}
```

### 4.7 测试用例中的方向切换

#### 文件: `C:\Users\HW\Desktop\one2many\FoldedHover-BindSheet\entry\src\ohosTest\ets\test\Main.test.ets`

**横屏旋转测试 (行126-149):**
```typescript
it('should_bindSheet_be_large_beside_on_SM_breakpoint', 0, async (done: Function) => {
  if (bp === 'sm') {
    await driver.setDisplayRotation(DisplayRotation.ROTATION_90);  // 切换到横屏
    const bindSheet = await driver.waitForComponent(ON.id('comment_bindSheet'), 3000);
    const bounds = await bindSheet.getBounds();
    const bindSheetH = bounds.top - bounds.bottom;
    const windowH = helper.getScreenHeightPx();
    const scale = Math.abs(bindSheetH) / windowH;
    expect(scale).assertLarger(0.6)  // 横屏时半模态高度 > 60%
  }
})
```

**竖屏恢复测试 (行166-194):**
```typescript
it('should_bindSheet_from_bottom_vertical_on_SM_breakpoint', 0, async (done: Function) => {
  if (bp === 'sm') {
    await driver.setDisplayRotation(DisplayRotation.ROTATION_0);  // 切换回竖屏
    // ...
    const isBottomSheet = Math.abs(bounds.bottom - windowH) < tolerance && bounds.top > 0;
    expect(isBottomSheet).assertTrue()  // 竖屏时半模态从底部弹出
  }
})
```

---

## 5. 配置文件分析

### 5.1 主模块配置 -- module.json5

#### `C:\Users\HW\Desktop\one2many\FoldedHover-BindSheet\entry\src\main\module.json5`

```json5
{
  "module": {
    "name": "entry",
    "type": "entry",
    "mainElement": "EntryAbility",
    "deviceTypes": ["phone"],         // 仅声明手机设备类型
    "deliveryWithInstall": true,
    "installationFree": false,
    "pages": "$profile:main_pages",
    // ...
  }
}
```

**关键发现:** `deviceTypes` 仅设置为 `["phone"]`，没有包含 `"tablet"`。但代码中通过断点系统（sm/md/lg/xl）支持了多种屏幕尺寸的自适应。

**重要:** 该 `module.json5` 中**没有**配置 `"abilities"[].metadata` 中的 `"ohos.ability.orientation"` 属性，也没有 `"supportedWindowModes"` 配置。所有方向控制完全由代码层面的 `WindowUtil.setMainWindowOrientation()` 实现。

### 5.2 测试模块配置

#### `C:\Users\HW\Desktop\one2many\FoldedHover-BindSheet\entry\src\ohosTest\module.json5`

```json5
{
  "module": {
    "name": "phone_test",
    "type": "feature",
    "deviceTypes": ["phone", "tablet"],  // 测试模块支持phone+tablet
    "deliveryWithInstall": true,
    "installationFree": true
  }
}
```

### 5.3 应用配置

#### `C:\Users\HW\Desktop\one2many\FoldedHover-BindSheet\AppScope\app.json5`

```json5
{
  "app": {
    "bundleName": "com.huawei.rentandbuy",
    "vendor": "example",
    "versionCode": 1000000,
    "versionName": "1.0.0"
  }
}
```

### 5.4 构建配置

#### `C:\Users\HW\Desktop\one2many\FoldedHover-BindSheet\build-profile.json5`

- SDK版本: `compatibleSdkVersion: "5.0.5(17)"`, `targetSdkVersion: "5.0.5(17)"`
- `runtimeOS: "HarmonyOS"`
- 签名配置使用默认debug签名
- 构建模式: debug, release

#### `C:\Users\HW\Desktop\one2many\FoldedHover-BindSheet\entry\build-profile.json5`

- `apiType: "stageMode"` -- 使用Stage模型
- 两个target: `default` 和 `ohosTest`

---

## 6. 方向/横竖屏相关逻辑总结

### 6.1 方向控制策略总览

| 场景 | 设备类型 | 方向设置 | 代码位置 |
|------|---------|---------|---------|
| 初始加载 | md/md断点 | `AUTO_ROTATION_RESTRICTED` | Index.aboutToAppear:75-77 |
| 初始加载 | sm断点 | `AUTO_ROTATION_RESTRICTED` | Index.aboutToAppear:78-81 |
| 初始加载 | lg/xl | `PORTRAIT` | Index.aboutToAppear:82-84 |
| 进入全屏 | 任意 | `LANDSCAPE` | VideoPlayerVM.enterFullScreen:26 |
| 退出全屏 | md/md | `AUTO_ROTATION_RESTRICTED` | VideoPlayerVM.exitFullScreen:35 |
| 退出全屏 | 其他 | `PORTRAIT` | VideoPlayerVM.exitFullScreen:37 |
| 窗口变化 | md/md + (悬停/全屏) | `AUTO_ROTATION_LANDSCAPE_RESTRICTED` | FoldStateVM:47 |
| 窗口变化 | md/md + 非悬停/全屏 | `AUTO_ROTATION_RESTRICTED` | FoldStateVM:49 |
| 窗口变化 | sm + 非全屏/悬停 | `AUTO_ROTATION_RESTRICTED` | FoldStateVM:55 |
| 窗口变化 | lg + 非全屏/悬停 | `PORTRAIT` | FoldStateVM:57 |
| 窗口变化 | 任意 + (全屏/悬停) | `AUTO_ROTATION_LANDSCAPE_RESTRICTED` | FoldStateVM:60 |
| 悬停态进入 | 任意 | `AUTO_ROTATION_LANDSCAPE_RESTRICTED` | FoldStateVM:120 |
| 悬停态退出 | md/md | `AUTO_ROTATION_RESTRICTED` | FoldStateVM:123 |
| 悬停页面onAppear | md/md | `AUTO_ROTATION_RESTRICTED` | HoverUseFolderStack:69 |
| 悬停页面onAppear | 其他 | `AUTO_ROTATION_LANDSCAPE_RESTRICTED` | HoverUseFolderStack:71 |
| 悬停页面onWillDisappear | 非md/md | `PORTRAIT` | HoverUseFolderStack:84 |
| 悬停页面onWillDisappear | md/md | `AUTO_ROTATION_RESTRICTED` | HoverUseFolderStack:86 |

### 6.2 BindSheet半模态方向适配策略

| 设备类型 | 方向 | 评论展示方式 | detentSelection |
|---------|------|-------------|-----------------|
| sm (直板机) | 竖屏 | 底部BindSheet | `SheetSize.MEDIUM` |
| sm (直板机) | 横屏 | 居中BindSheet (LARGE) | `SheetSize.LARGE` |
| md/lg/xl | 任意 | Navigation分栏 | N/A (分栏模式) |
| 折叠屏展开 | 任意 | Navigation分栏 | N/A (分栏模式) |

### 6.3 关键方向API调用链

```
display.on('change') → Index.onDisplayChange → Index.syncScreenOrientation()
  → 更新 isLandscape (+显示方向)
  → Index.updateCommentSheetDetentSelection() → 设置 detentSelection
  → Index.onBreakpointChange() → CommentViewModel.onBreakpointChange()
    → 决定 sheet/split 切换

window.on('windowSizeChange') → WindowUtil.updateWidthBp/updateHeightBp
  → AppStorage 更新 currentWidthBreakpoint/currentHeightBreakpoint
  → FoldStateVM.onWindowSizeChange() → 根据断点设置具体方向
```

---

## 7. 用例设计文档概要

### 文件: `C:\Users\HW\Desktop\one2many\FoldedHover-BindSheet\半模态一多适配用例设计（音频类）.md`

该文档定义了以下测试方向:

**窗口变化适配:**
1. 窗口宽度变化 → 半模态显示类型是否正确 (sm底部 vs md/lg分栏)
2. 窗口高度变化 → detents多档位控制
3. 悬停态适配 → enableHoverMode适配
4. 键盘避让 → keyboardAvoidMode=TRANSLATE_AND_RESIZE

**方向变化适配:**
1. 竖屏→横屏 → sm设备detentSelection改为SheetSize.LARGE (居中展示)
2. 横屏→竖屏 → sm设备detentSelection改为SheetSize.MEDIUM (底部展示)

---

## 8. 项目结构特点

1. **已完成MVVM重构:** 从原来的God Component (Index.ets 590行) 拆分为CommentViewModel + FoldStateViewModel + VideoPlayerViewModel
2. **BindSheet双实例设计:** 同时存在 `commentSheet` (普通) 和 `commentCenterSheet` (居中) 两个 BindSheet，通过切换 isCommentSheetShown / isCommentCenterSheetShown 实现在不同场景下切换
3. **方向控制分散:** 方向逻辑分布在 Index.ets、FoldStateViewModel、VideoPlayerViewModel、HoverUseFolderStack 四处分段处理
4. **配置文件无方向约束:** module.json5中没有任何orientation相关的配置，完全由运行时代码动态控制
5. **测试覆盖:** ohosTest模块包含7个BindSheet相关测试用例，涵盖sm/md/lg断点、横竖屏旋转、多档位、键盘避让等场景
