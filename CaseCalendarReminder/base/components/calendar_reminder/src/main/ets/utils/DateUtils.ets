
const LOCALE_ZH_CN_LUNAR: string = 'zh-CN-u-ca-chinese';

const ZODIAC_MAP: Record<string, string> = {
  '子': '鼠',
  '丑': '牛',
  '寅': '虎',
  '卯': '兔',
  '辰': '龙',
  '巳': '蛇',
  '午': '马',
  '未': '羊',
  '申': '猴',
  '酉': '鸡',
  '戌': '狗',
  '亥': '猪'
};

const LUNAR_DAY_LABEL_TABLE: string[] = [
  '',
  '初一', '初二', '初三', '初四', '初五',
  '初六', '初七', '初八', '初九', '初十',
  '十一', '十二', '十三', '十四', '十五',
  '十六', '十七', '十八', '十九', '二十',
  '廿一', '廿二', '廿三', '廿四', '廿五',
  '廿六', '廿七', '廿八', '廿九', '三十'
];

export class DateUtils {

  public static isSameYear(a: Date, b: Date): boolean {
    return a.getFullYear() === b.getFullYear();
  }

  public static isSameMonth(a: Date, b: Date): boolean {
    return DateUtils.isSameYear(a, b) && a.getMonth() === b.getMonth();
  }

  public static isSameDay(a: Date, b: Date): boolean {
    return DateUtils.isSameMonth(a, b) && a.getDate() === b.getDate();
  }

  public static formatTimeHHmm(date: Date): string {
    const hh: string = date.getHours().toString().padStart(2, '0');
    const mm: string = date.getMinutes().toString().padStart(2, '0');
    return `${hh}:${mm}`;
  }

  public static getWeekdayLabel(date: Date, locale: string = 'zh-CN'): string {
    const formatter: Intl.DateTimeFormat = new Intl.DateTimeFormat(locale, { weekday: 'long' });
    return formatter.format(date);
  }

  public static getDayLabel(date: Date, isLunar: boolean = false): string {
    if (!isLunar) {
      return `${date.getDate()}日`;
    }
    const formatter: Intl.DateTimeFormat = new Intl.DateTimeFormat(LOCALE_ZH_CN_LUNAR, { day: 'numeric' });
    const raw: string = formatter.format(date);
    const match: RegExpMatchArray | null = raw.match(/\d+/);
    if (match) {
      const dayNumber: number = Number.parseInt(match[0], 10);
      if (LUNAR_DAY_LABEL_TABLE[dayNumber]) {
        return LUNAR_DAY_LABEL_TABLE[dayNumber];
      }
    }
    return raw;
  }

  public static getMonthLabel(date: Date, isLunar: boolean = false): string {
    if (!isLunar) {
      return `${date.getMonth() + 1}月`;
    }
    const formatter: Intl.DateTimeFormat = new Intl.DateTimeFormat(LOCALE_ZH_CN_LUNAR, { month: 'long' });
    return formatter.format(date);
  }

  public static getYearLabel(date: Date, isLunar: boolean = false, withZodiac: boolean = true): string {
    if (!isLunar) {
      return `${date.getFullYear()}年`;
    }
    const formatter: Intl.DateTimeFormat = new Intl.DateTimeFormat(LOCALE_ZH_CN_LUNAR, { year: 'numeric' });
    let lunarYearLabel: string = formatter.format(date);
    if (withZodiac) {
      const heavenlyStems: string = lunarYearLabel.replace(/年/g, '');
      const earthlyBranch: string = heavenlyStems.charAt(heavenlyStems.length - 1);
      const zodiac: string = ZODIAC_MAP[earthlyBranch] ?? '';
      lunarYearLabel = heavenlyStems + zodiac + '年';
    }
    return lunarYearLabel;
  }

  public static copyTimePart(target: Date, source: Date): void {
    target.setHours(
      source.getHours(),
      source.getMinutes(),
      source.getSeconds(),
      source.getMilliseconds()
    );
  }
}
