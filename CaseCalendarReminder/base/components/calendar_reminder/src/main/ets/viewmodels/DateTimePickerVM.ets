import { DEFAULT_START_TIME, DEFAULT_END_TIME } from '../common/CommonConst';

@ObservedV2
export class DateTimePickerVM {

  @Trace
  public start: Date = new Date(DEFAULT_START_TIME);

  @Trace
  public end: Date = new Date(DEFAULT_END_TIME);

  @Trace
  public selected: Date = new Date();

  @Trace
  public isLunar: boolean = false;

  @Trace
  public isOpen: boolean = false;

  @Trace
  public isEnableTimePicker: boolean = true;

  @Trace
  public onConfirm: (date: Date, isLunar: boolean) => void = () => {};

  @Trace
  public onWillDismiss: (reason: DismissReason) => void = () => {};

  @Trace
  public close: () => void = () => {};

  public clone(): DateTimePickerVM {
    const model: DateTimePickerVM = new DateTimePickerVM();
    model.start = new Date(this.start.getTime());
    model.end = new Date(this.end.getTime());
    model.selected = new Date(this.selected.getTime());
    model.isLunar = this.isLunar;
    model.isOpen = this.isOpen;
    model.isEnableTimePicker = this.isEnableTimePicker;
    model.onConfirm = this.onConfirm;
    model.onWillDismiss = this.onWillDismiss;
    model.close = this.close;
    return model;
  }
}
