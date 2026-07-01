import { display } from '@kit.ArkUI';
import { CommonConstants as Const } from '../common/CommonConstants';

export class CommentInfo {
  id: string;
  avatar: string;
  nickname: string;
  content: string;
  publishTime: string;
  avatarColor: string;

  constructor(id: string, avatar: string, nickname: string, content: string, publishTime: string,
    avatarColor: string) {
    this.id = id;
    this.avatar = avatar;
    this.nickname = nickname;
    this.content = content;
    this.publishTime = publishTime;
    this.avatarColor = avatarColor;
  }
}

const DEFAULT_COMMENTS: CommentInfo[] = [
  new CommentInfo('comment_1', '林', '林小满', '这个角度看产品细节很清楚，悬停态也稳。', '2分钟前', '#5B7CFA'),
  new CommentInfo('comment_2', '陈', '陈一舟', '全屏之后控制区不挡画面，体验舒服多了。', '8分钟前', '#00A870'),
  new CommentInfo('comment_3', '周', '周周', '评论半屏刚好，可以边看视频边刷评论。', '15分钟前', '#ED6F21'),
  new CommentInfo('comment_4', '许', '许愿池', '首页 16:9 的播放框很清爽，入口也不抢画面。', '18分钟前', '#8B5CF6'),
  new CommentInfo('comment_5', '吴', '吴小圆', '这个评论面板像短视频 App 了，信息密度刚好。', '24分钟前', '#0EA5E9'),
  new CommentInfo('comment_6', '赵', '赵同学', '半折的时候还能看进度条，挺适合桌面追视频。', '31分钟前', '#F97316'),
  new CommentInfo('comment_7', '孟', '孟晚星', '全屏按钮放在右下角很顺手，单手也能点到。', '40分钟前', '#14B8A6'),
  new CommentInfo('comment_8', '韩', '韩小北', '视频没有被控制栏挡住，细节终于能看全了。', '52分钟前', '#EF4444'),
  new CommentInfo('comment_9', '沈', '沈一一', '评论发布区固定在底部，这个交互很熟悉。', '1小时前', '#64748B'),
  new CommentInfo('comment_10', '李', '李慢慢', '滑动评论的时候视频还能继续播，体验很自然。', '1小时前', '#A855F7')
];

const COMMENT_DESTINATION_NAME: string = 'CommentDestination';

@Observed
export class CommentViewModel {
  static readonly instance: CommentViewModel = new CommentViewModel();
  private constructor() {
  }

  comments: CommentInfo[] = DEFAULT_COMMENTS;
  commentText: string = '';
  isLoadingMoreComments: boolean = false;
  isCommentSheetShown: boolean = false;
  isCommentCenterSheetShown: boolean = false;
  isCommentSplitShown: boolean = false;
  pageInfos: NavPathStack = new NavPathStack();

  static getInstance(): CommentViewModel {
    return CommentViewModel.instance;
  }

  isMediumOrLarger(currentWidthBreakpoint: string): boolean {
    return currentWidthBreakpoint === Const.BREAKPOINT_MD ||
      currentWidthBreakpoint === Const.BREAKPOINT_LG ||
      currentWidthBreakpoint === 'xl';
  }

  isExpandedFoldable(isFoldableDevice: boolean, currentFoldStatus: display.FoldStatus): boolean {
    return isFoldableDevice &&
      currentFoldStatus === display.FoldStatus.FOLD_STATUS_EXPANDED;
  }

  shouldShowCommentsInSplit(currentWidthBreakpoint: string, isFoldableDevice: boolean,
    currentFoldStatus: display.FoldStatus): boolean {
    return this.isMediumOrLarger(currentWidthBreakpoint) ||
      this.isExpandedFoldable(isFoldableDevice, currentFoldStatus);
  }

  getCommentNavBarWidth(currentWidthBreakpoint: string): string {
    return '50%';
  }

  showCommentSheet(): void {
    this.isCommentCenterSheetShown = false;
    this.isCommentSheetShown = true;
  }

  showCommentCenterSheet(): void {
    this.isCommentSheetShown = false;
    this.isCommentCenterSheetShown = true;
  }

  showCommentSplit(): void {
    this.isCommentSheetShown = false;
    this.isCommentCenterSheetShown = false;
    this.isCommentSplitShown = true;
    this.pageInfos.clear();
    this.pageInfos.pushPath({ name: COMMENT_DESTINATION_NAME }, false);
  }

  closeCommentSplit(): void {
    if (!this.isCommentSplitShown) {
      return;
    }
    this.isCommentSplitShown = false;
    this.pageInfos.clear();
  }

  openComments(currentWidthBreakpoint: string, isFoldableDevice: boolean,
    currentFoldStatus: display.FoldStatus): void {
    if (this.shouldShowCommentsInSplit(currentWidthBreakpoint, isFoldableDevice, currentFoldStatus)) {
      this.showCommentSplit();
      return;
    }
    this.closeCommentSplit();
    this.showCommentSheet();
  }

  onBreakpointChange(currentWidthBreakpoint: string, isFoldableDevice: boolean,
    currentFoldStatus: display.FoldStatus): void {
    if (this.shouldShowCommentsInSplit(currentWidthBreakpoint, isFoldableDevice, currentFoldStatus)) {
      if (this.isCommentSheetShown || this.isCommentCenterSheetShown) {
        this.isCommentSheetShown = false;
        this.isCommentCenterSheetShown = false;
        this.showCommentSplit();
      }
      return;
    }
    this.closeCommentSplit();
  }

  dismissSheet(): void {
    this.isCommentSheetShown = false;
    this.isCommentCenterSheetShown = false;
  }

  publishComment(): void {
    let content: string = this.commentText.trim();
    if (content.length === 0) {
      return;
    }
    let comment: CommentInfo =
      new CommentInfo('comment_' + new Date().getTime().toString(), '我', '我', content, '刚刚',
        '#1F2329');
    this.comments = this.comments.concat([comment]);
    this.commentText = '';
  }

  loadMoreComments(): void {
    if (this.isLoadingMoreComments) {
      return;
    }
    this.isLoadingMoreComments = true;
    setTimeout(() => {
      this.appendMoreComments();
      this.isLoadingMoreComments = false;
    }, 600);
  }

  private appendMoreComments(): void {
    let baseIndex: number = this.comments.length + 1;
    let avatars: string[] = ['唐', '钱', '孙', '郑', '王'];
    let nicknames: string[] = ['唐小糖', '钱多多', '孙同学', '郑在看', '王不晚'];
    let contents: string[] = [
      '刚滑到底部又加载了一批，评论流很丝滑。',
      '这个半模态高度合适，列表和输入框都看得清楚。',
      '全屏里也能打开评论，边看边聊的感觉出来了。',
      '头像、昵称、时间都有了，看起来更像真实评论区。',
      '希望后面能加点赞和回复，已经有那个味道了。'
    ];
    let colors: string[] = ['#2563EB', '#16A34A', '#DC2626', '#9333EA', '#EA580C'];
    let moreComments: CommentInfo[] = [];
    for (let index = 0; index < 5; index++) {
      let itemIndex: number = baseIndex + index;
      moreComments.push(new CommentInfo('comment_' + itemIndex.toString(), avatars[index], nicknames[index],
        contents[index], itemIndex.toString() + '分钟前', colors[index]));
    }
    this.comments = this.comments.concat(moreComments);
  }
}
