import { inputMethod } from '@kit.IMEKit';
import { common } from '@kit.AbilityKit';
import { calendarManager as calendarMgr} from '@kit.CalendarKit';

import { CircleButton } from './CircleButton';
import { SimpleSegmentButton } from './SimpleSegmentButton';
import { FunctionalRow } from './FunctionalRow';
import { CalendarReminderVM } from '../viewmodels/CalendarReminderVM';
import { DateUtils } from '../utils/DateUtils';
import { Logger } from '../utils/Logger';
import { NormalizedError } from '../utils/NormalizedError';
import { WindowListener } from '../utils/WindowListener';
import { DateTimePicker } from '../controller/DateTimePicker';
import { ReminderPicker } from '../controller/ReminderPicker';
import { SegmentButtonItem, RecurrenceRule, FunctionalMode, CalendarReminderFormMode } from '../common/CustomTypes';
import { RecurrenceRuleConfig } from '../common/CommonConst';

const SEGMENT_BUTTON_ITEMS: SegmentButtonItem[] = [
  {
    id: calendarMgr.EventType.NORMAL,
    label: '日程'
  },
  {
    id: calendarMgr.EventType.IMPORTANT,
    label: '重要日'
  }
];

@ComponentV2
export struct CalendarReminderContent {

  @Param @Require
  public model: CalendarReminderVM;

  private uiContext: UIContext = this.getUIContext();

  private abilityContext: common.UIAbilityContext = this.uiContext.getHostContext() as common.UIAbilityContext;

  private scroller: Scroller = new Scroller();

  private dateTimePicker: DateTimePicker = new DateTimePicker(this.uiContext);

  private reminderPicker: ReminderPicker = new ReminderPicker(this.uiContext);

  private listener: WindowListener = new WindowListener(this.abilityContext);

  private cacheStartDate: Date = new Date(this.model.eventInfo.startDate);

  private cacheEndDate: Date = new Date(this.model.eventInfo.endDate);

  @Local
  private isShowRecurrenceMenu: boolean = false;

  @Computed
  private get title(): string {
    const operation: string = this.model.formMode === CalendarReminderFormMode.CREATE ? '添加' : '编辑';
    if (this.model.eventType === calendarMgr.EventType.NORMAL) {
      return `${operation}日程`;
    } else {
      return `${operation}重要日`;
    }
  }

  @Computed
  private get bottomPadding(): string {
    if (this.model.sheetType === SheetType.BOTTOM && this.listener.avoidBottom) {
      return `${this.listener.avoidBottom}px`;
    }
    return '12vp';
  }

  public aboutToAppear(): void {
    this.listener.start();
  }

  public aboutToDisappear(): void {
    this.listener.stop();
  }

  public build(): void {
    Column() {
      if (this.model.formMode !== CalendarReminderFormMode.PREVIEW) {
        this.buildTitleBar()
        if (this.model.formMode === CalendarReminderFormMode.CREATE) {
          SimpleSegmentButton({
            items: SEGMENT_BUTTON_ITEMS,
            initialSelectedIndex: this.model.eventType === calendarMgr.EventType.NORMAL ? 0 : 1,
            onSelectedIndexChange: (index: number): void => {
              this.model.eventType = SEGMENT_BUTTON_ITEMS[index].id;
              this.stopInput();
            }
          })
            .padding({ left: 16, right: 16, top: 8, bottom: 8 })
        }
      }
      Stack({ alignContent: Alignment.Center }) {
        Scroll() {
          Column({ space: 12 }) {
            this.buildMainInfoForm()
            this.buildRuleInfoForm()
            this.buildOtherInfoForm()
          }
          .constraintSize({ minHeight: '100%' })
          .padding({
            left: 16,
            right: 16,
            bottom: this.bottomPadding,
            top: this.model.formMode === CalendarReminderFormMode.PREVIEW ? 8 : 0
          })
        }
        .height('100%')
        .scrollBar(BarState.Auto)
        .edgeEffect(EdgeEffect.Spring)
        .onScrollStart(() => this.stopInput())
        if (this.model.sheetType !== undefined) {
          Column()
            .width('calc(100% - 32vp)')
            .height('100%')
            .borderRadius(20)
            .hitTestBehavior(HitTestMode.None)
            .outline({ width: 1, color: $r('sys.color.background_secondary') })
        }
      }
      .layoutWeight(1)
    }
    .id('add_schedule_dialog')
    .width('100%')
    .height('100%')
  }

  @Builder
  private buildTitleBar(): void {
    Row() {
      CircleButton({ symbol: $r('sys.symbol.xmark') })
        .onClick(() => this.model.onWillDismiss(DismissReason.CLOSE_BUTTON))
        .margin({ right: 8 })
      Text(this.title)
        .layoutWeight(1)
        .maxLines(1)
        .fontSize($r('sys.float.Title_S'))
        .fontColor($r('sys.color.font_primary'))
        .fontWeight(FontWeight.Bold)
      CircleButton({
        symbol: $r('sys.symbol.checkmark'),
        isEnabled: Boolean(this.model.eventInfo.title)
      })
      .onClick(() => {
          if (!this.model.eventInfo.title) {
            return;
          }
          this.model.onConfirm(this.model.eventInfo.toDTO());
        })
        .margin({ left: 8 })
    }
    .width('100%')
    .height(64)
    .padding({ left: 16, right: 16, top: 12, bottom: 12 })
  }

  @Builder
  private buildMainInfoForm(): void {
    Column() {
      FunctionalRow({
        label: this.model.eventType === calendarMgr.EventType.NORMAL ? '日程标题' : '考试、生日、重要日...',
        mode: FunctionalMode.TEXT_INPUT,
        isPreview: this.model.formMode === CalendarReminderFormMode.PREVIEW,
        showTopDivider: false,
        inputText: this.model.eventInfo.title,
        inputMaxLength: 5000,
        onTextChange: (text: string) => this.model.eventInfo.title = text
      })
      if (this.model.eventType === calendarMgr.EventType.NORMAL) {
        FunctionalRow({
          label: '全天',
          mode: FunctionalMode.TOGGLE,
          isPreview: this.model.formMode === CalendarReminderFormMode.PREVIEW,
          isToggleOn: this.model.eventInfo.isAllDay,
          onToggleChange: (isOn: boolean): void => {
            let start: Date = new Date(this.model.eventInfo.startDate);
            let end: Date = new Date(this.model.eventInfo.endDate);
            if (isOn) {
              this.cacheStartDate = new Date(start);
              this.cacheEndDate = new Date(end);
              start.setHours(0, 0, 0, 0);
              end.setHours(0, 0, 0, 0);
            } else {
              DateUtils.copyTimePart(start, this.cacheStartDate);
              DateUtils.copyTimePart(end, this.cacheEndDate);
              if (end.getTime() < start.getTime()) {
                end = new Date(start);
                end.setHours(end.getHours() + 1);
              }
            }
            this.model.eventInfo.startDate = start;
            this.model.eventInfo.endDate = end;
            this.model.eventInfo.isAllDay = isOn;
            this.model.eventInfo.reminderTime = [];
          }
        })
      }
      FunctionalRow({
        label: this.model.eventType === calendarMgr.EventType.NORMAL ? '开始' : '日期',
        mode: FunctionalMode.BUTTON,
        isPreview: this.model.formMode === CalendarReminderFormMode.PREVIEW,
        buttonText: this.model.eventInfo.startDateLabel,
        onButtonClick: (): void => {
          this.dateTimePicker
            .setLunar(this.model.eventInfo.isLunar)
            .setSelected(this.model.eventInfo.startDate)
            .setTimePickerEnable(
              !this.model.eventInfo.isAllDay && this.model.eventType === calendarMgr.EventType.NORMAL
            )
            .onConfirm((date: Date, isLunar: boolean) => {
              date.setSeconds(0, 0);
              this.model.eventInfo.startDate = date;
              if (date.getTime() > this.model.eventInfo.endDate.getTime()) {
                const end: Date = new Date(date);
                if (this.model.eventType === calendarMgr.EventType.NORMAL) {
                  end.setHours(end.getHours() + 1);
                }
                this.model.eventInfo.endDate = end;
              }
              this.model.eventInfo.changeLunar(isLunar);
              this.dateTimePicker.close();
            })
            .open();
        }
      })
      if (this.model.eventType === calendarMgr.EventType.NORMAL) {
        FunctionalRow({
          label: '结束',
          mode: FunctionalMode.BUTTON,
          isPreview: this.model.formMode === CalendarReminderFormMode.PREVIEW,
          buttonText: this.model.eventInfo.endDateLabel,
          onButtonClick: (): void => {
            this.dateTimePicker
              .setLunar(this.model.eventInfo.isLunar)
              .setSelected(this.model.eventInfo.endDate)
              .setTimePickerEnable(!this.model.eventInfo.isAllDay)
              .onConfirm((date: Date, isLunar: boolean) => {
                date.setSeconds(0, 0);
                if (date.getTime() < this.model.eventInfo.startDate.getTime()) {
                  this.showToast('结束时间无法小于开始时间');
                  return;
                }
                this.model.eventInfo.endDate = date;
                this.model.eventInfo.changeLunar(isLunar);
                this.dateTimePicker.close();
              })
              .open();
          }
        })
      }
    }
    .width('100%')
    .padding(4)
    .borderRadius(20)
    .backgroundColor($r('sys.color.comp_background_primary'))
  }

  @Builder
  private buildRuleInfoForm(): void {
    Column() {
      FunctionalRow({
        label: '提醒',
        mode: FunctionalMode.BUTTON,
        isPreview: this.model.formMode === CalendarReminderFormMode.PREVIEW,
        showTopDivider: false,
        buttonText: this.model.eventInfo.reminderLabels,
        onButtonClick: (): void => {
          this.reminderPicker
            .setAllDay(this.model.eventInfo.isAllDay)
            .setReminderTime(this.model.eventInfo.reminderTime)
            .onConfirm((time: number[]) => {
              this.model.eventInfo.reminderTime = time.sort((a, b) => a - b);
              this.reminderPicker.close();
            })
            .open();
        }
      })
      FunctionalRow({
        label: '重复',
        mode: FunctionalMode.BUTTON,
        isPreview: this.model.formMode === CalendarReminderFormMode.PREVIEW,
        buttonText: this.model.eventInfo.recurrenceLabel,
        onButtonClick: () => this.isShowRecurrenceMenu = true
      })
        .bindMenu(this.isShowRecurrenceMenu, this.model.eventInfo.type === calendarMgr.EventType.NORMAL ?
          this.buildRecurrenceMenu(RecurrenceRuleConfig.SCHEDULE, this.model.eventInfo.ruleType) :
          this.buildRecurrenceMenu(RecurrenceRuleConfig.IMPORTANT, this.model.eventInfo.ruleType),
          {
            placement: Placement.BottomRight,
            aboutToDisappear: () => this.isShowRecurrenceMenu = false
          }
        )
    }
    .width('100%')
    .padding(4)
    .borderRadius(20)
    .backgroundColor($r('sys.color.comp_background_primary'))
  }

  @Builder
  private buildOtherInfoForm(): void {
    if (this.model.formMode !== CalendarReminderFormMode.PREVIEW || this.model.eventInfo.remarks) {
      Column() {
        FunctionalRow({
          label: '请输入备注',
          mode: FunctionalMode.TEXT_INPUT,
          isPreview: this.model.formMode === CalendarReminderFormMode.PREVIEW,
          showTopDivider: false,
          defaultHeight: 120,
          inputText: this.model.eventInfo.remarks,
          inputMaxLength: 5000,
          inputAlign: Alignment.TopStart,
          isShowInputCounter: true,
          onTextChange: (text: string) => this.model.eventInfo.remarks = text
        })
      }
      .width('100%')
      .padding({ left: 4, right: 4, top: 8, bottom: 8 })
      .borderRadius(20)
      .backgroundColor($r('sys.color.comp_background_primary'))
    }
  }

  @Builder
  private buildRecurrenceMenu(ruleList: RecurrenceRule[], ruleType: string): void {
    RelativeContainer() {
      Scroll(this.scroller) {
        Column() {
          ForEach(ruleList, (rule: RecurrenceRule, index: number) => {
            if (index !== 0) {
              Divider()
                .padding({ left: 8, right: 8 })
            }
            Button() {
              Row() {
                Text(rule.label)
                  .fontSize($r('sys.float.Subtitle_M'))
                  .fontColor($r('sys.color.font_primary'))
                  .fontWeight(FontWeight.Medium)
                if (rule.type === ruleType) {
                  SymbolGlyph($r('sys.symbol.checkmark'))
                    .fontSize(18)
                    .fontColor([$r('sys.color.icon_primary')])
                    .fontWeight(FontWeight.Normal)
                }
              }
              .width('100%')
              .justifyContent(FlexAlign.SpaceBetween)
            }
            .width('100%')
            .height(48)
            .type(ButtonType.Normal)
            .borderRadius(16)
            .padding({ left: 8, right: 8 })
            .backgroundColor($r('sys.color.comp_background_primary'))
            .onClick(() => this.model.eventInfo.changeRuleType(rule.type))
          }, (rule: RecurrenceRule, index: number) => rule.type + index)
        }
        .width(224)
      }
      .id('scroll')
      .constraintSize({ maxHeight: 248 })
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.Spring, { alwaysEnabled: false })
      Column() {
        ScrollBar({ scroller: this.scroller })
          .height('100%')
      }
      .padding({ top: 16, bottom: 16 })
      .hitTestBehavior(HitTestMode.None)
      .alignRules({
        top: { anchor: 'scroll', align: VerticalAlign.Top },
        bottom: { anchor: 'scroll', align: VerticalAlign.Bottom },
        right: { anchor: 'scroll', align: HorizontalAlign.End }
      })
      .offset({ x: 4 })
    }
    .width('auto')
    .height('auto')
  }

  private showToast(msg: string): void {
    try {
      this.uiContext.getPromptAction().showToast({ message: msg });
    } catch (e) {
      Logger.error(NormalizedError.from(e).toLogLine());
    }
  }

  private async stopInput(): Promise<void> {
    try {
      await inputMethod.getController().stopInputSession();
    } catch (e) {
      Logger.error(NormalizedError.from(e).toLogLine());
    }
  }
}
