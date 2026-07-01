# HarmonyOS Project: FoldedHover-Dialog - Code Exploration Results

## Overview

This is a HarmonyOS (ArkTS) foldable device demo featuring a video player with a comment system. The comment system adapts across three modes: Bottom Sheet, Center Sheet, and Split Pane -- depending on screen size and fold state. The project now uses a proper MVVM architecture with dedicated ViewModels.

---

## 1. All .ets Source Files Under `entry/src/main/ets/`

Found **15 `.ets` files**:

| # | File Path (Absolute) |
|---|------|
| 1 | `C:\Users\HW\Desktop\one2many\FoldedHover-Dialog\entry\src\main\ets\common\CommonConstants.ets` |
| 2 | `C:\Users\HW\Desktop\one2many\FoldedHover-Dialog\entry\src\main\ets\common\utils\AVPlayerUtil.ets` |
| 3 | `C:\Users\HW\Desktop\one2many\FoldedHover-Dialog\entry\src\main\ets\common\utils\DisplayUtil.ets` |
| 4 | `C:\Users\HW\Desktop\one2many\FoldedHover-Dialog\entry\src\main\ets\common\utils\WindowUtil.ets` |
| 5 | `C:\Users\HW\Desktop\one2many\FoldedHover-Dialog\entry\src\main\ets\entryability\EntryAbility.ets` |
| 6 | `C:\Users\HW\Desktop\one2many\FoldedHover-Dialog\entry\src\main\ets\entrybackupability\EntryBackupAbility.ets` |
| 7 | `C:\Users\HW\Desktop\one2many\FoldedHover-Dialog\entry\src\main\ets\pages\Index.ets` |
| 8 | `C:\Users\HW\Desktop\one2many\FoldedHover-Dialog\entry\src\main\ets\view\basicview\BackTitleView.ets` |
| 9 | `C:\Users\HW\Desktop\one2many\FoldedHover-Dialog\entry\src\main\ets\view\basicview\OperationView.ets` |
| 10 | `C:\Users\HW\Desktop\one2many\FoldedHover-Dialog\entry\src\main\ets\view\basicview\VideoControlView.ets` |
| 11 | `C:\Users\HW\Desktop\one2many\FoldedHover-Dialog\entry\src\main\ets\view\basicview\VideoPlayView.ets` |
| 12 | `C:\Users\HW\Desktop\one2many\FoldedHover-Dialog\entry\src\main\ets\view\hoverview\HoverUseFolderStack.ets` |
| 13 | `C:\Users\HW\Desktop\one2many\FoldedHover-Dialog\entry\src\main\ets\viewmodel\CommentViewModel.ets` |
| 14 | `C:\Users\HW\Desktop\one2many\FoldedHover-Dialog\entry\src\main\ets\viewmodel\FoldStateViewModel.ets` |
| 15 | `C:\Users\HW\Desktop\one2many\FoldedHover-Dialog\entry\src\main\ets\viewmodel\VideoPlayerViewModel.ets` |

---

## 2. bindSheet Usage

**File:** `C:\Users\HW\Desktop\one2many\FoldedHover-Dialog\entry\src\main\ets\pages\Index.ets`

### Match 1 -- Line 591: Column ID within CommentContent
```ets
591:     .id("comment_bindSheet")
592:   }
```
This `.id()` decorator is on the root `Column()` of the `CommentContent()` builder (line 455), marking the dom container for testing/identification.

### Match 2 -- Lines 710-721: CENTER Sheet (folded/tablet mode)
```ets
710:         .bindSheet(this.commentVM.isCommentCenterSheetShown, this.CommentSheet(), {
711:           title: { title: '评论' },
712:           preferType: SheetType.CENTER,
713:           detents: [SheetSize.MEDIUM, SheetSize.LARGE],
714:           detentSelection: this.playerVM.commentSheetDetentSelection,
715:           showClose: true,
716:           enableHoverMode: true,
717:           keyboardAvoidMode: SheetKeyboardAvoidMode.TRANSLATE_AND_RESIZE,
718:           onDisappear: () => {
719:             this.commentVM.isCommentCenterSheetShown = false;
720:           }
721:         })
```

### Match 3 -- Lines 736-747: BOTTOM Sheet (phone mode)
```ets
736:         .bindSheet(this.commentVM.isCommentSheetShown, this.CommentSheet(), {
737:           title: { title: '评论' },
738:           preferType: SheetType.BOTTOM,
739:           detents: [SheetSize.MEDIUM, SheetSize.LARGE],
740:           detentSelection: this.playerVM.commentSheetDetentSelection,
741:           showClose: true,
742:           enableHoverMode: true,
743:           keyboardAvoidMode: SheetKeyboardAvoidMode.TRANSLATE_AND_RESIZE,
744:           onDisappear: () => {
745:             this.commentVM.isCommentSheetShown = false;
746:           }
747:         })
```

**Summary:** Two `bindSheet` calls -- one for `SheetType.CENTER` (triggered by `isCommentCenterSheetShown`) and one for `SheetType.BOTTOM` (triggered by `isCommentSheetShown`). Both wrap `this.CommentSheet()` which delegates to `this.CommentContent()`.

---

## 3. Complaint / Comment Submit Form -- TextInput, TextArea, Submit Buttons

**All in:** `C:\Users\HW\Desktop\one2many\FoldedHover-Dialog\entry\src\main\ets\pages\Index.ets`

### 3a. Comment Input Row (inside `CommentContent()` builder) -- Lines 552-577

This is the **bottom input bar** pinned inside the `bindSheet` layout. It contains a `TextInput` and a `Button('发布')`:
```ets
552:       Row({ space: 12 }) {
553:         TextInput({
554:           placeholder: '说点什么...',
555:           text: this.commentVM.commentText
556:         })
557:           .fontSize(14)
558:           .height(44)
559:           .layoutWeight(1)
560:           .backgroundColor('#F1F2F5')
561:           .borderRadius(22)
562:           .id('comment_input')
563:           .padding({ left: 16, right: 16 })
564:           .onChange((value: string) => {
565:             this.commentVM.commentText = value;
566:           })
567: 
568:         Button('发布')
569:           .height(44)
570:           .width(72)
571:           .borderRadius(22)
572:           .backgroundColor('#1F2329')
573:           .fontColor(Color.White)
574:           .onClick(() => {
575:             this.commentVM.publishComment();
576:           })
577:       }
578:       .width('100%')
579:       .padding({
580:         left: 16,
581:         right: 16,
582:         top: 12,
583:         bottom: 16
584:       })
```

**Details:**
- **TextInput** (line 553): id=`comment_input`, placeholder=`"说点什么..."`, bound to `this.commentVM.commentText`, pill-shaped (borderRadius 22), height 44
- **Submit Button** (line 568): Text=`"发布"`, calls `this.commentVM.publishComment()`, dark background (`#1F2329`)
- Row padding: left/right 16, top 12, bottom 16

### 3b. Report Dialog Form (inside `ReportDialog` component) -- Lines 105-146

```ets
105:       TextArea({
106:         placeholder: '请描述具体原因',
107:         text: this.reportDescription
108:       })
109:         .height(88)
110:         .fontSize(14)
111:         .fontColor('#1F2329')
112:         .placeholderColor('#9B9EA6')
113:         .backgroundColor('#F7F8FA')
114:         .borderRadius(8)
115:         .padding({
116:           left: 12,
117:           right: 12,
118:           top: 10,
119:           bottom: 10
120:         })
121:         .maxLength(200)
122:         .onChange((value: string) => {
123:           this.reportDescription = value;
124:         })
125: 
126:       Row({ space: 12 }) {
127:         Button('取消')
128:           .height(40)
129:           .layoutWeight(1)
130:           .borderRadius(20)
131:           .fontColor('#1F2329')
132:           .backgroundColor('#F1F2F5')
133:           .onClick(() => {
134:             this.params.onCancel();
135:           })
136: 
137:         Button('提交')
138:           .height(40)
139:           .layoutWeight(1)
140:           .borderRadius(20)
141:           .fontColor(Color.White)
142:           .backgroundColor('#1F2329')
143:           .onClick(() => {
144:             this.params.onSubmit(this.selectedReason, this.reportDescription.trim());
145:           })
146:       }
```

**Details:**
- **TextArea** (line 105): placeholder=`"请描述具体原因"`, bound to `this.reportDescription`, maxLength 200, height 88, bg `#F7F8FA`, borderRadius 8
- **Submit Button** (line 137): Text=`"提交"`, calls `this.params.onSubmit(selectedReason, reportDescription.trim())`
- **Cancel Button** (line 127): Text=`"取消"`, calls `this.params.onCancel()`
- The dialog is opened via complain button in each comment item at line 497-499

### 3c. Complain Button per Comment Item -- Lines 487-499

```ets
487:                     Button({ type: ButtonType.Circle, stateEffect: true }) {
488:                       Image($r('app.media.complain'))
489:                         .width(16)
490:                         .height(16)
491:                         .fillColor('#A1A5AD')
492:                     }
493:                     .id('comment_complain')
494:                     .width(24)
495:                     .height(24)
496:                     .backgroundColor(Color.Transparent)
497:                     .onClick(() => {
498:                       this.openReportDialog(item);
499:                     })
```

---

## 4. Existing keyboardAvoidMode Configuration

**File:** `C:\Users\HW\Desktop\one2many\FoldedHover-Dialog\entry\src\main\ets\pages\Index.ets`

Both `bindSheet` instances use the **identical** configuration:

| Line | bindSheet Instance | Value |
|------|--------------------|-------|
| **717** | Center sheet (folded/tablet) | `keyboardAvoidMode: SheetKeyboardAvoidMode.TRANSLATE_AND_RESIZE` |
| **743** | Bottom sheet (phone) | `keyboardAvoidMode: SheetKeyboardAvoidMode.TRANSLATE_AND_RESIZE` |

**Full bindSheet option objects for reference:**

**Center Sheet (lines 710-721):**
```ets
{
  title: { title: '评论' },
  preferType: SheetType.CENTER,
  detents: [SheetSize.MEDIUM, SheetSize.LARGE],
  detentSelection: this.playerVM.commentSheetDetentSelection,
  showClose: true,
  enableHoverMode: true,
  keyboardAvoidMode: SheetKeyboardAvoidMode.TRANSLATE_AND_RESIZE,
  onDisappear: () => { this.commentVM.isCommentCenterSheetShown = false; }
}
```

**Bottom Sheet (lines 736-747):**
```ets
{
  title: { title: '评论' },
  preferType: SheetType.BOTTOM,
  detents: [SheetSize.MEDIUM, SheetSize.LARGE],
  detentSelection: this.playerVM.commentSheetDetentSelection,
  showClose: true,
  enableHoverMode: true,
  keyboardAvoidMode: SheetKeyboardAvoidMode.TRANSLATE_AND_RESIZE,
  onDisappear: () => { this.commentVM.isCommentSheetShown = false; }
}
```

`SheetKeyboardAvoidMode.TRANSLATE_AND_RESIZE` means the sheet will both translate upward AND resize when the soft keyboard appears. Other valid values per HarmonyOS API: `NONE`, `TRANSLATE`, `RESIZE`.

---

## 5. CommentContent Builder and Related Builders

**All in:** `C:\Users\HW\Desktop\one2many\FoldedHover-Dialog\entry\src\main\ets\pages\Index.ets`

### 5a. CommentContent() Builder -- Lines 454-592

This is the **core shared builder** used by all three comment display modes (Bottom Sheet, Center Sheet, Split Pane).

```ets
454:   @Builder
455:   CommentContent() {
456:     Column() {
457:       List({ space: 0 }) {                          // Comment list
458:         ForEach(this.commentVM.comments, (item: CommentInfo) => {
459:           ListItem() {
460:             Column() {
461:               Row({ space: 12 }) {
462:                 this.CommentAvatar(item)            // Avatar circle
463:                 Column({ space: 5 }) {
464:                   Text(item.nickname)               // Nickname
465:                     .fontSize(12).fontColor('#8A8F99').width('100%')
466:                   Text(item.content)                // Comment text
467:                     .fontSize(15).fontColor('#161823').lineHeight(22).width('100%')
468:                   Row({ space: 10 }) {
469:                     Text(item.publishTime)          // Timestamp
470:                     Text('回复')                    // Reply link
471:                     Blank()
472:                     Button(complain icon)            // Complain button (line 487-499)
473:                   }
474:                 }
475:                 .layoutWeight(1)
476:               }
477:               Divider()                              // Separator line
478:             }
479:           }
480:         }, (item: CommentInfo) => item.id)
481: 
482:         if (this.commentVM.isLoadingMoreComments) { // Infinite scroll loading
483:           ListItem() {
484:             Row() { LoadingProgress() + Text('评论加载中...') }
485:           }
486:         }
487:       }
488:       .width('100%')
489:       .layoutWeight(1)                               // Takes remaining vertical space
490:       .padding({ left: 16, right: 16, top: 10 })
491:       .onReachEnd(() => { this.commentVM.loadMoreComments(); })
492: 
493:       // === BOTTOM INPUT ROW ===
494:       Row({ space: 12 }) {
495:         TextInput({ placeholder: '说点什么...', text: this.commentVM.commentText })
496:           .height(44).layoutWeight(1).backgroundColor('#F1F2F5')
497:           .borderRadius(22).id('comment_input')
498:           .padding({ left: 16, right: 16 })
499:           .onChange((value: string) => { this.commentVM.commentText = value; })
500: 
501:         Button('发布')
502:           .height(44).width(72).borderRadius(22)
503:           .backgroundColor('#1F2329').fontColor(Color.White)
504:           .onClick(() => { this.commentVM.publishComment(); })
505:       }
506:       .width('100%')
507:       .padding({ left: 16, right: 16, top: 12, bottom: 16 })
508:       .backgroundColor(Color.White)
509:     }
510:     .width('100%').height('100%')
511:     .backgroundColor(Color.White)
512:     .padding({ top: 0 })
513:     .id("comment_bindSheet")
514:   }
```

### 5b. CommentSheet() Builder -- Lines 594-597

Thin wrapper passed directly to `bindSheet()`:
```ets
594:   @Builder
595:   CommentSheet() {
596:     this.CommentContent()
597:   }
```

### 5c. CommentSplitDestination() Builder -- Lines 599-641

Used for split-pane mode (large screens / expanded foldable):
```ets
599:   @Builder
600:   CommentSplitDestination() {
601:     NavDestination() {
602:       Column() {
603:         Row() {                                      // Header bar
604:           Text('评论')
605:             .fontSize(18).fontWeight(FontWeight.Medium).fontColor('#1F2329')
606:             .layoutWeight(1)
607:           Button(close icon)                         // Close button
608:             .width(40).height(40).backgroundColor('#F1F2F5')
609:             .id('closeSplitBtn')
610:             .onClick(() => { this.commentVM.closeCommentSplit(); })
611:         }
612:         .width('100%').height(56)
613:         .padding({ left: 16, right: 16 })
614:         .backgroundColor(Color.White)
615: 
616:         Column() {
617:           this.CommentContent()                       // Reuses CommentContent
618:         }
619:         .width('100%').layoutWeight(1)
620:       }
621:       .width('100%').height('100%').backgroundColor(Color.White)
622:     }
623:     .hideTitleBar(true)
624:     .onBackPressed(() => { this.commentVM.closeCommentSplit(); })
625:   }
```

### 5d. CommentPageMap (NavDestination router) -- Referenced at lines 706 and 732

```ets
// Used in Navigation's navDestination:
706:         .navDestination(this.CommentPageMap)
732:         .navDestination(this.CommentPageMap)
```

### 5e. ReportDialog Component -- Lines 35-160

```ets
35: @Component
36: struct ReportDialog {
37:   params: ReportDialogParam
38:   @State selectedReason: string = REPORT_REASONS[0];
39:   @State reportDescription: string = '';
40:   // ...
84:   build() {
85:     Column({ space: 14 }) {
86:       Text('评论举报')                          // Title
91:       Text('举报类型')                          // Section label
95:       Column() { ForEach(REPORT_REASONS, ...) } // Radio button list
101:       Text('举报原因')                          // Section label
105:       TextArea({ placeholder: '请描述具体原因' }) // Description input
126:       Row({ space: 12 }) {
127:         Button('取消')                          // Cancel
137:         Button('提交')                          // Submit
146:       }
149:     .id('dialog_content')
```

The `ReportDialog` is instantiated via `ComponentContent` pattern and opened by clicking the complain button in each comment:
```ets
497:       .onClick(() => {
498:         this.openReportDialog(item);
499:       })
```

---

## 6. CommentViewModel (View Model Layer)

**File:** `C:\Users\HW\Desktop\one2many\FoldedHover-Dialog\entry\src\main\ets\viewmodel\CommentViewModel.ets` (174 lines)

### Key Properties
| Property | Type | Line | Purpose |
|----------|------|------|---------|
| `commentText` | `string` | 45 | Bound to `TextInput`, cleared after publish |
| `comments` | `CommentInfo[]` | 44 | Comment list data (10 default + loaded) |
| `isCommentSheetShown` | `boolean` | 47 | Controls bottom sheet visibility |
| `isCommentCenterSheetShown` | `boolean` | 48 | Controls center sheet visibility |
| `isCommentSplitShown` | `boolean` | 49 | Controls split pane mode |
| `isLoadingMoreComments` | `boolean` | 46 | Infinite scroll loading state |
| `pageInfos` | `NavPathStack` | 50 | NavPathStack for split pane navigation |

### Key Methods
| Method | Line | Purpose |
|--------|------|---------|
| `publishComment()` | 131 | Trims text, validates non-empty, creates `CommentInfo`, prepends to list, clears text |
| `openComments(widthBp, isFoldable, foldStatus)` | 103 | **Routing dispatcher** -- decides split vs. sheet |
| `shouldShowCommentsInSplit()` | 67 | Decision: split if md+ breakpoint OR expanded foldable |
| `showCommentSheet()` | 77 | Sets bottom sheet flag |
| `showCommentCenterSheet()` | 82 | Sets center sheet flag |
| `showCommentSplit()` | 87 | Opens NavDestination split pane |
| `closeCommentSplit()` | 95 | Closes split pane, clears nav stack |
| `dismissSheet()` | 126 | Closes both sheet types |
| `onBreakpointChange()` | 113 | Handles breakpoint transitions (migrates sheet<->split) |
| `loadMoreComments()` | 143 | Debounced infinite scroll (600ms, 5 mock comments) |
| `getCommentNavBarWidth()` | 73 | Returns `'50%'` for split pane width |
| `isMediumOrLarger()` | 56 | Breakpoint check helper |
| `isExpandedFoldable()` | 62 | Fold state check helper |

### CommentInfo Data Model (lines 4-21)
```ets
export class CommentInfo {
  id: string;
  avatar: string;
  nickname: string;
  content: string;
  publishTime: string;
  avatarColor: string;
}
```

10 default comments defined at lines 23-34 (Chinese content, realistic timestamps like "2分钟前", "8分钟前", etc.).

---

## 7. Architecture Summary

The comment system has **three display modes**, controlled by `CommentViewModel`:

| Mode | Trigger | Builder | bindSheet Config |
|------|---------|---------|-------------------|
| **Bottom Sheet** | `isCommentSheetShown` (phone) | `CommentSheet()` -> `CommentContent()` | `SheetType.BOTTOM`, line 736 |
| **Center Sheet** | `isCommentCenterSheetShown` (tablet/foldable) | `CommentSheet()` -> `CommentContent()` | `SheetType.CENTER`, line 710 |
| **Split Pane** | `isCommentSplitShown` (large/expanded) | `CommentSplitDestination()` -> `CommentContent()` | No bindSheet; uses `NavDestination` |

All three modes reuse the same `CommentContent()` builder (line 455), which contains:
- A scrollable `List` of comments with avatars, nicknames, content, timestamps, reply links, and complain buttons
- Infinite scroll trigger (`onReachEnd`)
- A bottom input `Row` with `TextInput` (id=`comment_input`) and `Button('发布')`

The complain button per comment item opens a `ReportDialog` (line 35) via `ComponentContent`, which contains a `List` of radio reasons, a `TextArea` for description, and Cancel/Submit buttons.
