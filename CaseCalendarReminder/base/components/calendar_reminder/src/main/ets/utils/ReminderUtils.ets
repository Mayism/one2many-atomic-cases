
export const MINUTES_PER_DAY: number = 24 * 60;

export class ReminderUtils {

  public static getReminderTimesLabel(times?: number[], isAllDay?: boolean): string {
    if (!times || times.length === 0) {
      return '无';
    }
    const labels: string[] = [];
    for (const t of times) {
      const minutes: number = isAllDay ? (t - 9 * 60) : t;
      let label = '';
      if (!isAllDay && minutes < 0) {
        continue;
      }
      if (isAllDay && minutes <= -MINUTES_PER_DAY) {
        continue;
      }
      if (isAllDay) {
        if (minutes <= 0 && minutes > -MINUTES_PER_DAY) {
          label = '当天';
        } else if (Math.trunc(minutes / MINUTES_PER_DAY) === 6) {
          label = '1 周前';
        } else {
          label = `${Math.trunc(minutes / MINUTES_PER_DAY) + 1} 天前`;
        }
        let minutesOfDay: number = 0;
        if (minutes > 0) {
          minutesOfDay = MINUTES_PER_DAY - (minutes % MINUTES_PER_DAY);
        } else {
          minutesOfDay = -(minutes % MINUTES_PER_DAY);
        }
        const h: string = Math.trunc(minutesOfDay / 60).toString();
        const mm: string = (minutesOfDay % 60).toString().padStart(2, '0');
        label = `${label} (${h}:${mm})`;
      } else {
        if (minutes === 0 ) {
          label = '准时';
        } else if (minutes === MINUTES_PER_DAY * 7) {
          label = '1 周前';
        } else if (minutes >= MINUTES_PER_DAY) {
          label = `${Math.trunc(minutes / MINUTES_PER_DAY)} 天前`;
        } else if (minutes >= 60) {
          label = `${Math.trunc(minutes / 60)} 小时前`;
        } else {
          label = `${Math.trunc(minutes)} 分钟前`;
        }
      }
      labels.push(label);
    }
    return labels.join(', ');
  }
}
