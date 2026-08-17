import { util } from '@kit.ArkTS';
import { curves } from '@kit.ArkUI';

import { SegmentButtonItem } from '../common/CustomTypes';

@ComponentV2
export struct SimpleSegmentButton {

  @Param @Once
  public items: SegmentButtonItem[] = [];

  @Param @Once
  public initialSelectedIndex: number = 0;

  @Event
  public onSelectedIndexChange: (index: number) => void = () => {};

  @Local
  private selectedIndex: number = 0;

  private uiContext: UIContext = this.getUIContext();

  private readonly UUID: string = util.generateRandomUUID(false);

  public aboutToAppear(): void {
    const index: number = Math.trunc(this.initialSelectedIndex);
    if (index >= 0 && index < this.items.length) {
      this.selectedIndex = index;
    }
  }

  public build(): void {
    RelativeContainer() {
      if (this.items.length > 0) {
        Column()
          .height('100%')
          .borderRadius(20)
          .backgroundColor($r('sys.color.comp_background_primary'))
          .shadow({ color: $r('sys.color.comp_divider'), radius: 16, fill: false })
          .alignRules({
            left: { anchor: this.getAnchor(this.selectedIndex), align: HorizontalAlign.Start },
            right: { anchor: this.getAnchor(this.selectedIndex), align: HorizontalAlign.End }
          })
        ForEach(this.items, (item: SegmentButtonItem, index: number) => {
          Row() {
            Text(item.label)
              .width('100%')
              .textAlign(TextAlign.Center)
              .maxLines(1)
              .fontSize($r('sys.float.Body_M'))
              .fontWeight(FontWeight.Medium)
              .fontColor(this.selectedIndex === index ? $r('sys.color.font_primary') : $r('sys.color.font_secondary'))
          }
          .height('100%')
          .id(this.getAnchor(index))
          .chainMode(Axis.Horizontal, ChainStyle.PACKED)
          .chainWeight({ horizontal: 1 })
          .alignRules({
            left: index === 0 ?
              { anchor: '__container__', align: HorizontalAlign.Start } :
              { anchor: this.getAnchor(index - 1), align: HorizontalAlign.End },
            right: index === (this.items.length - 1) ?
              { anchor: '__container__', align: HorizontalAlign.End } :
              { anchor: this.getAnchor(index + 1), align: HorizontalAlign.Start}
          })
          .onClick(() => this.changeSelectedIndex(index))
        }, (item: SegmentButtonItem, index: number) => JSON.stringify(item) + index)
      }
    }
    .width('100%')
    .height(40)
    .padding(2)
    .borderRadius(20)
    .backgroundColor($r('sys.color.comp_background_tertiary'))
  }

  private getAnchor(index: number): string {
    return index + this.UUID;
  }

  private changeSelectedIndex(index: number): void {
    if (index === this.selectedIndex) {
      return;
    }
    this.uiContext.animateTo({ curve: curves.interpolatingSpring(-1, 1, 328, 32) }, () => this.selectedIndex = index);
    this.onSelectedIndexChange(index);
  }
}
