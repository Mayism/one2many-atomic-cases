import { abilityDelegatorRegistry, Driver } from '@kit.TestKit';
import { Want } from '@kit.AbilityKit';

export class TestHelper {
  static readonly driver: Driver = Driver.create();

  static async startAbility(): Promise<void> {
    const bundleName = abilityDelegatorRegistry.getArguments().bundleName;
    const want: Want = {
      bundleName: bundleName,
      abilityName: 'EntryAbility'
    };
    await abilityDelegatorRegistry.getAbilityDelegator().startAbility(want);
    await TestHelper.driver.waitForIdle(4000, 5000);
  }
}
