import { hilog } from '@kit.PerformanceAnalysisKit';
import { display, window } from '@kit.ArkUI';
import { CommonConstants as Const } from '../common/CommonConstants';
import { AVPlayerUtil } from '../common/utils/AVPlayerUtil';
import { WindowUtil } from '../common/utils/WindowUtil';
import { DisplayUtil } from '../common/utils/DisplayUtil';
import { VideoControlView } from '../view/basicview/VideoControlView';
import { VideoPlayView } from '../view/basicview/VideoPlayView';
import { CommentViewModel, CommentInfo } from '../viewmodel/CommentViewModel';
import { VideoPlayerViewModel } from '../viewmodel/VideoPlayerViewModel';
import { FoldStateViewModel } from '../viewmodel/FoldStateViewModel';

const TAG: string = 'INDEX';

@Entry
@Component
struct Index {
  @StorageLink('isHover') @Watch('onHalfFoldedChange') isHover: boolean = false;
  @StorageLink('creaseRegion') creaseRegion: number[] = [];
  @StorageLink('progress') progress: number = 0;
  @StorageLink('currentWidthBreakpoint') currentWidthBreakpoint: string =
    Const.BREAKPOINT_LG;
  @StorageLink('currentHeightBreakpoint') currentHeightBreakpoint: string =
    Const.BREAKPOINT_LG;
  @StorageLink('pageID') @Watch('onPageIDChange') pageID: number = 0;
  @StorageLink('reOnFoldStatusChange') @Watch('onRegister') reOnFoldStatusChange: boolean = false;
  @StorageLink('operateSpace') operateSpace: string = '70vp';
  @Provide('pageInfos') pageInfos: NavPathStack = new NavPathStack();
  @State commentVM: CommentViewModel = CommentViewModel.getInstance();
  @State playerVM: VideoPlayerViewModel = VideoPlayerViewModel.getInstance();
  @State foldVM: FoldStateViewModel = FoldStateViewModel.getInstance();
  private windowUtil?: WindowUtil;
  private avPlayerUtil?: AVPlayerUtil;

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

    DisplayUtil.getFoldCreaseRegion(this.getUIContext());
    this.foldVM.syncFoldState();
    this.windowUtil.setFullScreen();
    this.windowUtil.getMainWindow()?.on('windowSizeChange', () => {
      this.foldVM.onWindowSizeChange(
        this.currentWidthBreakpoint, this.currentHeightBreakpoint,
        this.isHover, this.playerVM.isFullScreen
      );
    });

    this.foldVM.register();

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
    this.foldVM.unregister();
    this.windowUtil?.offWindowSizeChange();
    this.avPlayerUtil?.release();
  }

  onHalfFoldedChange(): void {
    this.foldVM.onHalfFoldedChange(this.isHover, this.currentWidthBreakpoint, this.currentHeightBreakpoint);
  }

  onPageIDChange(): void {
    if (this.pageID !== 1 && !this.isHover) {
      AppStorage.setOrCreate<boolean>('isHover', false);
    }
  }

  onRegister(): void {
    this.foldVM.register();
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
    this.commentVM.showCommentSheet();
  }

  exitFullScreenToPortrait(): void {
    this.playerVM.exitFullScreen(this.currentWidthBreakpoint, this.currentHeightBreakpoint);
    this.commentVM.dismissSheet();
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
        ForEach(this.commentVM.comments, (item: CommentInfo, index: number) => {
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
            .id(`comment_${index}`)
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
  PlayerContent() {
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
    .alignContent(Alignment.Center)
    .backgroundColor(Color.Black)
    .width('100%')
    .height('100%')
  }

  build() {
    Stack() {
      Column() {
        this.PlayerContent()
      }
      .width('100%')
      .height('100%')
      .bindSheet(this.commentVM.isCommentSheetShown, this.CommentSheet(), {
        title: { title: '评论' },
        preferType: SheetType.CENTER,
        height: SheetSize.MEDIUM,
        showClose: true,
        onDisappear: () => {
          this.commentVM.isCommentSheetShown = false;
        }
      })
    }
    .width('100%')
    .height('100%')
  }
}
