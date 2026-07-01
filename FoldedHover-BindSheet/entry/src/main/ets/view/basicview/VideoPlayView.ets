/*
 * Copyright (c) 2024 Huawei Device Co., Ltd.
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *     http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */

import { CommonConstants as Const } from '../../common/CommonConstants';
import { AVPlayerUtil } from '../../common/utils/AVPlayerUtil';

@Component
export struct VideoPlayView {
  @StorageLink('creaseRegion') creaseRegion: number[] = [];
  @StorageLink('isHover') isHover: boolean = false;
  public avPlayerUtil?: AVPlayerUtil;
  public isFullScreen: boolean = false;
  public showCommentButton: boolean = false;
  public showFullScreenButton: boolean = false;
  public onFullScreenClick: () => void = () => {};
  public onCommentClick: () => void = () => {};
  private xComponentController: XComponentController = new XComponentController();

  @Builder
  VideoSurface(isFullScreen: boolean) {
    Stack({ alignContent: Alignment.BottomEnd }) {
      this.SurfaceContent()
    }
    .width('100%')
    .height(isFullScreen || this.isHover ? '100%' : undefined)
    .aspectRatio(isFullScreen || this.isHover ? undefined : Const.VIDEO_ASPECT_RATIO)
  }

  @Builder
  SurfaceContent() {
    XComponent({
      id: Const.X_COMPONENT_ID,
      type: XComponentType.SURFACE,
      controller: this.xComponentController
    })
      // [StartExclude set_height]
      .onLoad(() => {
        this.avPlayerUtil?.createAvPlayer(this.xComponentController.getXComponentSurfaceId());
      })
      .width('100%')
      .height('100%')

      if (this.showCommentButton || this.showFullScreenButton) {
        Column({ space: 0 }) {
          if (this.showCommentButton) {
            Button({ type: ButtonType.Circle, stateEffect: true }) {
              Image($r('app.media.comment'))
                .width(22)
                .height(22)
                .fillColor(Color.White)
            }
            .width(30)
            .height(30)
            .backgroundColor(Color.Transparent)
            .id('comment_btn')
            .onClick(() => {
              this.onCommentClick();
            })
          }

          if (this.showFullScreenButton) {
            Button({ type: ButtonType.Circle, stateEffect: true }) {
              Image($r('app.media.full'))
                .width(20)
                .height(20)
                .fillColor(Color.White)
            }
            .width(30)
            .height(30)
            .backgroundColor(Color.Transparent)
            .id('fullScreenBtn')
            .onClick(() => {
              this.onFullScreenClick();
            })
          }
        }
        .margin({
          right: 16,
          bottom: 16
        })
      }
    }

  build() {
    Flex({
      direction: FlexDirection.Column,
      justifyContent: this.isHover ? FlexAlign.Start : FlexAlign.Center,
      alignItems: ItemAlign.Start
    }) {
      // [Start set_height]
      Column() {
        this.VideoSurface(this.isFullScreen)
        // [EndExclude set_height]
      }
      .height(this.isHover && this.creaseRegion.length > 0 ? this.creaseRegion[0] : '100%')
      // [End set_height]
      .justifyContent(FlexAlign.Center)
      .width('100%')
      .clip(true)
    }
    .width('100%')
    .height('100%')
  }
}
