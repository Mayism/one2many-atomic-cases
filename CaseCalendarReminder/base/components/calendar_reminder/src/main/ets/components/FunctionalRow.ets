import { FunctionalMode } from '../common/CustomTypes';

@ComponentV2
export struct FunctionalRow {

  @Param
  public mode: FunctionalMode = FunctionalMode.BUTTON;

  @Param
  public label: string = '';

  @Param
  public showTopDivider: boolean = true;

  @Param
  public defaultHeight: number = 48;

  @Param
  public isDisable: boolean = false;

  @Param
  public isPreview: boolean = false;

  @Param
  public inputText: string = '';

  @Param
  public inputMaxLength: number = -1;

  @Param
  public inputAlign: Alignment = Alignment.Start;

  @Param
  public isShowInputCounter: boolean = false;

  @Param
  public buttonText: string = '';

  @Param
  public isToggleOn: boolean = false;

  @Event
  public onButtonClick: Callback<void> = () => {};

  @Event
  public onTextChange: Callback<string> = () => {};

  @Event
  public onToggleChange: Callback<boolean> = () => {};

  public build(): void {
    Column() {
      if (this.showTopDivider) {
        Divider()
          .padding({ left: 8, right: 8 })
      }
      if (this.mode === FunctionalMode.BUTTON) {
        Button() {
          Row() {
            this.buildLabel()
            Text(this.buttonText)
              .layoutWeight(1)
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .textAlign(TextAlign.End)
              .fontColor($r('sys.color.font_secondary'))
              .fontSize($r('sys.float.Body_M'))
              .fontWeight(FontWeight.Regular)
              .opacity(this.isDisable ? 0.4 : 1)
            if (!this.isPreview) {
              SymbolGlyph($r('sys.symbol.chevron_right'))
                .fontSize(24)
                .fontColor([$r('sys.color.icon_fourth')])
                .margin({ left: 4, right: 4 })
                .opacity(this.isDisable ? 0.4 : 1)
            }
          }
        }
        .width('100%')
        .height(this.defaultHeight)
        .type(ButtonType.Normal)
        .borderRadius(16)
        .padding({ left: 8, right: 8 })
        .backgroundColor($r('sys.color.comp_background_primary'))
        .onClick(() => this.onButtonClick())
        .hitTestBehavior(this.isDisable || this.isPreview ? HitTestMode.None : HitTestMode.Default)
      } else if (this.mode === FunctionalMode.TOGGLE) {
        Row() {
          this.buildLabel()
          Toggle({ type: ToggleType.Switch, isOn: this.isToggleOn })
            .onChange((isOn: boolean) => this.onToggleChange(isOn))
            .opacity(this.isDisable || this.isPreview ? 0.4 : 1)
            .hitTestBehavior(this.isDisable || this.isPreview ? HitTestMode.None : HitTestMode.Default)
        }
        .width('100%')
        .height(this.defaultHeight)
        .padding({ left: 8, right: 8 })
        .justifyContent(FlexAlign.SpaceBetween)
      } else if (this.mode === FunctionalMode.TEXT_INPUT) {
        if (!this.isPreview) {
          TextArea({ placeholder: this.label, text: this.inputText })
            .width('100%')
            .height(this.defaultHeight)
            .lineHeight(24)
            .align(this.inputAlign)
            .padding({ left: 8, right: 8, top: 0, bottom: 0 })
            .borderRadius(0)
            .fontSize($r('sys.float.Body_L'))
            .fontColor($r('sys.color.font_primary'))
            .fontWeight(FontWeight.Regular)
            .placeholderFont({ size: $r('sys.float.Body_L'), weight: FontWeight.Regular })
            .placeholderColor($r('sys.color.font_secondary'))
            .backgroundColor(Color.Transparent)
            .maxLength(this.inputMaxLength)
            .showCounter(this.isShowInputCounter, { thresholdPercentage: 80, highlightBorder: false })
            .onChange((value: string) => this.onTextChange(value))
        } else if (this.inputText) {
          Text(this.inputText)
            .width('100%')
            .align(this.inputAlign)
            .constraintSize({ minHeight: this.defaultHeight })
            .fontSize($r('sys.float.Body_L'))
            .fontColor($r('sys.color.font_primary'))
            .padding(this.inputAlign === Alignment.Start ? 8 : { left: 8, right: 8 })
        }
      }
    }
  }

  @Builder
  private buildLabel(): void {
    Text(this.label)
      .width('35%')
      .maxLines(1)
      .textAlign(TextAlign.Start)
      .fontColor($r('sys.color.font_primary'))
      .fontSize($r('sys.float.Subtitle_M'))
      .fontWeight(FontWeight.Medium)
      .opacity(this.isDisable ? 0.4 : 1)
  }
}
