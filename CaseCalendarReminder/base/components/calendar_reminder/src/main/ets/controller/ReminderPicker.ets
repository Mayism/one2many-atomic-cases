import { ComponentContent, ImmersiveMode, LevelMode, PromptAction } from '@kit.ArkUI';

import { ReminderPickerVM } from '../viewmodels/ReminderPickerVM';
import { ReminderPickerContent } from '../components/ReminderPickerContent';
import { Logger } from '../utils/Logger';
import { NormalizedError } from '../utils/NormalizedError';

export class ReminderPicker {

  private uiContext: UIContext;

  private promptAction: PromptAction;

  private model: ReminderPickerVM = new ReminderPickerVM();

  private node: ComponentContent<ReminderPickerVM> | null = null;

  public setReminderTime(time: number[]): ReminderPicker {
    this.model.reminderTime = time;
    return this;
  }

  public setAllDay(isAllDay: boolean): ReminderPicker {
    this.model.isAllDay = isAllDay;
    return this;
  }

  public onConfirm(callback: (reminderTime: number[]) => void): ReminderPicker {
    this.model.onConfirm = callback;
    return this;
  }

  public onWillDismiss(callback: (reason: DismissReason) => void): ReminderPicker {
    this.model.onWillDismiss = callback;
    return this;
  }

  public async open(): Promise<boolean> {
    if (this.model.isOpen || this.node) {
      return false;
    }
    try {
      this.model.isOpen = true;
      this.node = new ComponentContent(this.uiContext, wrapBuilder(buildReminderPickerContent), this.model);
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
function buildReminderPickerContent(model: ReminderPickerVM): void {
  ReminderPickerContent({ model: model })
}
