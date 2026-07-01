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
export struct VideoControlView {
  @StorageLink('progress') progress: number = 0;
  @StorageLink('avplayerState') avplayerState: string = '';
  @StorageLink('currentWidthBreakpoint') currentWidthBreakpoint: string = Const.BREAKPOINT_LG;
  @StorageLink('currentHeightBreakpoint') currentHeightBreakpoint: string = Const.BREAKPOINT_LG;
  @StorageLink('currentTime') currentTime: string = '00:00:00';
  @StorageLink('totalTime') totalTime: string = '00:00:00';
  public avPlayerUtil?: AVPlayerUtil;
  public onCommentClick: () => void = () => {};
  public showExitFullScreenButton: boolean = false;
  public onExitFullScreenClick: () => void = () => {};

  build() {
    Column() {
      Row() {
        TimeText({ time: $currentTime })
          .margin({
            left: 36,
            right: 2
          })

        Slider({
          min: 0,
          max: Const.PROGRESS_HUNDRED,
          step: 1,
          value: this.progress
        })
          .onChange((value: number, mode: SliderChangeMode) => {
            this.avPlayerUtil?.sliderChange(value, mode);
          })
          .layoutWeight(1)
          .selectedColor('#ED6F21')
          .trackColor('#33FFFFFF')

        TimeText({ time: $totalTime })
          .margin({
            left: 2,
            right: 36
          })
      }
      .width('100%')
      .height(40)
      .alignItems(VerticalAlign.Center)

      Row() {
        Row() {
          Image(this.avplayerState === 'playing' ? $r('app.media.ic_public_pause')
            : $r('app.media.ic_public_play'))
            .height(24)
            .width(24)
            .margin({ left: 24 })
            .onClick(() => {
              this.avPlayerUtil?.playerStateControl();
            })

          ImgIcon({ img: $r('app.media.ic_public_play_next') })
        }
        .margin({
          top: this.currentWidthBreakpoint === Const.BREAKPOINT_SM ? 0 : 14,
          bottom: this.currentWidthBreakpoint === Const.BREAKPOINT_SM ? 15 : 24
        })

        Blank()

        Row() {
          Button({ type: ButtonType.Circle, stateEffect: true }) {
            Image($r('app.media.comment'))
              .width(20)
              .height(20)
              .fillColor(Color.White)
          }
            .width(32)
            .height(32)
            .margin({ right: 20 })
            .backgroundColor(Color.Transparent)
            .id('commentControlBtn')
            .onClick(() => {
              this.onCommentClick();
            })

          TextButton({
            content: Const.PLAYER_TEXT_LIST[2],
            rightMargin: this.showExitFullScreenButton ? 12 : 24
          })

          if (this.showExitFullScreenButton) {
            Button({ type: ButtonType.Circle, stateEffect: true }) {
              Image($r('app.media.langscape'))
                .width(20)
                .height(20)
                .fillColor(Color.White)
            }
            .width(32)
            .height(32)
            .margin({ right: 24 })
            .backgroundColor(Color.Transparent)
            .id('exitFullScreenControlBtn')
            .onClick(() => {
              this.onExitFullScreenClick();
            })
          }
        }
        .margin({
          top: this.currentWidthBreakpoint === Const.BREAKPOINT_SM ? 4 : 16,
          bottom: this.currentWidthBreakpoint === Const.BREAKPOINT_SM ? 19 : 28
        })
      }
      .height(60)
      .width('100%')
    }
    .height('100%')
    .width('100%')
    .justifyContent(FlexAlign.End)
  }
}

@Component
struct TimeText {
  @Link time: string;

  build() {
    Text(this.time)
      .fontSize(9)
      .fontColor(Color.White)
      .lineHeight(12)
      .width(38)
  }
}

@Component
struct ImgIcon {
  public img?: Resource;

  build() {
    Image(this.img !== undefined ? this.img : '')
      .height(24)
      .width(24)
      .margin({ left: 24 })
  }
}

@Component
struct TextButton {
  public content: ResourceStr = '';
  public onTextClick: () => void = () => {};
  public rightMargin: number = 24;

  build() {
    Text(this.content)
      .fontSize(12)
      .fontWeight(FontWeight.Normal)
      .fontColor(Color.White)
      .margin({ right: this.rightMargin })
      .onClick(() => {
        this.onTextClick();
      })
  }
}
