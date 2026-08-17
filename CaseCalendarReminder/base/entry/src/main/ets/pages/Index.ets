import {
  CalendarReminder,
  EventInfoDTO,
  CalendarReminderFormMode,
  goToEventDetailPage,
  PermissionUtils,
  EventService
} from 'calendar_reminder';
import { common } from '@kit.AbilityKit';
import { calendarManager as calendarMgr } from '@kit.CalendarKit';

@Entry
@ComponentV2
struct Index {

  private navPathStack: NavPathStack = new NavPathStack();

  private uiContext: UIContext = this.getUIContext();

  private abilityContext: common.UIAbilityContext = this.uiContext.getHostContext() as common.UIAbilityContext;

  private eventService: EventService = new EventService(this.abilityContext);

  private calendarReminder: CalendarReminder = new CalendarReminder(this.uiContext)
    .onConfirm((dto: EventInfoDTO) => {
      this.eventInfo = dto;
      this.saveOrUpdateEvent(dto);
      this.calendarReminder.close();
    });

  @Local
  private eventInfo: EventInfoDTO | undefined = undefined;

  public build(): void {
    Navigation(this.navPathStack) {
      Column({ space: 20 }) {
        Button('权限申请')
          .id('btn_permission')
          .width(180)
          .onClick(async () => {
            if (await PermissionUtils.requestCalendarPermissions(this.abilityContext)) {
              this.showToast('权限申请成功');
            } else {
              this.showToast('权限申请失败');
            }
          })
        Button(Boolean(this.eventInfo) ? '编辑日程' : '添加日程')
          .id('btn_add_schedule')
          .width(180)
          .onClick(async () => {
            if (this.eventInfo) {
              this.calendarReminder
                .reset()
                .setFormMode(CalendarReminderFormMode.EDIT)
                .setEventInfo(this.eventInfo)
                .open();
            } else {
              this.calendarReminder.reset().open();
            }
          })
        Button('查看日程详情')
          .id('btn_view_detail')
          .width(180)
          .enabled(Boolean(this.eventInfo))
          .onClick(() => {
            if (this.eventInfo) {
              goToEventDetailPage(this.navPathStack, {
                eventInfo: this.eventInfo,
                onEventChanged: (dto: EventInfoDTO, sync: Callback<EventInfoDTO>) => {
                  this.eventInfo = dto;
                  this.saveOrUpdateEvent(dto).then(() => sync(dto));
                },
                onEventDeleted: (dto: EventInfoDTO) => {
                  this.eventInfo = undefined;
                  this.deleteEvent(dto);
                  this.navPathStack.pop();
                }
              });
            }
          })
        Button('注入测试日程')
          .id('btn_inject_mock')
          .width(180)
          .onClick(() => {
            const now: Date = new Date();
            const start: Date = new Date(now);
            const end: Date = new Date(now);
            start.setHours(start.getHours() + 1, 0, 0, 0);
            end.setHours(end.getHours() + 2, 0, 0, 0);
            this.eventInfo = {
              type: calendarMgr.EventType.NORMAL,
              title: '测试日程',
              startTime: start.getTime(),
              endTime: end.getTime(),
              isAllDay: false,
              isLunar: false,
            };
            this.showToast('已注入测试日程');
          })
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Center)
    }
    .hideTitleBar(true)
    .mode(NavigationMode.Stack)
  }

  private async saveOrUpdateEvent(dto: EventInfoDTO): Promise<void> {
    try {
      if (dto.eventId && await this.eventService.getEvent(dto.eventId)) {
        await this.eventService.updateEvent(dto);
      } else {
        dto.eventId = await this.eventService.addEvent(dto);
      }
      this.showToast('保存成功');
    } catch (e) {
      this.showToast(e.message ?? 'unknown error');
    }
  }

  private async deleteEvent(dto: EventInfoDTO): Promise<void> {
    try {
      if (dto.eventId === undefined) {
        return;
      }
      this.eventService.deleteEvent(dto.eventId);
      this.showToast('删除成功');
    } catch (e) {
      this.showToast(e.message ?? 'unknown error');
    }
  }

  private showToast(msg: string): void {
    try {
      this.uiContext.getPromptAction().showToast({ message: msg });
    } catch (e) {
      console.error(e);
    }
  }
}