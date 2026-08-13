import { RecipesTable } from '../types/Types';

export class CommonConstants {
  static readonly STATUS_BAR_HEIGHT: number = 40;
  // Space
  static readonly SPACE_XXS: number = 2;
  static readonly SPACE_XS: number = 4;
  static readonly SPACE_S: number = 8;
  static readonly SPACE_M: number = 12;
  static readonly SPACE_L: number = 16;
  static readonly SPACE_XL: number = 20;
  static readonly SPACE_XXL: number = 24;
  // Percent
  static readonly FULL_PERCENT: string = '100%';
  static readonly HALF_PERCENT: string = '50%';
  static readonly QUARTER_PERCENT: string = '25%';
  // Padding
  static readonly PADDING_XXS: number = 2;
  static readonly PADDING_XS: number = 4;
  static readonly PADDING_S: number = 8;
  static readonly PADDING_M: number = 12;
  static readonly PADDING_L: number = 16;
  static readonly PADDING_XL: number = 20;
  static readonly PADDING_XXL: number = 24;
  static readonly PADDING_PAGE: number = 16;
  // 域名
  public static readonly BASE_URL = '';
  // 全屏宽度
  public static readonly FULL_WIDTH = '100%';
  // 全屏高度
  public static readonly FULL_HEIGHT = '100%';
  // 首选项key
  public static readonly LIGHT_DARK_KEY = 'light_dark';
  // 跳转搜索页前置页面
  public static readonly CLASSIFICATION_PAGE = 'ClassificationPage';
  // rdb开关，默认开启rdb(false 走接口)
  public static readonly RDB_FLAG = true;
  //Recipes表配置.
  static readonly RECIPES_TABLE: RecipesTable = {
    tableName: 'recipesTable',
    sqlCreate: 'CREATE TABLE IF NOT EXISTS recipesTable(id INTEGER, title TEXT, description TEXT, category TEXT, cookingTime INTEGER, difficulty TEXT, ' +
      'authorId INTEGER, author TEXT, authorAvatar TEXT, thumbnail TEXT, views INTEGER, likes INTEGER, isCollected INTEGER, video TEXT, heatness INTEGER, isVip INTEGER)',
    columns: ['id', 'title', 'description', 'category', 'cookingTime', 'difficulty', 'authorId', 'author',
      'authorAvatar', 'thumbnail', 'views', 'likes', 'isCollected', 'video', 'heatness', 'isVip'],
  };
  // 搜索历史首选项key
  public static readonly SEARCH_KEYS = 'searchKeys';
  // todo 拉起应用内评论的最小时间间隔,根据业务需求调整 单位ms
  public static readonly COMMENT_DURATION = 3600000;
  // todo 应用前台需连续驻留时间，根据业务需求调整 单位ms
  public static readonly STAY_TIME = 1800000;
}
