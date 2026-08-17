import { calendarManager } from '@kit.CalendarKit';
import { EventInfoDTO } from '../models/EventInfoDTO';

export interface SegmentButtonItem {
  id: number;
  label: string;
}

export interface RecurrenceRule {
  type: RecurrenceRuleType;
  label: string;
  getRule: () => calendarManager.RecurrenceRule | undefined;
}

export interface EventDetailPageParams {
  eventInfo: EventInfoDTO,
  onEventChanged?: (dto: EventInfoDTO, sync: Callback<EventInfoDTO>) => void,
  onEventDeleted?: (dto: EventInfoDTO) => void
}

export enum FunctionalMode {
  TOGGLE,
  TEXT_INPUT,
  BUTTON
}

export enum RecurrenceRuleType {
  DEFAULT = 'DEFAULT',
  WEEKLY = 'WEEKLY',
  DAILY = 'DAILY',
  MONTHLY = 'MONTHLY',
  YEARLY = 'YEARLY',
  LUNAR_YEARLY = 'LUNAR_YEARLY'
}

export enum CalendarReminderFormMode {
  CREATE = 'CREATE',
  EDIT = 'EDIT',
  PREVIEW = 'PREVIEW'
}
