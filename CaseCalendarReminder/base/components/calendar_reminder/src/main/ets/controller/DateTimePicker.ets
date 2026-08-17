import { ComponentContent, ImmersiveMode, LevelMode, PromptAction } from '@kit.ArkUI';

import { DateTimePickerVM } from '../viewmodels/DateTimePickerVM';
import { DateTimePickerContent } from '../components/DateTimePickerContent';
import { Logger } from '../utils/Logger';
import { NormalizedError } from '../utils/NormalizedError';

export class DateTimePicker {

  private uiContext: UIContext;

  private promptAction: PromptAction;

  private model: DateTimePickerVM = new DateTimePickerVM();

  private node: ComponentContent<DateTimePickerVM> | null = null;

  /**
   * 设置选择器的起始日期。
   *
   * 注意事项：
   * 1. 日期的 '时分秒' 不受 start 影响，默认从 00:00:00 开始。
   * 2. 选择器依赖系统本地时区，以 Asia/Shanghai 为例，若希望选择器的起始日期显示 1970-01-01 00:00:00，则可使用以下两种方式：
   * -> new Date('1969-12-31T16:00:00Z')
   * -> new Date('1970-01-01T00:00:00')
   */
  public setStart(date: Date): DateTimePicker {
    this.model.start = new Date(date);
    return this;
  }

  /**
   * 设置选择器的结束日期。
   *
   * 注意事项：
   * 1. 日期的 '时分秒' 不受 end 影响，默认到 23:59:59 结束。
   * 2. 选择器依赖系统本地时区，以 Asia/Shanghai 为例，若希望选择器的结束日期显示 2100-12-31 23:59:59，则可使用以下两种方式：
   * -> new Date('2100-12-31T15:59:59Z')
   * -> new Date('2100-12-31T23:59:59')
   */
  public setEnd(date: Date): DateTimePicker {
    this.model.end = new Date(date);
    return this;
  }

  public setSelected(date: Date): DateTimePicker {
    this.model.selected = new Date(date);
    return this;
  }

  public setLunar(isLunar: boolean): DateTimePicker {
    this.model.isLunar = isLunar;
    return this;
  }

  public setTimePickerEnable(isEnable: boolean): DateTimePicker {
    this.model.isEnableTimePicker = isEnable;
    return this;
  }

  public onConfirm(callback: (date: Date, isLunar: boolean) => void): DateTimePicker {
    this.model.onConfirm = callback;
    return this;
  }

  public onWillDismiss(callback: (reason: DismissReason) => void): DateTimePicker {
    this.model.onWillDismiss = callback;
    return this;
  }

  public async open(): Promise<boolean> {
    if (this.model.isOpen || this.node) {
      return false;
    }
    try {
      this.model.isOpen = true;
      this.model = this.model.clone();
      this.node = new ComponentContent(this.uiContext, wrapBuilder(buildDateTimePickerContent), this.model);
      await this.promptAction.openCustomDialog(this.node, {
        alignment: DialogAlignment.Center,
        isModal: true,
        showInSubWindow: false,
        onWillDismiss: (action: DismissDialogAction) => this.model.onWillDismiss(action.reason),
        autoCancel: false,
        levelMode: LevelMode.OVERLAY,
        immersiveMode: ImmersiveMode.EXTEND
      });
      return true;
    } catch (e) {
      this.model.isOpen = false;
      this.node = null;
      Logger.error(NormalizedError.from(e).toLogLine());
      return false;
    }
  }

  public async close(): Promise<void> {
    if (this.model.isOpen && this.node) {
      this.model.isOpen = false;
      try {
        await this.promptAction.closeCustomDialog(this.node);
      } catch (e) {
        Logger.error(NormalizedError.from(e).toLogLine());
      } finally {
        this.node = null;
      }
    }
  }

  constructor(uiContext: UIContext) {
    this.uiContext = uiContext;
    this.promptAction = uiContext.getPromptAction();
    this.model.close = () => this.close();
    this.model.onWillDismiss = () => this.close();
  }
}

@Builder
function buildDateTimePickerContent(model: DateTimePickerVM): void {
  DateTimePickerContent({ model: model })
}
