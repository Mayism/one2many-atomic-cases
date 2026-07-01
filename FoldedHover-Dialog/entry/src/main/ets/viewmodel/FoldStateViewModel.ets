import { hilog } from '@kit.PerformanceAnalysisKit';
import { display, window } from '@kit.ArkUI';
import { WindowUtil } from '../common/utils/WindowUtil';
import { DisplayUtil } from '../common/utils/DisplayUtil';
import { CommentViewModel } from './CommentViewModel';

const TAG: string = 'FoldStateVM';

@Observed
export class FoldStateViewModel {
  static readonly instance: FoldStateViewModel = new FoldStateViewModel();
  private constructor() {
  }

  isFoldableDevice: boolean = false;
  isFolded: boolean = true;
  currentFoldStatus: display.FoldStatus = display.FoldStatus.FOLD_STATUS_UNKNOWN;
  private uiContext?: UIContext;
  private windowUtil?: WindowUtil;
  private isRegistered: boolean = false;

  static getInstance(): FoldStateViewModel {
    return FoldStateViewModel.instance;
  }

  init(uiContext: UIContext, windowUtil: WindowUtil): void {
    this.uiContext = uiContext;
    this.windowUtil = windowUtil;
  }

  getUiContext(): UIContext | undefined {
    return this.uiContext;
  }

  getWindowUtil(): WindowUtil | undefined {
    return this.windowUtil;
  }

  onWindowSizeChange(currentWidthBreakpoint: string, currentHeightBreakpoint: string,
    isHover: boolean, isFullScreen: boolean): void {
    if (this.uiContext) {
      DisplayUtil.getFoldCreaseRegion(this.uiContext);
    }
    if (currentHeightBreakpoint === 'md' && currentWidthBreakpoint === 'md') {
      AppStorage.setOrCreate<string>('operateSpace', '70vp');
      if (isHover || isFullScreen) {
        this.windowUtil?.setMainWindowOrientation(window.Orientation.AUTO_ROTATION_LANDSCAPE_RESTRICTED);
      } else {
        this.windowUtil?.setMainWindowOrientation(window.Orientation.AUTO_ROTATION_RESTRICTED);
      }
    } else {
      AppStorage.setOrCreate<string>('operateSpace', '50vp');
      if (!isFullScreen && !isHover) {
        if (currentWidthBreakpoint === 'sm' || currentHeightBreakpoint === 'sm') {
          this.windowUtil?.setMainWindowOrientation(window.Orientation.AUTO_ROTATION_RESTRICTED);
        } else {
          this.windowUtil?.setMainWindowOrientation(window.Orientation.PORTRAIT);
        }
      } else {
        this.windowUtil?.setMainWindowOrientation(window.Orientation.AUTO_ROTATION_LANDSCAPE_RESTRICTED);
      }
    }
  }

  onFoldStatusChange(data: display.FoldStatus): void {
    try {
      if (this.windowUtil === undefined) {
        return;
      }
      let orientation: display.Orientation = display.getDefaultDisplaySync().orientation;

      if (this.uiContext) {
        DisplayUtil.getFoldCreaseRegion(this.uiContext);
      }
      if (data === display.FoldStatus.FOLD_STATUS_HALF_FOLDED &&
        (orientation === display.Orientation.LANDSCAPE ||
          orientation === display.Orientation.LANDSCAPE_INVERTED)) {
        AppStorage.setOrCreate<boolean>('isHover', true);
      } else {
        AppStorage.setOrCreate<boolean>('isHover', false);
      }
      this.updateFoldState(data);
    } catch (error) {
      hilog.error(0x0000, TAG, `onFoldStatusChange catch error, code: ${error.code}, message: ${error.message}`);
    }
  }

  updateFoldState(foldStatus: display.FoldStatus): void {
    this.currentFoldStatus = foldStatus;
    this.isFolded = foldStatus === display.FoldStatus.FOLD_STATUS_FOLDED;
    let commentVM: CommentViewModel = CommentViewModel.getInstance();
    if (this.isFolded) {
      commentVM.closeCommentSplit();
      return;
    }
    if (commentVM.isCommentSheetShown || commentVM.isCommentCenterSheetShown) {
      commentVM.isCommentSheetShown = false;
      commentVM.isCommentCenterSheetShown = false;
      commentVM.showCommentSplit();
    }
  }

  syncFoldState(): void {
    try {
      this.isFoldableDevice = display.isFoldable();
      if (this.isFoldableDevice) {
        this.updateFoldState(display.getFoldStatus());
      }
    } catch (error) {
      hilog.error(0x0000, TAG, `syncFoldState catch error, code: ${error.code}, message: ${error.message}`);
    }
  }

  onHalfFoldedChange(isHover: boolean, currentWidthBreakpoint: string,
    currentHeightBreakpoint: string): void {
    if (isHover) {
      if (this.uiContext) {
        DisplayUtil.getFoldCreaseRegion(this.uiContext);
      }
      this.windowUtil?.setMainWindowOrientation(window.Orientation.AUTO_ROTATION_LANDSCAPE_RESTRICTED);
    } else {
      if (currentHeightBreakpoint === 'md' && currentWidthBreakpoint === 'md') {
        this.windowUtil?.setMainWindowOrientation(window.Orientation.AUTO_ROTATION_RESTRICTED);
      }
    }
  }

  register(): void {
    if (this.isRegistered) {
      return;
    }
    try {
      display.on('foldStatusChange', (data: display.FoldStatus) => {
        this.onFoldStatusChange(data);
      });
      this.isRegistered = true;
    } catch (exception) {
      hilog.error(0x0000, TAG, 'Failed to register onFoldStatusChange callback. Code: ' + JSON.stringify(exception));
    }
  }

  unregister(): void {
    try {
      display.off('foldStatusChange');
      this.isRegistered = false;
    } catch (exception) {
      hilog.error(0x0000, TAG, 'Failed to unregister callback. Code: ' + JSON.stringify(exception));
    }
  }
}
