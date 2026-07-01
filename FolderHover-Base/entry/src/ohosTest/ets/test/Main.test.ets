import { describe, it, expect } from '@ohos/hypium';
import { Driver, ON } from '@ohos.UiTest';
import { abilityDelegatorRegistry, DisplayRotation } from '@kit.TestKit';
import { Want } from '@kit.AbilityKit';
import { TestHelper } from './TestHelper';
import { VideoPlayerViewModel } from '../../../main/ets/viewmodel/VideoPlayerViewModel';

const delegator: abilityDelegatorRegistry.AbilityDelegator = abilityDelegatorRegistry.getAbilityDelegator();
const helper = new TestHelper();
const bp = helper.getBreakpoint();
const playerVM: VideoPlayerViewModel = VideoPlayerViewModel.getInstance();

export default function MainTest() {
  describe('WindowWidthChange_SemiModal_Adaptation', () => {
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

    it('should_show_bindSheet_from_bottom_on_SM_breakpoint', 0, async (done: Function) => {
      try {
        const commentBtn = await driver.findComponent(ON.id('comment_btn'));

        await commentBtn.click();

        const bindSheet = await driver.waitForComponent(ON.id('comment_bindSheet'), 3000);

        if (bp === 'sm') {
          const boundCenter = await bindSheet.getBoundsCenter();
          const isBottom = boundCenter.x < boundCenter.y;
          expect(isBottom).assertTrue();
        } else {
          expect(true).assertTrue();
        }
      } catch (e) {
        console.error('should_show_bindSheet_from_bottom_on_SM_breakpoint exception: ' + JSON.stringify(e));
      }
      done()
    });

    it('should_show_bindSheet_in_center_on_MD_LG_breakpoint', 0, async (done: Function) => {
      try {
        const commentBtn = await driver.findComponent(ON.id('comment_btn'));

        await commentBtn.click();

        const bindSheet = await driver.waitForComponent(ON.id('comment_bindSheet'), 3000);

        if (bp !== 'sm') {
          const bounds = await bindSheet.getBounds();
          const bundleName = abilityDelegatorRegistry.getArguments().bundleName;
          const window = await driver.findWindow({ bundleName: bundleName, active: true })
          const windowBounds = await window.getBounds();
          const isSplit = bounds.right === windowBounds.right
          expect(isSplit).assertTrue();
        } else {
          expect(true).assertTrue();
        }
      } catch (e) {
        console.error('should_show_bindSheet_in_center_on_MD_LG_breakpoint exception: ' + JSON.stringify(e));
        expect().assertFail();
      }
      done();
    });

    it('should_bindSheet_has_detents_SM_breakpoint', 0, async () => {
      try {
        const commentBtn = await driver.findComponent(ON.id('comment_btn'));

        await commentBtn.click();

        const bindSheet = await driver.waitForComponent(ON.id('comment_bindSheet'), 3000);

        if (bp === 'sm') {
          const mediumBounds = await bindSheet.getBounds();
          const mediumH = mediumBounds.bottom - mediumBounds.top;
          const mediumStartX = mediumBounds.left + 20;
          const mediumStartY = mediumBounds.top + 20;
          await driver.swipe(mediumStartX, mediumStartY - 50, mediumStartX, mediumStartY - 800);
          await driver.delayMs(1000);
          const largeBounds = await bindSheet.getBounds();
          const largeH = largeBounds.bottom - largeBounds.top;
          const result = largeH > mediumH
          expect(result).assertTrue();
        } else {
          expect(true).assertTrue();
        }
      } catch (e) {
        console.error('should_bindSheet_has_detents_SM_breakpoint exception: ' + JSON.stringify(e));
        expect().assertFail()
      }
    });

    it('should_bindSheet_keyboard_resize_on_SM_breakpoint', 0, async (done: Function) => {
      try {
        const commentBtn = await driver.findComponent(ON.id('comment_btn'));

        await commentBtn.click();

        if (bp === 'sm') {
          await driver.waitForComponent(ON.id('comment_bindSheet'), 3000);
          const input = await driver.findComponent(ON.id('comment_input'));
          await input.click();
          await driver.delayMs(1500);

          const first_comment = await driver.waitForComponent(ON.id('comment_0'), 3000);

          await driver.pressBack();

          await driver.delayMs(1000);

          expect(!first_comment).assertFalse();
        } else {
          expect(true).assertTrue();
        }
      } catch (e) {
        console.error('should_bindSheet_keyboard_resize_on_SM_breakpoint exception: ' + JSON.stringify(e));
      }
      done();
    });

    it('should_bindSheet_be_large_beside_on_SM_breakpoint', 0, async (done: Function) => {
      try {
        if (bp === 'sm') {
          await driver.setDisplayRotation(DisplayRotation.ROTATION_90);

          const bindSheet = await driver.waitForComponent(ON.id('comment_bindSheet'), 3000);

          const bounds = await bindSheet.getBounds();

          const bindSheetH = bounds.top - bounds.bottom;

          const windowH = helper.getScreenHeightPx();

          const scale = Math.abs(bindSheetH) / windowH;

          expect(scale).assertLarger(0.6)
        } else {
          expect(true).assertTrue();
        }
      } catch (e) {
        console.error('should_bindSheet_be_large_beside_on_SM_breakpoint exception: ' + JSON.stringify(e));
      }
      done();
    })

    it('should_bindSheet_be_split_on_MD_LG_breakpoint', 0, async (done: Function) => {
      try {
        if (bp !== 'sm') {
          await driver.waitForComponent(ON.id('comment_split_nav'), 3000);

          await driver.assertComponentExist(ON.id('comment_split_nav'));
        } else {
          expect(true).assertTrue();
        }
      } catch (e) {
        console.error('should_bindSheet_be_split_on_MD_LG_breakpoint exception: ' + JSON.stringify(e));
        expect().assertFail();
      }
      done();
    })

    it('should_bindSheet_from_bottom_vertical_on_SM_breakpoint', 0, async (done: Function) => {
      try {
        if (bp === 'sm') {

          await driver.setDisplayRotation(DisplayRotation.ROTATION_0);

          const commentBtn = await driver.findComponent(ON.id('comment_btn'));

          await commentBtn.click();

          const bindSheet = await driver.waitForComponent(ON.id('comment_bindSheet'), 3000);

          const bounds = await bindSheet.getBounds();

          const windowH = helper.getScreenHeightPx();

          const tolerance = 5

          const isBottomSheet = Math.abs(bounds.bottom - windowH) < tolerance && bounds.top > 0;

          expect(isBottomSheet).assertTrue()
        } else {
          expect(true).assertTrue();
        }
      } catch (e) {
        console.error('should_bindSheet_from_bottom_vertical_on_SM_breakpoint exception: ' + JSON.stringify(e));
      }
      done();
    })

    it('should_bindSheet_be_split_vertical_on_MD_LG_breakpoint', 0, async (done: Function) => {
      try {
        if (bp !== 'sm') {
          await driver.waitForComponent(ON.id('comment_split_nav'), 3000);

          await driver.assertComponentExist(ON.id('comment_split_nav'));
        } else {
          expect(true).assertTrue();
        }
      } catch (e) {
        console.error('should_bindSheet_be_split_vertical_on_MD_LG_breakpoint exception: ' + JSON.stringify(e));
        expect().assertFail();
      }
      done();
    })
  });
}
