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

import { display } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';

const TAG: string = 'DISPLAY_UTIL';

export class DisplayUtil {
  // [Start get_fold_crease_region]
  static getFoldCreaseRegion(uiContext?: UIContext): void {
    try {
      if (display.isFoldable()) {
        let foldRegion: display.FoldCreaseRegion = display.getCurrentFoldCreaseRegion();
        if (foldRegion.creaseRects.length === 0) {
          return;
        }
        let context: UIContext | undefined = uiContext === undefined ? AppStorage.get<UIContext>('uiContext') :
        uiContext;
        if (context === undefined) {
          hilog.error(0x0000, TAG, `UIContext is undefined`);
          return;
        }
        let rect: display.Rect = foldRegion.creaseRects[0];
        // Height of the avoidance area in the upper half screen and height of the avoidance area.
        let creaseRegion: number[] = [context.px2vp(rect.top), context.px2vp(rect.height)];
        AppStorage.setOrCreate('creaseRegion', creaseRegion);
      }
    } catch (error) {
      hilog.error(0x0000, TAG, `getFoldCreaseRegion catch error, code: ${error.code}, message: ${error.message}`);
    }
  }
  // [End get_fold_crease_region]
}
