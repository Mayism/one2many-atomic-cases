import { ReminderPickerVM } from '../viewmodels/ReminderPickerVM';
import { ReminderUtils } from '../utils/ReminderUtils';

const TIME_FOR_NORMAL: Array<number | undefined> = [
  undefined, 0, 5, 10, 15, 30, 60, 120, 1440, 2 * 1440, 7 * 1440
];

const TIME_FOR_ALL_DAY: Array<number | undefined> = [
  undefined, 0, 1440, 2 * 1440, 3 * 1440, 7 * 1440
];

@ComponentV2
export struct ReminderPickerContent {

  @Param @Require
  public model: ReminderPickerVM = new ReminderPickerVM();

  @Local
  private time: number[] = [...this.model.reminderTime];

  @Computed
  private get data(): Array<number | undefined> {
    return this.model.isAllDay ? TIME_FOR_ALL_DAY : TIME_FOR_NORMAL;
  }

  public build(): void {
    Stack({ alignContent: Alignment.Center }) {
      Column()
        .width('100%')
        .height('100%')
        .onClick(() => this.model.onWillDismiss(DismissReason.TOUCH_OUTSIDE))
      Row() {
        Column() {
          Text('添加提醒')
            .width('100%')
            .height(56)
            .maxLines(1)
            .fontColor($r('sys.color.font_primary'))
            .fontSize($r('sys.float.Title_S'))
            .fontWeight(FontWeight.Bold)
            .textAlign(TextAlign.Center)
            .margin({ bottom: 8 })
          Scroll() {
            Column() {
              ForEach(this.data, (item: number | undefined, index: number) => {
                if (index !== 0) {
                  Divider()
                }
                Button() {
                  Row() {
                    Text(ReminderUtils.getReminderTimesLabel(item === undefined ? [] : [item], this.model.isAllDay))
                      .layoutWeight(1)
                      .maxLines(1)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                      .fontColor($r('sys.color.font_primary'))
                      .fontSize($r('sys.float.Subtitle_M'))
                      .fontWeight(FontWeight.Medium)
                    Checkbox()
                      .select(
                        (item !== undefined && this.time.includes(item)) ||
                        (item === undefined && this.time.length === 0)
                      )
                      .shape(CheckBoxShape.CIRCLE)
                      .hitTestBehavior(HitTestMode.None)
                  }
                }
                .width('100%')
                .height(48)
                .type(ButtonType.Normal)
                .borderRadius(16)
                .padding({ left: 8, right: 8 })
                .backgroundColor($r('sys.color.comp_background_primary'))
                .onClick(() => {
                  if (item === undefined) {
                    this.time = [];
                  } else if (this.time.includes(item)) {
                    this.time = this.time.filter(v => v !== item);
                  } else {
                    this.time.push(item);
                  }
                })
              }, (item: number | undefined, index: number) => item + index.toString())
            }
            .width('100%')
            .padding({ left: 16, right: 16 })
            .alignItems(HorizontalAlign.Start)
          }
          .height(Math.min(this.data.length * 48, 7 * 48) + 8)
          .constraintSize({ maxHeight: 'calc(80% - 120vp)' })
          .scrollBar(BarState.Auto)
          .edgeEffect(EdgeEffect.Spring, { alwaysEnabled: true })
          Row() {
            Button('取消')
              .height(40)
              .layoutWeight(1)
              .backgroundColor($r('sys.color.comp_background_primary'))
              .fontColor($r('sys.color.font_emphasize'))
              .onClick(() => this.model.onWillDismiss(DismissReason.CLOSE_BUTTON))
            Divider()
              .width(16)
              .height(24)
              .vertical(true)
            Button('确定')
              .height(40)
              .layoutWeight(1)
              .backgroundColor($r('sys.color.comp_background_primary'))
              .fontColor($r('sys.color.font_emphasize'))
              .onClick(() => this.model.onConfirm([...this.time]))
          }
          .width('100%')
          .height(64)
          .padding({ left: 16, right: 16, bottom: 16, top: 8 })
        }
        .layoutWeight(1)
      }
      .id('add_reminder_dialog')
      .margin({ left: 16, right: 16 })
      .borderRadius(32)
      .backgroundColor($r('sys.color.comp_background_primary'))
    }
  }
}
