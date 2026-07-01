/*
 * Copyright (c) 2026 Huawei Device Co., Ltd.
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
import { ProductDetailContent } from 'multishoppingproduct';
import { hdsMaterial, HdsNavDestination, ScrollEffectType } from '@kit.UIDesignKit';
import { PayCard } from 'multishoppingpay';
import { SymbolGlyphModifier, uiObserver } from '@kit.ArkUI';
import { WidthBreakpointType } from 'multishoppingbase';
import { AbilityConstant, common, StartOptions, Want } from '@kit.AbilityKit';
import { deviceInfo } from '@kit.BasicServicesKit';

@ComponentV2
export struct ProductDetail {
  private static readonly MIN_PRODUCT_QUANTITY: number = 1;
  private static readonly MAX_PRODUCT_QUANTITY: number = 999;
  @Env(SystemProperties.BREAK_POINT) public breakpoint: uiObserver.WindowSizeLayoutBreakpointInfo;
  /** Binds to Index @Provider; passed down so feature modules do not rely on deep @Consumer (split-screen flaky). */
  @Consumer('mainPageMap') private navPathStack: NavPathStack = new NavPathStack();
  @Local public isSplitMode: boolean = false;
  @Local public isDialogOpen: boolean = false;
  @Local public detailType: string = 'detailPayCard';
  @Local public productQuantity: number = ProductDetail.MIN_PRODUCT_QUANTITY;
  @Local public productQuantityText: string = ProductDetail.MIN_PRODUCT_QUANTITY.toString();
  private context: Context = this.getUIContext().getHostContext()!;
  private abilityName: string = (this.context as common.UIAbilityContext).abilityInfo.name;
  @Local public toolItems: Array<ToolbarItem> = [
    {
      value: 'toolItem2',
      symbolIcon: new SymbolGlyphModifier($r('sys.symbol.card_migration')),
      action: () => {
      }
    }
  ]

  private setProductQuantity(value: number): void {
    const nextValue = Math.min(Math.max(value, ProductDetail.MIN_PRODUCT_QUANTITY), ProductDetail.MAX_PRODUCT_QUANTITY);
    this.productQuantity = nextValue;
    this.productQuantityText = nextValue.toString();
  }

  private handleQuantityInput(value: string): void {
    const quantityText = value.replace(/[^0-9]/g, '');
    if (quantityText.length === 0) {
      this.productQuantityText = '';
      return;
    }
    this.setProductQuantity(Number(quantityText));
  }

  private normalizeQuantityInput(): void {
    if (this.productQuantityText.length === 0) {
      this.setProductQuantity(ProductDetail.MIN_PRODUCT_QUANTITY);
      return;
    }
    this.setProductQuantity(Number(this.productQuantityText));
  }

  @Builder
  private quantitySelector() {
    Row() {
      Text('购买数量')
        .fontSize(14)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.text_primary'))

      Blank()

      Row() {
        Text('-')
          .width(36)
          .height(32)
          .fontSize(20)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.productQuantity <= ProductDetail.MIN_PRODUCT_QUANTITY ? '#4D000000' : '#262626')
          .textAlign(TextAlign.Center)
          .onClick(() => {
            if (this.productQuantity > ProductDetail.MIN_PRODUCT_QUANTITY) {
              this.setProductQuantity(this.productQuantity - 1);
            }
          })

        TextInput({ text: this.productQuantityText })
          .id('quantity_input')
          .type(InputType.Number)
          .maxLength(3)
          .width(52)
          .height(28)
          .fontSize(12)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_primary'))
          .textAlign(TextAlign.Center)
          .caretColor('#CF0A2C')
          .border({ radius: 6 })
          .padding({ left: 0, right: 0 })
          .onChange((value: string) => {
            this.handleQuantityInput(value);
          })
          .onBlur(() => {
            this.normalizeQuantityInput();
          })

        Text('+')
          .width(36)
          .height(32)
          .fontSize(20)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.productQuantity >= ProductDetail.MAX_PRODUCT_QUANTITY ? '#4D000000' : '#262626')
          .textAlign(TextAlign.Center)
          .onClick(() => {
            if (this.productQuantity < ProductDetail.MAX_PRODUCT_QUANTITY) {
              this.setProductQuantity(this.productQuantity + 1);
            }
          })
      }
      .width(132)
      .height(34)
      .padding({ left: 2, right: 2 })
      .borderRadius(16)
    }
    .width('100%')
  }

  @Builder
  private paySheetBody() {
    Column() {
      PayCard({
        isOpen: this.isDialogOpen,
        detailType: this.detailType,
        widthBp: this.breakpoint.widthBreakpoint,
        quantitySelector: () => {
          this.quantitySelector();
        },
        onIsOpenChange: (v: boolean) => {
          this.isDialogOpen = v;
        },
        onDetailTypeChange: (v: string) => {
          this.detailType = v;
        }
      })
        .layoutWeight(1)
    }
    .id('product_sheet')
    .width('100%')
    .height('100%')
  }

  build() {
    HdsNavDestination() {
      ProductDetailContent({
        onBuyClick: () => {
          this.detailType = 'detailPayCard';
          this.isDialogOpen = true;
        }
      })
        .bindSheet($$this.isDialogOpen, this.paySheetBody(), {
          title: { title: '规格' },
          preferType: SheetType.CENTER,
          height: 620,
          // keyboardAvoidMode: SheetKeyboardAvoidMode.TRANSLATE_AND_RESIZE
        })
    }
    .titleBar(this.breakpoint.widthBreakpoint === WidthBreakpoint.WIDTH_SM ?
      {
        content: {
          menu: {
            value: [{
              content: {
                label: 'menu1',
                icon: $r('sys.symbol.dot_grid_2x2'),
                isEnabled: true,
              },
            }]
          },
        }
      } : {
        content: {
          menu: {
            value: [{
              content: {
                label: 'menu1',
                icon: $r('sys.symbol.dot_grid_2x2'),
                isEnabled: true,
              },
            }, {
              content: {
                label: 'menu2',
                icon: $r('sys.symbol.rectangle_split_2x1'),
                isEnabled: true,
                action: () => {
                  let newAbilityName: string = ''
                  if (this.abilityName === 'ShopSecondAbility') {
                    newAbilityName = 'MultiShoppingAbility';
                  } else {
                    newAbilityName = 'ShopSecondAbility';
                  }
                  if (!this.isSplitMode) {
                    let want: Want = {
                      bundleName: 'com.example.multishoppingpricecomparison',
                      abilityName: newAbilityName
                    };
                    let options: StartOptions = {
                      windowMode: AbilityConstant.WindowMode.WINDOW_MODE_SPLIT_PRIMARY
                    };
                    (this.context as common.UIAbilityContext).startAbility(want, options).catch(() => {
                    });
                  } else {
                    (this.context as common.UIAbilityContext).terminateSelf().catch(() => {
                    });
                  }
                }
              }
            }]
          },
        },
        style: {
          originalStyle: {
            backgroundStyle: {
              backgroundColor: $r('app.color.title_bar_clear')
            },
            contentStyle: {
              backIconStyle: {
                backgroundColor: $r('app.color.title_bar_button_bg')
              },
              menuStyle: {
                backgroundColor: $r('app.color.title_bar_button_bg')
              },
            }
          },
          scrollEffectOpts: {
            enableScrollEffect: false,
            scrollEffectType: ScrollEffectType.GRADIENT_BLUR,
          },
        },
        enableComponentSafeArea: new WidthBreakpointType(false, false, true,
          true).getValue(this.breakpoint.widthBreakpoint)
      })
  }
}
