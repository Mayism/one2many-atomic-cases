import { ComponentContent } from '@kit.ArkUI';

import { CalendarReminderVM } from '../viewmodels/CalendarReminderVM';
import { EventInfoVM } from '../viewmodels/EventInfoVM';
import { EventInfoDTO } from '../models/EventInfoDTO';
import { CalendarReminderContent } from '../components/CalendarReminderContent';
import { Logger } from '../utils/Logger';
import { NormalizedError } from '../utils/NormalizedError';
import { CalendarReminderFormMode } from '../common/CustomTypes';

export class CalendarReminder {

  private uiContext: UIContext;

  private model: CalendarReminderVM = new CalendarReminderVM();

  private node: ComponentContent<CalendarReminderVM> | null = null;

  public reset(): CalendarReminder {
    this.model.reset();
    return this;
  }

  public setFormMode(mode: CalendarReminderFormMode): CalendarReminder {
    this.model.formMode = mode;
    return this;
  }

  public setEventInfo(dto: EventInfoDTO): CalendarReminder {
    this.model.eventInfo = EventInfoVM.from(dto);
    return this;
  }

  public onConfirm(callback: (dto: EventInfoDTO) => Promise<void> | void): CalendarReminder {
    this.model.onConfirm = callback;
    return this;
  }

  public onWillDismiss(callback: (reason: DismissReason) => void): CalendarReminder {
    this.model.onWillDismiss = callback;
    return this;
  }

  public onWillSpringBackWhenDismiss(callback: (action: SpringBackAction) => void): CalendarReminder {
    this.model.onWillSpringBackWhenDismiss = callback;
    return this;
  }

  public async open(): Promise<boolean> {
    if (this.model.isOpen || this.node) {
      return false;
    }
    try {
      this.model.isOpen = true;
      this.node = new ComponentContent(this.uiContext, wrapBuilder(buildCalendarReminderContent), this.model);
      await this.uiContext.openBindSheet(this.node, {
        height: SheetSize.LARGE,
        preferType: SheetType.BOTTOM,
        showClose: false,
        enableOutsideInteractive: false,
        onWillDismiss: (action: DismissSheetAction) => this.model.onWillDismiss(action.reason),
        onWillSpringBackWhenDismiss: (action: SpringBackAction) => this.model.onWillSpringBackWhenDismiss(action),
        onTypeDidChange: (type: SheetType) => this.model.sheetType = type,
        backgroundColor: $r('sys.color.background_secondary'),
        keyboardAvoidMode: SheetKeyboardAvoidMode.RESIZE_ONLY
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
        await this.uiContext.closeBindSheet(this.node);
      } catch (e) {
        Logger.error(NormalizedError.from(e).toLogLine());
      } finally {
        this.node = null;
      }
    }
  }

  constructor(uiContext: UIContext) {
    this.uiContext = uiContext;
    this.model.close = () => this.close();
    this.model.onWillDismiss = () => this.close();
  }
}

@Builder
function buildCalendarReminderContent(model: CalendarReminderVM): void {
  CalendarReminderContent({ model: model })
}
