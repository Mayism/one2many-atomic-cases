import { calendarManager as calendarMgr } from '@kit.CalendarKit';
import { EventInfoVM } from './EventInfoVM';
import { EventInfoDTO } from '../models/EventInfoDTO';
import { CalendarReminderFormMode } from '../common/CustomTypes';

@ObservedV2
export class CalendarReminderVM {

  @Trace
  private _normalEventInfo: EventInfoVM = new EventInfoVM(calendarMgr.EventType.NORMAL);

  @Trace
  private _importantEventInfo: EventInfoVM = new EventInfoVM(calendarMgr.EventType.IMPORTANT);

  @Trace
  public eventType: calendarMgr.EventType = calendarMgr.EventType.NORMAL;

  @Trace
  public formMode: CalendarReminderFormMode = CalendarReminderFormMode.CREATE;

  @Trace
  public isOpen: boolean = false;

  @Trace
  public sheetType: SheetType | undefined = SheetType.BOTTOM;

  @Trace
  public onConfirm: (dto: EventInfoDTO) => void = () => {};

  @Trace
  public onWillDismiss: Callback<DismissReason> = () => {};

  @Trace
  public onWillSpringBackWhenDismiss: Callback<SpringBackAction> = () => {};

  @Trace
  public close: () => void = () => {};

  public reset(): void {
    this._normalEventInfo = new EventInfoVM(calendarMgr.EventType.NORMAL);
    this._importantEventInfo = new EventInfoVM(calendarMgr.EventType.IMPORTANT);
    this.eventType = calendarMgr.EventType.NORMAL;
    this.formMode = CalendarReminderFormMode.CREATE;
  }

  public get eventInfo(): EventInfoVM {
    if (this.eventType === calendarMgr.EventType.NORMAL) {
      return this._normalEventInfo;
    } else {
      return this._importantEventInfo;
    }
  }

  public set eventInfo(eventInfo: EventInfoVM) {
    if (eventInfo.type === calendarMgr.EventType.NORMAL) {
      this._normalEventInfo = eventInfo;
      this.eventType = calendarMgr.EventType.NORMAL;
    } else if (eventInfo.type === calendarMgr.EventType.IMPORTANT) {
      this._importantEventInfo = eventInfo;
      this.eventType = calendarMgr.EventType.IMPORTANT;
    }
  }
}
