import { window } from '@kit.ArkUI';
import { WindowUtil } from '../common/utils/WindowUtil';

@Observed
export class VideoPlayerViewModel {
  static readonly instance: VideoPlayerViewModel = new VideoPlayerViewModel();
  private constructor() {
  }

  isFullScreen: boolean = false;
  commentSheetDetentSelection: SheetSize = SheetSize.MEDIUM;
  private windowUtil?: WindowUtil;

  static getInstance(): VideoPlayerViewModel {
    return VideoPlayerViewModel.instance;
  }

  init(windowUtil: WindowUtil): void {
    this.windowUtil = windowUtil;
  }

  enterFullScreen(): void {
    this.isFullScreen = true;
    AppStorage.setOrCreate<number>('pageID', 1);
    this.windowUtil?.disableWindowSystemBar();
    this.windowUtil?.setMainWindowOrientation(window.Orientation.LANDSCAPE);
  }

  exitFullScreen(currentWidthBreakpoint: string, currentHeightBreakpoint: string): void {
    this.isFullScreen = false;
    AppStorage.setOrCreate<number>('pageID', 0);
    AppStorage.setOrCreate<boolean>('isHover', false);
    this.windowUtil?.enableWindowSystemBar();
    if (currentHeightBreakpoint === 'md' && currentWidthBreakpoint === 'md') {
      this.windowUtil?.setMainWindowOrientation(window.Orientation.AUTO_ROTATION_RESTRICTED);
    } else {
      this.windowUtil?.setMainWindowOrientation(window.Orientation.PORTRAIT);
    }
  }
}
