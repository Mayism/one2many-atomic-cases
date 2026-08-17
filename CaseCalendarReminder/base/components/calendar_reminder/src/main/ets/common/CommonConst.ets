import { calendarManager } from '@kit.CalendarKit';
import { RecurrenceRule, RecurrenceRuleType } from './CustomTypes';

export const DEFAULT_START_TIME: number = new Date('1900-01-31T00:00:00').getTime();

export const DEFAULT_END_TIME: number = new Date('2100-12-31T23:59:59').getTime();

export class RecurrenceRuleConfig {

  public static readonly IMPORTANT: RecurrenceRule[] = [
    {
      type: RecurrenceRuleType.DEFAULT,
      label: '不重复',
      getRule: () => undefined
    },
    {
      type: RecurrenceRuleType.MONTHLY,
      label: '每月',
      getRule: () => ({ recurrenceFrequency: calendarManager.RecurrenceFrequency.MONTHLY })
    },
    {
      type: RecurrenceRuleType.YEARLY,
      label: '每年',
      getRule: () => ({ recurrenceFrequency: calendarManager.RecurrenceFrequency.YEARLY })
    },
    {
      type: RecurrenceRuleType.LUNAR_YEARLY,
      label: '农历每年',
      getRule: () => ({ recurrenceFrequency: calendarManager.RecurrenceFrequency.YEARLY })
    }
  ];

  public static readonly SCHEDULE: RecurrenceRule[] = [
    {
      type: RecurrenceRuleType.DEFAULT,
      label: '不重复',
      getRule: () => undefined
    },
    {
      type: RecurrenceRuleType.DAILY,
      label: '每天',
      getRule: () => ({ recurrenceFrequency: calendarManager.RecurrenceFrequency.DAILY })
    },
    {
      type: RecurrenceRuleType.WEEKLY,
      label: '每周',
      getRule: () => ({ recurrenceFrequency: calendarManager.RecurrenceFrequency.WEEKLY })
    },
    {
      type: RecurrenceRuleType.MONTHLY,
      label: '每月',
      getRule: () => ({ recurrenceFrequency: calendarManager.RecurrenceFrequency.MONTHLY })
    },
    {
      type: RecurrenceRuleType.YEARLY,
      label: '每年',
      getRule: () => ({ recurrenceFrequency: calendarManager.RecurrenceFrequency.YEARLY })
    },
    {
      type: RecurrenceRuleType.LUNAR_YEARLY,
      label: '农历每年',
      getRule: () => ({ recurrenceFrequency: calendarManager.RecurrenceFrequency.YEARLY })
    }
  ];

  private constructor() {}
}
