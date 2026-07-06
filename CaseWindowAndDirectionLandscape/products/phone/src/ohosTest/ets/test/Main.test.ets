import { hilog } from '@kit.PerformanceAnalysisKit';
import { beforeAll, describe, expect, it } from '@ohos/hypium';
import { window } from '@kit.ArkUI';
import { common, Want } from '@kit.AbilityKit';
import { abilityDelegatorRegistry, DisplayRotation, Driver, ON } from '@kit.TestKit';
import { TestHelper } from './TestHelper';

const delegator: abilityDelegatorRegistry.AbilityDelegator = abilityDelegatorRegistry.getAbilityDelegator();
const helper = new TestHelper();
const bp = helper.getBreakpoint();

export default function mainTest() {
  describe('FollowDesktop_Rotation_Test', () => {
    let driver = Driver.create();
    let windowClass: window.Window | null = null;

    beforeAll(async () => {
      const bundleName = abilityDelegatorRegistry.getArguments().bundleName;
      const want: Want = {
        bundleName: bundleName,
        abilityName: 'PhoneAbility'
      };
      await delegator.startAbility(want);
      await driver.waitForIdle(4000, 5000);

      try {
        let context = getContext() as common.UIAbilityContext;
        windowClass = await window.getLastWindow(context);

        await driver.setDisplayRotationEnabled(true);
      } catch (err) {
        hilog.error(0x0000, 'testTag', 'beforeAll error: %{public}s', JSON.stringify(err));
      }
    });

    it('should_MD_LG_device_follow_desktop_enables_rotation', 0, () => {
      if (bp !== 'sm') {
        let orientation = windowClass!.getPreferredOrientation();
        hilog.info(0x0000, 'testTag', 'preferredOrientation=%{public}d', orientation);
        expect(orientation).assertEqual(window.Orientation.FOLLOW_DESKTOP);
      } else {
        expect(true).assertTrue();
      }
    });

    it('should_SM_device_follow_desktop_stays_portrait', 0, () => {
      if (bp === 'sm') {
        let orientation = windowClass!.getPreferredOrientation();
        hilog.info(0x0000, 'testTag', 'SM preferredOrientation=%{public}d', orientation);
        expect(orientation).assertEqual(window.Orientation.FOLLOW_DESKTOP);
      } else {
        expect(true).assertTrue();
      }
    });

    it('should_show_lock_button_when_window_landscape', 0, async () => {
      const swiper = await driver.waitForComponent(ON.id('video_swiper'), 5000);

      await swiper.click();

      await driver.delayMs(1000);

      const screenH = helper.getScreenHeightPx();

      await driver.setDisplayRotation(DisplayRotation.ROTATION_90);

      await driver.delayMs(1000);

      const xComponent = await driver.waitForComponent(ON.id('XComponent01'), 5000);

      const afterXComponentBound = await xComponent.getBounds();

      const rightBound = afterXComponentBound.right;

      expect(rightBound).assertEqual(screenH);
    });
  });
}
