import { calendarManager as calendarMgr } from '@kit.CalendarKit';
import { CalendarReminderFormMode, EventDetailPageParams } from '../common/CustomTypes';
import { EventInfoDTO } from '../models/EventInfoDTO';
import { EventInfoVM } from '../viewmodels/EventInfoVM';
import { CalendarReminderVM } from '../viewmodels/CalendarReminderVM';
import { CalendarReminder } from '../controller/CalendarReminder';
import { CircleButton } from '../components/CircleButton';
import { CalendarReminderContent } from '../components/CalendarReminderContent';

@ComponentV2
struct EventDetailPage {

  private model: CalendarReminderVM = new CalendarReminderVM();

  private uiContext: UIContext = this.getUIContext();

  private navPathStack: NavPathStack | undefined = undefined;

  private onEventChanged: (dto: EventInfoDTO, sync: Callback<EventInfoDTO>) => void = () => {};

  private onEventDeleted: (dto: EventInfoDTO) => void = () => {};

  private calendarReminder: CalendarReminder = new CalendarReminder(this.uiContext)
    .onConfirm((dto: EventInfoDTO) => {
      this.model.eventInfo = EventInfoVM.from(dto);
      this.calendarReminder.close();
      this.onEventChanged(dto, (updated: EventInfoDTO) => {
        this.model.eventInfo = EventInfoVM.from(updated);
      });
    });

  public aboutToAppear(): void {
    this.model.formMode = CalendarReminderFormMode.PREVIEW;
    this.model.sheetType = undefined;
  }

  public build(): void {
    NavDestination() {
      Column() {
        this.buildTitleBar()
        // 一多适配（GridRow/GridCol 12 栅格 + lg 8/12 居中）已移除；详情内容占满整屏宽度。
        CalendarReminderContent({ model: this.model })
          .id('schedule_detail_content')
          .layoutWeight(1)
      }
      .width('100%')
      .height('100%')
      .expandSafeArea([SafeAreaType.SYSTEM, SafeAreaType.CUTOUT], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
      .backgroundColor($r('sys.color.background_secondary'))
    }
    .hideTitleBar(true)
    .onReady((ctx: NavDestinationContext): void => {
      this.navPathStack = ctx.pathStack;
      if (ctx.pathInfo.param) {
        this.parseRouterParams(ctx.pathInfo.param as EventDetailPageParams);
      }
    })
  }

  @Builder
  private buildTitleBar(): void {
    Row() {
      CircleButton({
        symbol: $r('sys.symbol.chevron_backward'),
        symbolSize: 24
      })
        .onClick(() => this.navPathStack && this.navPathStack.pop())
      Text(this.model.eventInfo.type === calendarMgr.EventType.NORMAL ?  '日程详情' : '重要日详情')
        .fontSize($r('sys.float.Title_S'))
        .fontColor($r('sys.color.font_primary'))
        .fontWeight(FontWeight.Bold)
        .margin({ left: 8 })
        .layoutWeight(1)
        .maxLines(1)
      CircleButton({
        symbol: $r('sys.symbol.trash'),
        symbolSize: 24
      })
      .margin({ right: 8 })
      .onClick(() => {
          this.uiContext.showAlertDialog({
            message: '删除后将无法恢复，是否删除？',
            height: 120,
            buttons: [
              {
                value: '取消',
                fontColor: $r('sys.color.font_emphasize'),
                action: () => {}
              },
              {
                value: '删除',
                fontColor: $r('sys.color.warning'),
                action: () => this.onEventDeleted(this.model.eventInfo.toDTO())
              }
            ]
          });
        })
      CircleButton({
        symbol: $r('sys.symbol.square_and_pencil'),
        symbolSize: 24
      })
        .onClick(() => {
          this.calendarReminder
            .reset()
            .setFormMode(CalendarReminderFormMode.EDIT)
            .setEventInfo(this.model.eventInfo.toDTO())
            .open();
        })
    }
    .width('100%')
    .height(56)
    .padding({ left: 16, right: 16 })
  }

  private parseRouterParams(params: EventDetailPageParams): void {
    if (params.eventInfo) {
      this.model.eventInfo = EventInfoVM.from(params.eventInfo);
    }
    this.onEventChanged = params.onEventChanged ?? this.onEventChanged;
    this.onEventDeleted = params.onEventDeleted ?? this.onEventDeleted;
  }
}

@Builder
export function buildEventDetailPage(): void {
  EventDetailPage()
}

export function goToEventDetailPage(navPathStack: NavPathStack, params: EventDetailPageParams): void {
  navPathStack.pushPathByName('EventDetailPage', params);
}
