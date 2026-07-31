import * as wxopensdk from '@tencent/wechat_open_sdk';

export type WeChatRequestCb = (request: wxopensdk.BaseReq) => void;

export type WeChatResponseCb = (response: wxopensdk.BaseResp) => void;

export type PaymentCallback = (type: PaymentType, isSuccess: boolean) => void;

export enum PaymentType {
  WECHAT = 'wechat',
  ALIPAY = 'alipay',
  HUAWEI = 'huawei'
}
