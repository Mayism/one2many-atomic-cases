import { calendarManager as calendarMgr } from '@kit.CalendarKit';
import { RecurrenceRuleType } from '../common/CustomTypes';

export interface EventInfoDTO {
  eventId?: number;
  type: calendarMgr.EventType;
  title: string;
  startTime: number;
  endTime: number;
  isAllDay: boolean;
  isLunar: boolean;
  reminderTime?: number[];
  rule?: calendarMgr.RecurrenceRule;
  ruleType?: RecurrenceRuleType;
  description?: string;
}
