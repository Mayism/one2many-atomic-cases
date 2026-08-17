import { calendarManager } from '@kit.CalendarKit';
import { common } from '@kit.AbilityKit';
import { NormalizedError } from './NormalizedError';
import { EventInfoDTO } from '../models/EventInfoDTO';

/**
 * 系统默认日历 Id，固定为 1。
 */
const SYSTEM_CALENDAR_ID: number = 1;

/**
 * todo: 在这里修改您的日历账户。
 *
 * 1. 日历的唯一性由 name 和 type 共同确认。
 * 2. displayName 不可以超过 64 个字符，为空字符串时显示 name。
 * 3. 当前 type 为 BIRTHDAY 时存在异常行为，已知其显示名称不受 displayName 影响，用户无法手动删除该日历，且应用卸载后依然存在。
 */
const APP_CALENDAR_ACCOUNT: calendarManager.CalendarAccount = {
  name: 'TestCalendar',
  type: calendarManager.CalendarType.LOCAL,
  displayName: '通用日程提醒组件'
};

/**
 * todo: 在这里修改您的日历配置。
 *
 * 1. color 不支持传入 ARGB 格式，例如 '#FF675EC7' 或 0xFF675EC7。
 * 2. 仅支持设置以下颜色：
 * -> '#D1513A' 朱彤色
 * -> '#D67538' 蜜桔色
 * -> '#C7A200' 赤金色
 * -> '#6BA65F' 嫩绿色
 * -> '#1981D8' 青翠色
 * -> '#925AAA' 绛紫色
 * -> '#675EC7' 靛青色
 * 3. color 为非法值时，系统默认显示 '#D1513A' 朱彤色。
 */
const APP_CALENDAR_CONFIG: calendarManager.CalendarConfig = {
  enableReminder: true,
  color: '#675EC7'
};

const EVENT_KEYS: (keyof calendarManager.Event)[] = [
  'id',
  'type',
  'title',
  'location',
  'startTime',
  'endTime',
  'isAllDay',
  'attendee',
  'timeZone',
  'reminderTime',
  'recurrenceRule',
  'description',
  'service',
  'identifier',
  'isLunar'
];

export class EventService {

  private calendarMgr: calendarManager.CalendarManager;

  public async addEvent(eventInfo: EventInfoDTO): Promise<number> {
    try {
      const event: calendarManager.Event = this.createEventObj(eventInfo);
      const calendar: calendarManager.Calendar = await this.getAppCalendar();
      return await calendar.addEvent(event);
    } catch (e) {
      throw NormalizedError.from(e);
    }
  }

  public async updateEvent(eventInfo: EventInfoDTO): Promise<void> {
    try {
      if (eventInfo.eventId === undefined || eventInfo.eventId === null) {
        throw Error('Cannot update event: eventId is missing');
      }
      if (eventInfo.eventId <= 0) {
        throw new Error('Cannot update event: eventId is invalid');
      }
      const event: calendarManager.Event = this.createEventObj(eventInfo);
      const calendar: calendarManager.Calendar = await this.getAppCalendar();
      await calendar.updateEvent(event);
    } catch (e) {
      throw NormalizedError.from(e);
    }
  }

  public async deleteEvent(id: number): Promise<void> {
    try {
      const calendar: calendarManager.Calendar = await this.getAppCalendar();
      await calendar.deleteEvent(id);
    } catch (e) {
      throw NormalizedError.from(e);
    }
  }

  public async getEvent(id: number): Promise<calendarManager.Event | null> {
    try {
      const calendar: calendarManager.Calendar = await this.getAppCalendar();
      const events: calendarManager.Event[] = await calendar.getEvents(
        calendarManager.EventFilter.filterById([id]),
        EVENT_KEYS
      );
      return events.length > 0 ? events[0] : null;
    } catch (e) {
      throw NormalizedError.from(e);
    }
  }

  private createEventObj(dto: EventInfoDTO): calendarManager.Event {
    return {
      id: dto.eventId,
      type: calendarManager.EventType.NORMAL,
      title: dto.title,
      startTime: dto.startTime,
      endTime: dto.endTime,
      isAllDay: dto.isAllDay,
      isLunar: dto.isLunar,
      reminderTime: dto.reminderTime,
      recurrenceRule: dto.rule,
      description: dto.description
    };
  }

  private async getAppCalendar(): Promise<calendarManager.Calendar> {
    try {
      let calendar: calendarManager.Calendar | undefined = undefined;
      const calendarList: calendarManager.Calendar[] = await this.calendarMgr.getAllCalendars();
      for (const cal of calendarList) {
        if (cal.id === SYSTEM_CALENDAR_ID) {
          continue;
        }
        const account: calendarManager.CalendarAccount = cal.getAccount();
        if (account.name === APP_CALENDAR_ACCOUNT.name && account.type === APP_CALENDAR_ACCOUNT.type) {
          calendar = cal;
          break;
        }
      }
      if (!calendar) {
        calendar = await this.calendarMgr.createCalendar(APP_CALENDAR_ACCOUNT);
        calendar.setConfig(APP_CALENDAR_CONFIG);
      }
      return calendar;
    } catch (e) {
      throw NormalizedError.from(e);
    }
  }

  constructor(context: common.Context) {
    this.calendarMgr = calendarManager.getCalendarManager(context);
  }
}
