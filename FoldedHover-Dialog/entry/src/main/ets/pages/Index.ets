import { hilog } from '@kit.PerformanceAnalysisKit';
import { ComponentContent, display, promptAction, window } from '@kit.ArkUI';
import { CommonConstants as Const } from '../common/CommonConstants';
import { AVPlayerUtil } from '../common/utils/AVPlayerUtil';
import { WindowUtil } from '../common/utils/WindowUtil';
import { DisplayUtil } from '../common/utils/DisplayUtil';
import { VideoControlView } from '../view/basicview/VideoControlView';
import { VideoPlayView } from '../view/basicview/VideoPlayView';
import { CommentViewModel, CommentInfo } from '../viewmodel/CommentViewModel';
import { VideoPlayerViewModel } from '../viewmodel/VideoPlayerViewModel';
import { FoldStateViewModel } from '../viewmodel/FoldStateViewModel';
import { motion } from '@kit.MultimodalAwarenessKit';

const TAG: string = 'INDEX';
const COMMENT_DESTINATION_NAME: string = 'CommentDestination';
const REPORT_REASONS: string[] = ['广告营销', '色情低俗', '违法违规', '人身攻击', '政治倾向', '平台违规', '其他'];

class ReportDialogParam {
  selectedReason: string;
  onCancel: () => void;
  onSubmit: (reason: string, description: string) => void;

  constructor(selectedReason: string, onCancel: () => void, onSubmit: (reason: string, description: string) => void) {
    this.selectedReason = selectedReason;
    this.onCancel = onCancel;
    this.onSubmit = onSubmit;
  }
}

@Builder
function ReportDialogBuilder(params: ReportDialogParam) {
  ReportDialog({ params: params })
}

@Component
struct ReportDialog {
  params: ReportDialogParam =
    new ReportDialogParam(REPORT_REASONS[0], () => {
    }, (reason: string, description: string) => {
    });
  @State selectedReason: string = REPORT_REASONS[0];
  @State reportDescription: string = '';
  @State maxDlgWidth: number = 0;
  @State holdingState: motion.HoldingHandStatus = motion.HoldingHandStatus.NOT_HELD;

  aboutToAppear(): void {
    this.getScreenWidth();
    this.selectedReason = this.params.selectedReason;
  }

  getScreenWidth() {
    let displayClass: display.Display | null = null;
    try {
      displayClass = display.getDefaultDisplaySync();
      let screenW = this.getUIContext().px2vp(displayClass.width);
      this.maxDlgWidth = Math.min(screenW - 32, 400)
    } catch (e) {
      console.log(`Failed to get default display: Code ${e.code}`)
    }
  }

  @Builder
  ReportReasonItem(reason: string) {
    Row({ space: 10 }) {
      Radio({ value: reason, group: 'commentReportReason' })
        .checked(this.selectedReason === reason)
        .onChange((isChecked: boolean) => {
          if (isChecked) {
            this.selectedReason = reason;
          }
        })

      Text(reason)
        .fontSize(15)
        .fontColor('#1F2329')
        .layoutWeight(1)
    }
    .height(42)
    .onClick(() => {
      this.selectedReason = reason;
    })
  }

  build() {
    Column({ space: 14 }) {
      Text('评论举报')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor('#1F2329')

      Text('举报类型')
        .fontSize(14)
        .fontColor('#6B6F76')

      Column() {
        ForEach(REPORT_REASONS, (reason: string) => {
          this.ReportReasonItem(reason)
        }, (reason: string) => reason)
      }

      Text('举报原因')
        .fontSize(14)
        .fontColor('#6B6F76')

      TextArea({
        placeholder: '请描述具体原因',
        text: this.reportDescription
      })
        .height(88)
        .fontSize(14)
        .fontColor('#1F2329')
        .placeholderColor('#9B9EA6')
        .backgroundColor('#F7F8FA')
        .borderRadius(8)
        .padding({
          left: 12,
          right: 12,
          top: 10,
          bottom: 10
        })
        .maxLength(200)
        .onChange((value: string) => {
          this.reportDescription = value;
        })

      Row({ space: 12 }) {
        Button('取消')
          .height(40)
          .layoutWeight(1)
          .borderRadius(20)
          .fontColor('#1F2329')
          .backgroundColor('#F1F2F5')
          .onClick(() => {
            this.params.onCancel();
          })

        Button('提交')
          .height(40)
          .layoutWeight(1)
          .borderRadius(20)
          .fontColor(Color.White)
          .backgroundColor('#1F2329')
          .onClick(() => {
            this.params.onSubmit(this.selectedReason, this.reportDescription.trim());
          })
      }
      .margin({ top: 6 })
    }
    .id('dialog_content')
    .constraintSize({ maxWidth: this.maxDlgWidth })
    .padding({
      left: 24,
      right: 24,
      top: 22,
      bottom: 18
    })
    .borderRadius(16)
    .backgroundColor(Color.White)
  }
}

@Entry
@Component
struct Index {
  @StorageLink('isHover') @Watch('onHalfFoldedChange') isHover: boolean = false;
  @StorageLink('creaseRegion') creaseRegion: number[] = [];
  @StorageLink('progress') progress: number = 0;
  @StorageLink('currentWidthBreakpoint') @Watch('onBreakpointChange') currentWidthBreakpoint: string =
    Const.BREAKPOINT_LG;
  @StorageLink('currentHeightBreakpoint') @Watch('onBreakpointChange') currentHeightBreakpoint: string =
    Const.BREAKPOINT_LG;
  @StorageLink('pageID') @Watch('onPageIDChange') pageID: number = 0;
  @StorageLink('reOnFoldStatusChange') @Watch('onRegister') reOnFoldStatusChange: boolean = false;
  @StorageLink('operateSpace') operateSpace: string = '70vp';
  @Provide('pageInfos') pageInfos: NavPathStack = new NavPathStack();
  @State commentVM: CommentViewModel = CommentViewModel.getInstance();
  @State playerVM: VideoPlayerViewModel = VideoPlayerViewModel.getInstance();
  @State foldVM: FoldStateViewModel = FoldStateViewModel.getInstance();
  @State isLandscape: boolean = false;
  private windowUtil?: WindowUtil;
  private avPlayerUtil?: AVPlayerUtil;
  private reportDialogNode: ComponentContent<ReportDialogParam> | null = null;
  private onDisplayChange: Callback<number> = (displayId: number): void => {
    this.syncScreenOrientation(displayId);
  };

  aboutToAppear(): void {
    AppStorage.setOrCreate<number>('pageID', 0);
    AppStorage.setOrCreate<Boolean>('reOnFoldStatusChange', false);
    AppStorage.setOrCreate<UIContext>('uiContext', this.getUIContext());
    AppStorage.setOrCreate<number>(Const.AV_PLAYER_PROGRESS, 0);
    AppStorage.setOrCreate<string>(Const.AV_PLAYER_CURRENT_TIME, '00:00:00');
    AppStorage.setOrCreate<string>(Const.AV_PLAYER_TOTAL_TIME, '00:00:00');
    AppStorage.setOrCreate<string>('avplayerState', '');

    this.avPlayerUtil = AVPlayerUtil.getInstance();
    this.windowUtil = WindowUtil.getInstance();
    if (this.windowUtil === undefined) {
      hilog.error(0x0000, TAG, `WindowUtil is undefined`);
      return;
    }

    this.playerVM.init(this.windowUtil);
    this.foldVM.init(this.getUIContext(), this.windowUtil);
    this.pageInfos = this.commentVM.pageInfos;

    DisplayUtil.getFoldCreaseRegion(this.getUIContext());
    this.syncScreenOrientation();
    this.foldVM.syncFoldState();
    this.windowUtil.setFullScreen();
    this.windowUtil.getMainWindow()?.on('windowSizeChange', () => {
      this.syncScreenOrientation();
      this.foldVM.onWindowSizeChange(
        this.currentWidthBreakpoint, this.currentHeightBreakpoint,
        this.isHover, this.playerVM.isFullScreen
      );
    });

    this.foldVM.register();
    this.registerScreenRotation();

    if (this.currentHeightBreakpoint === 'md' && this.currentWidthBreakpoint === 'md') {
      AppStorage.setOrCreate<string>('operateSpace', '70vp');
      this.windowUtil.setMainWindowOrientation(window.Orientation.AUTO_ROTATION_RESTRICTED);
    } else if (this.currentWidthBreakpoint === Const.BREAKPOINT_SM ||
      this.currentHeightBreakpoint === Const.BREAKPOINT_SM) {
      AppStorage.setOrCreate<string>('operateSpace', '50vp');
      this.windowUtil.setMainWindowOrientation(window.Orientation.AUTO_ROTATION_RESTRICTED);
    } else {
      AppStorage.setOrCreate<string>('operateSpace', '50vp');
      this.windowUtil.setMainWindowOrientation(window.Orientation.PORTRAIT);
    }
  }

  aboutToDisappear(): void {
    this.unregisterScreenRotation();
    this.foldVM.unregister();
    this.windowUtil?.offWindowSizeChange();
    this.avPlayerUtil?.release();
  }

  onHalfFoldedChange(): void {
    this.foldVM.onHalfFoldedChange(this.isHover, this.currentWidthBreakpoint, this.currentHeightBreakpoint);
  }

  onBreakpointChange(): void {
    this.syncScreenOrientation();
    if (this.shouldShowCommentSheetInLandscape()) {
      if (this.commentVM.isCommentCenterSheetShown) {
        return;
      }
      if (this.commentVM.isCommentSheetShown) {
        this.commentVM.showCommentCenterSheet();
        return;
      }
    }
    this.commentVM.onBreakpointChange(
      this.currentWidthBreakpoint, this.foldVM.isFoldableDevice, this.foldVM.currentFoldStatus
    );
  }

  onPageIDChange(): void {
    if (this.pageID !== 1 && !this.isHover) {
      AppStorage.setOrCreate<boolean>('isHover', false);
    }
  }

  onRegister(): void {
    this.foldVM.register();
  }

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

  updateCommentSheetDetentSelection(): void {
    if (this.isWindowLandscape()) {
      this.playerVM.commentSheetDetentSelection = SheetSize.LARGE;
      return;
    }
    this.playerVM.commentSheetDetentSelection = SheetSize.MEDIUM;
  }

  registerScreenRotation(): void {
    try {
      display.on('change', this.onDisplayChange);
    } catch (error) {
      hilog.error(0x0000, TAG, `register screen rotation failed: ${JSON.stringify(error)}`);
    }
  }

  unregisterScreenRotation(): void {
    try {
      display.off('change', this.onDisplayChange);
    } catch (error) {
      hilog.error(0x0000, TAG, `unregister screen rotation failed: ${JSON.stringify(error)}`);
    }
  }

  shouldShowCommentSheetInLandscape(): boolean {
    return this.isWindowLandscape() && this.isSmallScreenWindow();
  }

  isWindowLandscape(): boolean {
    try {
      let rect: window.Rect | undefined = this.windowUtil?.getMainWindow()?.getWindowProperties().windowRect;
      if (rect === undefined) {
        return this.isLandscape;
      }
      return rect.width > rect.height;
    } catch (error) {
      hilog.error(0x0000, TAG, `isWindowLandscape failed: ${JSON.stringify(error)}`);
      return this.isLandscape;
    }
  }

  isSmallScreenWindow(): boolean {
    try {
      let rect: window.Rect | undefined = this.windowUtil?.getMainWindow()?.getWindowProperties().windowRect;
      if (rect === undefined) {
        return this.currentWidthBreakpoint === Const.BREAKPOINT_SM;
      }
      let density: number = display.getDefaultDisplaySync().densityPixels;
      let minSideVp: number = Math.min(rect.width, rect.height) / density;
      return minSideVp < 600;
    } catch (error) {
      hilog.error(0x0000, TAG, `isSmallScreenWindow failed: ${JSON.stringify(error)}`);
      return this.currentWidthBreakpoint === Const.BREAKPOINT_SM;
    }
  }

  openCommentsFromPlayer(): void {
    this.syncScreenOrientation();
    if (this.shouldShowCommentSheetInLandscape()) {
      this.commentVM.closeCommentSplit();
      this.commentVM.showCommentCenterSheet();
      return;
    }
    this.commentVM.openComments(
      this.currentWidthBreakpoint, this.foldVM.isFoldableDevice, this.foldVM.currentFoldStatus
    );
  }

  exitFullScreenToPortrait(): void {
    this.playerVM.exitFullScreen(this.currentWidthBreakpoint, this.currentHeightBreakpoint);
    this.commentVM.dismissSheet();
    this.syncScreenOrientation();
  }

  openReportDialog(item: CommentInfo): void {
    if (this.reportDialogNode !== null) {
      return;
    }
    this.reportDialogNode = new ComponentContent(this.getUIContext(), wrapBuilder(ReportDialogBuilder),
      new ReportDialogParam(REPORT_REASONS[0], () => {
        this.closeReportDialog();
      }, (reason: string, description: string) => {
        this.submitReport(item, reason, description);
      }));
    let options: promptAction.BaseDialogOptions = {
      alignment: DialogAlignment.Center,
      autoCancel: true,
      onWillDisappear: () => {
        this.reportDialogNode?.dispose();
        this.reportDialogNode = null;
      }
    };
    this.getUIContext().getPromptAction().openCustomDialog(this.reportDialogNode, options).catch((error: Error) => {
      hilog.error(0x0000, TAG, `open report dialog failed: ${JSON.stringify(error)}`);
      this.reportDialogNode?.dispose();
      this.reportDialogNode = null;
    });
  }

  closeReportDialog(): void {
    if (this.reportDialogNode === null) {
      return;
    }
    this.getUIContext().getPromptAction().closeCustomDialog(this.reportDialogNode).catch((error: Error) => {
      hilog.error(0x0000, TAG, `close report dialog failed: ${JSON.stringify(error)}`);
    });
  }

  submitReport(item: CommentInfo, reason: string, description: string): void {
    hilog.info(0x0000, TAG, `comment ${item.id} reported, reason: ${reason}, description: ${description}`);
    try {
      this.getUIContext().getPromptAction().showToast({
        message: '举报已提交'
      });
    } catch (error) {
      hilog.error(0x0000, TAG, `show report toast failed: ${JSON.stringify(error)}`);
    }
    this.closeReportDialog();
  }

  @Builder
  FullScreenBackButton() {
    Image($r('app.media.back'))
      .height(40)
      .width(40)
      .fillColor(Color.White)
      .position({
        x: 24,
        y: this.isHover && this.creaseRegion.length > 1 ? this.creaseRegion[0] + this.creaseRegion[1] + 36 : 36
      })
      .onClick(() => {
        this.exitFullScreenToPortrait();
      })
  }

  @Builder
  CommentAvatar(item: CommentInfo) {
    if (item.id.endsWith('1') || item.id.endsWith('7')) {
      Image($r('app.media.avatar_real_1'))
        .width(40)
        .height(40)
        .borderRadius(20)
    } else if (item.id.endsWith('2') || item.id.endsWith('8')) {
      Image($r('app.media.avatar_real_2'))
        .width(40)
        .height(40)
        .borderRadius(20)
    } else if (item.id.endsWith('3') || item.id.endsWith('9')) {
      Image($r('app.media.avatar_real_3'))
        .width(40)
        .height(40)
        .borderRadius(20)
    } else if (item.id.endsWith('4') || item.id.endsWith('0')) {
      Image($r('app.media.avatar_real_4'))
        .width(40)
        .height(40)
        .borderRadius(20)
    } else if (item.id.endsWith('5')) {
      Image($r('app.media.avatar_real_5'))
        .width(40)
        .height(40)
        .borderRadius(20)
    } else {
      Image($r('app.media.avatar_real_6'))
        .width(40)
        .height(40)
        .borderRadius(20)
    }
  }

  @Builder
  CommentContent() {
    Column() {
      List({ space: 0 }) {
        ForEach(this.commentVM.comments, (item: CommentInfo) => {
          ListItem() {
            Column() {
              Row({ space: 12 }) {
                this.CommentAvatar(item)

                Column({ space: 5 }) {
                  Text(item.nickname)
                    .fontSize(12)
                    .fontColor('#8A8F99')
                    .width('100%')

                  Text(item.content)
                    .fontSize(15)
                    .fontColor('#161823')
                    .lineHeight(22)
                    .width('100%')

                  Row({ space: 10 }) {
                    Text(item.publishTime)
                      .fontSize(12)
                      .fontColor('#A1A5AD')

                    Text('回复')
                      .fontSize(12)
                      .fontColor('#6B6F76')

                    Blank()

                    Button({ type: ButtonType.Circle, stateEffect: true }) {
                      Image($r('app.media.complain'))
                        .width(16)
                        .height(16)
                        .fillColor('#A1A5AD')
                    }
                    .id('comment_complain')
                    .width(24)
                    .height(24)
                    .backgroundColor(Color.Transparent)
                    .onClick(() => {
                      this.openReportDialog(item);
                    })
                  }
                  .height(24)
                  .width('100%')
                  .alignItems(VerticalAlign.Center)
                }
                .layoutWeight(1)
              }
              .width('100%')
              .alignItems(VerticalAlign.Top)
              .padding({ top: 10, bottom: 10 })

              Divider()
                .strokeWidth(0.5)
                .color('#F1F2F5')
                .margin({ left: 52 })
            }
            .width('100%')
          }
        }, (item: CommentInfo) => {
          return item.id;
        })

        if (this.commentVM.isLoadingMoreComments) {
          ListItem() {
            Row() {
              LoadingProgress()
                .width(16)
                .height(16)
                .color('#8A8F99')

              Text('评论加载中...')
                .fontSize(13)
                .fontColor('#8A8F99')
                .margin({ left: 8 })
            }
            .width('100%')
            .height(38)
            .justifyContent(FlexAlign.Center)
          }
        }
      }
      .width('100%')
      .layoutWeight(1)
      .padding({
        left: 16,
        right: 16,
        top: 10
      })
      .onReachEnd(() => {
        this.commentVM.loadMoreComments();
      })

      Row({ space: 12 }) {
        TextInput({
          placeholder: '说点什么...',
          text: this.commentVM.commentText
        })
          .fontSize(14)
          .height(44)
          .layoutWeight(1)
          .backgroundColor('#F1F2F5')
          .borderRadius(22)
          .id('comment_input')
          .padding({ left: 16, right: 16 })
          .onChange((value: string) => {
            this.commentVM.commentText = value;
          })

        Button('发布')
          .height(44)
          .width(72)
          .borderRadius(22)
          .backgroundColor('#1F2329')
          .fontColor(Color.White)
          .onClick(() => {
            this.commentVM.publishComment();
          })
      }
      .width('100%')
      .padding({
        left: 16,
        right: 16,
        top: 12,
        bottom: 16
      })
      .backgroundColor(Color.White)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Color.White)
    .padding({ top: 0 })
    .id("comment_bindSheet")
  }

  @Builder
  CommentSheet() {
    this.CommentContent()
  }

  @Builder
  CommentSplitDestination() {
    NavDestination() {
      Column() {
        Row() {
          Text('评论')
            .fontSize(18)
            .fontWeight(FontWeight.Medium)
            .fontColor('#1F2329')
            .layoutWeight(1)

          Button({ type: ButtonType.Circle, stateEffect: true }) {
            Image($r('app.media.ic_public_close'))
              .width(24)
              .height(24)
          }
          .width(40)
          .height(40)
          .backgroundColor('#F1F2F5')
          .id('closeSplitBtn')
          .onClick(() => {
            this.commentVM.closeCommentSplit();
          })
        }
        .width('100%')
        .height(56)
        .padding({ left: 16, right: 16 })
        .backgroundColor(Color.White)

        Column() {
          this.CommentContent()
        }
        .width('100%')
        .layoutWeight(1)
      }
      .width('100%')
      .height('100%')
      .backgroundColor(Color.White)
    }
    .hideTitleBar(true)
    .onBackPressed(() => {
      this.commentVM.closeCommentSplit();
      return true;
    })
  }

  @Builder
  CommentPageMap(name: string) {
    if (name === COMMENT_DESTINATION_NAME) {
      this.CommentSplitDestination()
    }
  }

  @Builder
  PlayerContent() {
    // [Start folder_stack]
    FolderStack({ upperItems: ['upper'] }) {
      VideoPlayView({
        avPlayerUtil: this.avPlayerUtil,
        isFullScreen: this.playerVM.isFullScreen,
        showCommentButton: !this.playerVM.isFullScreen && !this.isHover,
        showFullScreenButton: !this.playerVM.isFullScreen && !this.isHover,
        onCommentClick: () => {
          this.openCommentsFromPlayer();
        },
        onFullScreenClick: () => {
          this.playerVM.enterFullScreen();
        }
      })
        .id('upper')

      if (this.playerVM.isFullScreen || this.isHover) {
        VideoControlView({
          avPlayerUtil: this.avPlayerUtil,
          showExitFullScreenButton: this.playerVM.isFullScreen && this.isSmallScreenWindow(),
          onCommentClick: () => {
            this.openCommentsFromPlayer();
          },
          onExitFullScreenClick: () => {
            this.exitFullScreenToPortrait();
          }
        })
      }

      if (this.playerVM.isFullScreen) {
        this.FullScreenBackButton()
      }
    }
    // [End folder_stack]
    .alignContent(Alignment.Center)
    .backgroundColor(Color.Black)
    .width('100%')
    .height('100%')
  }

  build() {
    Stack() {
      if (this.commentVM.isCommentCenterSheetShown) {
        Navigation(this.pageInfos) {
          this.PlayerContent()
        }
        .mode(this.commentVM.isCommentSplitShown ? NavigationMode.Split : NavigationMode.Stack)
        .navBarWidth(this.commentVM.getCommentNavBarWidth(this.currentWidthBreakpoint))
        .navBarWidthRange(['50%', '50%'])
        .minContentWidth(300)
        .hideTitleBar(true)
        .hideToolBar(true)
        .navDestination(this.CommentPageMap)
        .backgroundColor(Color.Black)
        .width('100%')
        .height('100%')
        .bindSheet(this.commentVM.isCommentCenterSheetShown, this.CommentSheet(), {
          title: { title: '评论' },
          preferType: SheetType.CENTER,
          detents: [SheetSize.MEDIUM, SheetSize.LARGE],
          detentSelection: this.playerVM.commentSheetDetentSelection,
          showClose: true,
          enableHoverMode: true,
          keyboardAvoidMode: SheetKeyboardAvoidMode.TRANSLATE_AND_RESIZE,
          onDisappear: () => {
            this.commentVM.isCommentCenterSheetShown = false;
          }
        })
      } else {
        Navigation(this.pageInfos) {
          this.PlayerContent()
        }
        .mode(this.commentVM.isCommentSplitShown ? NavigationMode.Split : NavigationMode.Stack)
        .navBarWidth(this.commentVM.getCommentNavBarWidth(this.currentWidthBreakpoint))
        .navBarWidthRange(['50%', '50%'])
        .minContentWidth(300)
        .hideTitleBar(true)
        .hideToolBar(true)
        .navDestination(this.CommentPageMap)
        .backgroundColor(Color.Black)
        .width('100%')
        .height('100%')
        .bindSheet(this.commentVM.isCommentSheetShown, this.CommentSheet(), {
          title: { title: '评论' },
          preferType: SheetType.BOTTOM,
          detents: [SheetSize.MEDIUM, SheetSize.LARGE],
          detentSelection: this.playerVM.commentSheetDetentSelection,
          showClose: true,
          enableHoverMode: true,
          keyboardAvoidMode: SheetKeyboardAvoidMode.TRANSLATE_AND_RESIZE,
          onDisappear: () => {
            this.commentVM.isCommentSheetShown = false;
          }
        })
      }

      Row() {
        Text(this.commentVM.isCommentSheetShown || this.commentVM.isCommentCenterSheetShown ? '1' : '0')
          .visibility(Visibility.Hidden)
          .id('flag_isCommentSheetShown')
        Text(this.commentVM.isCommentSplitShown ? '1' : '0')
          .visibility(Visibility.Hidden)
          .id('flag_isCommentSplitShown')
      }
      .visibility(Visibility.Hidden)
    }
    .width('100%')
    .height('100%')
  }
}
