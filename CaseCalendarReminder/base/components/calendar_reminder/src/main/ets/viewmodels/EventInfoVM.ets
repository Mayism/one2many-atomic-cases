import { calendarManager as calendarMgr } from '@kit.CalendarKit';

import { DateUtils } from '../utils/DateUtils';
import { ReminderUtils } from '../utils/ReminderUtils';
import { RecurrenceRuleConfig } from '../common/CommonConst';
import { RecurrenceRule, RecurrenceRuleType } from '../common/CustomTypes';
import { EventInfoDTO } from '../models/EventInfoDTO';

@ObservedV2
export class EventInfoVM {

  private _id: number | undefined = undefined;

  @Trace
  private _type: calendarMgr.EventType;

  @Trace
  public title: string = '';

  @Trace
  public isAllDay: boolean = false;

  @Trace
  public startDate: Date;

  @Trace
  public endDate: Date;

  @Trace
  public reminderTime: number[] = [];

  @Trace
  public remarks: string = '';

  @Trace
  public isLunar: boolean = false;

  @Trace
  public ruleType: string = RecurrenceRuleType.DEFAULT;

  @Computed
  public get type(): calendarMgr.EventType {
    return this._type;
  }

  @Computed
  public get startDateLabel(): string {
    const showTime: boolean = !this.isAllDay && this._type === calendarMgr.EventType.NORMAL;
    const showYear: boolean = !DateUtils.isSameYear(this.startDate, new Date());
    const date: Date = new Date(this.startDate);
    return this.getDateTimeLabel(date, this.isLunar, showYear, true, showTime);
  }

  @Computed
  public get endDateLabel(): string {
    const showTime: boolean = !this.isAllDay;
    const showMonthAndDay: boolean = !DateUtils.isSameDay(this.startDate, this.endDate) || !showTime;
    const showYear: boolean = showMonthAndDay && !DateUtils.isSameYear(this.endDate, new Date());
    const date: Date = new Date(this.endDate);
    return this.getDateTimeLabel(date, this.isLunar, showYear, showMonthAndDay, showTime);
  }

  @Computed
  public get recurrenceLabel(): string {
    let label: string = '';
    if (this.type === calendarMgr.EventType.NORMAL) {
      label = RecurrenceRuleConfig.SCHEDULE.find(rule => rule.type === this.ruleType)?.label ?? '';
    } else {
      label = RecurrenceRuleConfig.IMPORTANT.find(rule => rule.type === this.ruleType)?.label ?? '';
    }
    if (label && this.ruleType === RecurrenceRuleType.WEEKLY) {
      label = `${label}(${DateUtils.getWeekdayLabel(new Date(this.startDate))})`;
    }
    return label;
  }

  @Computed
  public get reminderLabels(): string {
    return ReminderUtils.getReminderTimesLabel(this.reminderTime, this.isAllDay);
  }

  public changeLunar(isLunar: boolean): void {
    this.isLunar = isLunar;
    if (isLunar && this.ruleType !== RecurrenceRuleType.LUNAR_YEARLY) {
      if (this.ruleType === RecurrenceRuleType.YEARLY) {
        this.ruleType = RecurrenceRuleType.LUNAR_YEARLY;
      } else {
        this.ruleType = RecurrenceRuleType.DEFAULT;
      }
    }
    if (!isLunar && this.ruleType === RecurrenceRuleType.LUNAR_YEARLY) {
      this.ruleType = RecurrenceRuleType.YEARLY;
    }
  }

  public changeRuleType(ruleType: RecurrenceRuleType): void {
    this.ruleType = ruleType;
    this.isLunar = this.ruleType === RecurrenceRuleType.LUNAR_YEARLY;
  }

  public toDTO(): EventInfoDTO {
    let rulePreset: RecurrenceRule | undefined = undefined;
    if (this.type === calendarMgr.EventType.NORMAL) {
      rulePreset = RecurrenceRuleConfig.SCHEDULE.find(rule => rule.type === this.ruleType);
    } else {
      rulePreset = RecurrenceRuleConfig.IMPORTANT.find(rule => rule.type === this.ruleType);
    }
    /*
     * 全天日程的起止时间需固定为 00:00 ~ (次日) 00:00
     */
    let startTime: number = this.startDate.getTime();
    let endTime: number = this.endDate.getTime();
    if (this.isAllDay) {
      const date: Date = new Date(this.startDate);
      date.setHours(0, 0, 0, 0);
      startTime = date.getTime();
      date.setHours(24);
      endTime = date.getTime();
    }
    return {
      eventId: this._id,
      type: this._type,
      title: this.title,
      startTime: startTime,
      endTime: endTime,
      isAllDay: this.isAllDay,
      isLunar: this.isLunar,
      reminderTime: [...this.reminderTime],
      rule: rulePreset?.getRule(),
      ruleType: rulePreset?.type,
      description: this.remarks
    };
  }

  public static from(dto: EventInfoDTO): EventInfoVM {
    const model: EventInfoVM = new EventInfoVM(dto.type);
    model._id = dto.eventId;
    model.title = dto.title;
    model.startDate = new Date(dto.startTime ?? Date.now());
    model.endDate = new Date(dto.endTime ?? Date.now());
    if (dto.isAllDay) {
      const now: Date = new Date();
      model.startDate.setHours(now.getHours(), 0, 0, 0);
      model.endDate.setTime(model.startDate.getTime());
      model.endDate.setHours(now.getHours() + 1, 0, 0, 0);
    }
    model.isAllDay = Boolean(dto.isAllDay);
    model.isLunar = Boolean(dto.isLunar);
    model.reminderTime = dto.reminderTime ? [...dto.reminderTime] : [];
    model.ruleType = dto.ruleType ?? RecurrenceRuleType.DEFAULT;
    model.remarks = dto.description ?? '';
    return model;
  }

  private getDateTimeLabel(
    date: Date,
    isLunar: boolean,
    showYear: boolean,
    showMonthAndDay: boolean,
    showTime: boolean
  ): string {
    const year: string = showYear ? DateUtils.getYearLabel(date, isLunar) : '';
    const month: string = showMonthAndDay ? DateUtils.getMonthLabel(date, isLunar) : '';
    const day: string = showMonthAndDay ? DateUtils.getDayLabel(date, isLunar) : '';
    const time: string = showTime ? DateUtils.formatTimeHHmm(date) : '';
    const datePart: string = year + month + day;
    if (time) {
      return datePart ? `${datePart} ${time}` : time;
    }
    return datePart;
  }

  constructor(type: calendarMgr.EventType = calendarMgr.EventType.NORMAL) {
    this._type = type;
    const start: Date = new Date();
    const end: Date = new Date(start);
    if (type === calendarMgr.EventType.NORMAL) {
      start.setHours(start.getHours() + 1, 0, 0, 0);
      end.setHours(end.getHours() + 2, 0, 0, 0);
    } else {
      start.setHours(0, 0, 0, 0);
      end.setHours(0, 0, 0, 0);
      this.isAllDay = true;
    }
    this.startDate = start;
    this.endDate = end;
  }
}
