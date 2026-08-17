
@ObservedV2
export class ReminderPickerVM {

  @Trace
  public reminderTime: number[] = [];

  @Trace
  public isAllDay: boolean = false;

  @Trace
  public isOpen: boolean = false;

  @Trace
  public onConfirm: (reminderTime: number[]) => void = () => {};

  @Trace
  public onWillDismiss: (reason: DismissReason) => void = () => {};

  @Trace
  public close: () => void = () => {};
}
