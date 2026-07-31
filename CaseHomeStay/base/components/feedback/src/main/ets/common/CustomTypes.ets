
export enum PageName {
  FeedbackSubmit = 'FeedbackSubmitPage',
  FeedbackHistory = 'FeedbackHistoryPage'
}

export enum StandardCharsets {
  GBK = 'gbk',
  ISO_8859_1 = 'iso-8859-1',
  US_ASCII = 'us-ascii',
  UTF_8 = 'utf-8',
  UTF_16 = 'utf-16'
}

export type PreviewImgType = PixelMap | ResourceStr | DrawableDescriptor;

export type IDGenerator = (item: PreviewImgType, index: number) => string;
