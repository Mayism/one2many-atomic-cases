import { describe, it, expect } from '@ohos/hypium';
import { Driver, ON } from '@ohos.UiTest';
import { abilityDelegatorRegistry, DisplayRotation } from '@kit.TestKit';
import { Want } from '@kit.AbilityKit';
import { TestHelper } from './TestHelper';

const delegator: abilityDelegatorRegistry.AbilityDelegator = abilityDelegatorRegistry.getAbilityDelegator();
const helper = new TestHelper();
const bp = helper.getBreakpoint();

export default function MainTest() {
  describe('WindowWidthChange_SemiModal_Adaptation', () => {
    let helper = new TestHelper();
    let driver = Driver.create();
    it('StartEntryAbilityTest', 0, async (done: Function) => {
      const bundleName = abilityDelegatorRegistry.getArguments().bundleName;
      const want: Want = {
        bundleName: bundleName,
        abilityName: 'EntryAbility'
      };
      await delegator.startAbility(want);
      await driver.waitForIdle(4000, 5000);
      done();
    });

    it('should_dialog_width_less_than_400_on_SM_breakpoint', 0, async (done: Function) => {
      try {
        const commentBtn = await driver.findComponent(ON.id('comment_btn'));

        await commentBtn.click();

        await driver.waitForComponent(ON.id('comment_bindSheet'), 3000);

        if (bp === 'sm') {
          const complain = await driver.findComponent(ON.id('comment_complain'));

          await complain.click();

          const dialog = await driver.waitForComponent(ON.id('dialog_content'), 3000);

          const bounds = await dialog.getBounds();

          const density = helper.getScreenDensity();

          const dialogWidthVp = (bounds.right - bounds.left) / density;

          const windowWidthVp = helper.getScreenWidthVp();

          expect(windowWidthVp - 32).assertEqual(dialogWidthVp);
        } else {
          expect(true).assertTrue();
        }
        done();
      } catch (e) {
        console.error('should_dialog_width_less_than_400_on_SM_breakpoint exception: ' + JSON.stringify(e));
      }
      done()
    });

    it('should_dialog_width_equal_400_on_MD_LG_breakpoint', 0, async (done: Function) => {
      try {
        const commentBtn = await driver.findComponent(ON.id('comment_btn'));

        await commentBtn.click();

        await driver.waitForComponent(ON.id('comment_bindSheet'), 3000);

        if (bp !== 'sm') {
          const complain = await driver.findComponent(ON.id('comment_complain'));

          await complain.click();

          const dialog = await driver.waitForComponent(ON.id('dialog_content'), 3000);

          const bounds = await dialog.getBounds();

          const density = helper.getScreenDensity();

          const dialogWidthVp = (bounds.right - bounds.left) / density;

          expect(dialogWidthVp).assertEqual(400);
          // 弹窗关闭
          await driver.pressBack();
        } else {
          expect(true).assertTrue();
        }
      } catch (e) {
        console.error('should_dialog_width_equal_400_on_MD_LG_breakpoint exception: ' + JSON.stringify(e));
      }
      done()
    });
  });
}
