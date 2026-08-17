import { DateTimePickerVM } from '../viewmodels/DateTimePickerVM';
import { DateUtils } from '../utils/DateUtils';

@ComponentV2
export struct DateTimePickerContent {

  @Param @Require
  public model: DateTimePickerVM = new DateTimePickerVM();

  @Local
  private selectedDate: Date = new Date(this.model.selected);

  @Local
  private selectedTime: Date = new Date(this.model.selected);

  @Local
  private isLunar: boolean = this.model.isLunar;

  @Computed
  private get title(): string {
    const date: Date = new Date(this.selectedDate);
    const year: string = DateUtils.getYearLabel(date, this.isLunar);
    const month: string = DateUtils.getMonthLabel(date, this.isLunar);
    const day: string = DateUtils.getDayLabel(date, this.isLunar);
    const weekday: string = DateUtils.getWeekdayLabel(date);
    return year + month + day + weekday;
  }

  private scroller: Scroller = new Scroller();

  public build(): void {
    Stack({ alignContent: Alignment.Center }) {
      Column()
        .width('100%')
        .height('100%')
        .onClick(() => this.model.onWillDismiss(DismissReason.TOUCH_OUTSIDE))
      Row() {
        Column() {
          RelativeContainer() {
            Scroll(this.scroller) {
              Column() {
                Text(this.title)
                  .width('100%')
                  .height(56)
                  .maxLines(1)
                  .fontColor($r('sys.color.font_primary'))
                  .fontSize($r('sys.float.Title_S'))
                  .fontWeight(FontWeight.Bold)
                  .textAlign(TextAlign.Center)
                  .margin({ bottom: 8 })
                Blank()
                  .height(8)
                Row() {
                  DatePicker({
                    start: this.model.start,
                    end: this.model.end,
                    selected: this.selectedDate
                  })
                    .width(this.model.isEnableTimePicker ? '60%' : '100%')
                    .lunar(this.isLunar)
                    .disappearTextStyle({ font: { size: $r('sys.float.Body_M') } })
                    .textStyle({ font: { size: $r('sys.float.Body_M') } })
                    .selectedTextStyle({ font: { size: $r('sys.float.Subtitle_M') } })
                    .onDateChange((date: Date) => this.selectedDate = date)
                  if (this.model.isEnableTimePicker) {
                    TimePicker({
                      selected: this.selectedTime,
                      format: TimePickerFormat.HOUR_MINUTE
                    })
                      .width('40%')
                      .useMilitaryTime(true)
                      .disappearTextStyle({ font: { size: $r('sys.float.Body_M') } })
                      .textStyle({ font: { size: $r('sys.float.Body_M') } })
                      .selectedTextStyle({ font: { size: $r('sys.float.Subtitle_M') } })
                      .onChange((result: TimePickerResult) => this.selectedTime.setHours(result.hour, result.minute))
                  }
                }
                .width('100%')
                .constraintSize({ minHeight: 60, maxHeight: 'calc(80% - 192vp)' }) // 其它区域总高度192vp，窗口高度缩小时优先压缩自身，为其它区域留出空间
                Blank()
                  .height(8)
                Row() {
                  Checkbox()
                    .width(24)
                    .height(24)
                    .select(this.isLunar)
                    .shape(CheckBoxShape.CIRCLE)
                    .onChange((value: boolean) => this.isLunar = value)
                  Text('显示农历')
                    .height(48)
                    .padding({ left: 4 })
                    .fontColor($r('sys.color.font_primary'))
                    .fontSize($r('sys.float.Body_M'))
                    .fontWeight(FontWeight.Regular)
                    .onClick(() => this.isLunar = !this.isLunar)
                }
              }
              .padding({ left: 24, right: 24 })
              .alignItems(HorizontalAlign.Start)
            }
            .id('scroll')
            .constraintSize({ maxHeight: 'calc(80% - 64vp)' }) // 滚动区 + 按钮区不超过窗口高度 80%
            .scrollBar(BarState.Off)
            .edgeEffect(EdgeEffect.Spring, { alwaysEnabled: false })
            Column() {
              ScrollBar({ scroller: this.scroller })
                .height('100%')
            }
            .padding({ top: Math.sqrt(32 * 32 - 28 * 28) }) // 根据圆的标准方程 x² + y² = r² 计算避让距离y，避免滚动条超出圆角半径
            .hitTestBehavior(HitTestMode.None)
            .alignRules({
              top: { anchor: 'scroll', align: VerticalAlign.Top },
              bottom: { anchor: 'scroll', align: VerticalAlign.Bottom },
              right: { anchor: 'scroll', align: HorizontalAlign.End }
            })
          }
          .width('100%')
          .height('auto')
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
              .onClick(() => {
                const date: Date = new Date(this.selectedDate);
                date.setHours(
                  this.selectedTime.getHours(),
                  this.selectedTime.getMinutes(),
                  this.selectedTime.getSeconds()
                );
                this.model.onConfirm(date, this.isLunar);
              })
          }
          .width('100%')
          .height(64)
          .padding({ left: 16, right: 16, bottom: 16, top: 8 })
        }
        .layoutWeight(1)
      }
      .id('time_picker_dialog')
      .margin({ left: 16, right: 16 })
      .borderRadius(32)
      .backgroundColor($r('sys.color.comp_background_primary'))
    }
  }
}
