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
    let driver = Driver.create();
    it('StartEntryAbilityTest', 0, async (done: Function) => {
      const bundleName = abilityDelegatorRegistry.getArguments().bundleName;
      const want: Want = {
        bundleName: bundleName,
        abilityName: 'MultiShoppingAbility'
      };
      await delegator.startAbility(want);
      await driver.waitForIdle(4000, 5000);
      done();
    });

    it('should_bindSheet_from_bottom_on_SM_breakpoint', 0, async (done: Function) => {
      try {
        if (bp === 'sm') {
          const commentBtn = await driver.waitForComponent(ON.text('分类'), 5000);

          await commentBtn.click();

          const commodity = await driver.waitForComponent(ON.id('Mate 60 Pro'), 5000);

          await commodity.click();

          const productBuy = await driver.waitForComponent(ON.id('product_buy'), 5000);

          await productBuy.click();

          const bindSheet = await driver.waitForComponent(ON.id('product_sheet'), 3000);

          const bounds = await bindSheet.getBounds();

          const windowH = helper.getScreenHeightPx();

          const tolerance = 5

          const isBottomSheet = Math.abs(bounds.bottom - windowH) < tolerance && bounds.top > 0;

          expect(isBottomSheet).assertTrue()
        } else {
          expect(true).assertTrue();
        }
      } catch (e) {
        console.error('should_bindSheet_from_bottom_on_SM_breakpoint exception: ' + JSON.stringify(e));
      }
      done()
    });

    it('should_bindSheet_from_center_on_MD_breakpoint', 0, async (done: Function) => {
      try {
        if (bp === 'md') {
          const commentBtn = await driver.waitForComponent(ON.text('分类'), 5000);

          await commentBtn.click();

          const commodity = await driver.waitForComponent(ON.id('Mate 60 Pro'), 5000);

          await commodity.click();

          const productBuy = await driver.waitForComponent(ON.id('product_buy'), 5000);

          await productBuy.click();

          const bindSheet = await driver.waitForComponent(ON.id('product_sheet'), 3000);

          const bounds = await bindSheet.getBounds();

          const windowH = helper.getScreenHeightPx();

          const windowW = helper.getScreenWidthPx();

          const tolerance = 200;

          const center = await bindSheet.getBoundsCenter()

          const isHorizontalCenter = (windowW / 2 === center.x)

          const isVerticalCenter = (center.y - windowH / 2 < tolerance)

          const isCenterSheet = isHorizontalCenter && isVerticalCenter;

          expect(isCenterSheet).assertTrue()
        } else {
          expect(true).assertTrue();
        }
      } catch (e) {
        console.error('should_bindSheet_from_center_on_MD_breakpoint exception: ' + JSON.stringify(e));
      }
      done();
    });

    it('should_bindSheet_show_in_center_on_LG_breakpoint', 0, async (done: Function) => {
      try {
        if (bp === 'lg' || bp === 'xl') {
          const commentBtn = await driver.waitForComponent(ON.text('分类'), 2000);

          await commentBtn.click();

          const commodity = await driver.waitForComponent(ON.id('Mate 60 Pro'), 2000);

          await commodity.click();

          const productBuy = await driver.waitForComponent(ON.id('product_buy'), 2000);

          await productBuy.click();

          const bindSheet = await driver.waitForComponent(ON.id('product_sheet'), 3000);

          const bounds = await bindSheet.getBounds();

          const windowH = helper.getScreenHeightPx();

          const windowW = helper.getScreenWidthPx();

          const tolerance = 200;

          const center = await bindSheet.getBoundsCenter()

          const isHorizontalCenter = (windowW / 2 === center.x)

          const isVerticalCenter = (center.y - windowH / 2 < tolerance)

          const isCenterSheet = isHorizontalCenter && isVerticalCenter;

          expect(isCenterSheet).assertTrue()
        } else {
          expect(true).assertTrue();
        }
      } catch (e) {
        console.error('should_bindSheet_show_on_LG_breakpoint exception: ' + JSON.stringify(e));
      }
      done()
    });

    it('should_bindSheet_keyboard_resize_on_SM_breakpoint', 0, async (done: Function) => {
      try {
        if (bp === 'sm') {
          await driver.waitForComponent(ON.id('product_sheet'), 3000);

          const input = await driver.findComponent(ON.id('quantity_input'));
          await input.click();

          await driver.delayMs(1500)

          const address = await driver.waitForComponent(ON.id('pay_address_card'), 3000);

          expect(address).assertNull();

          // 收起软键盘
          await driver.pressBack();
        } else {
          expect(true).assertTrue();
        }
      } catch (e) {
        console.error('should_bindSheet_keyboard_resize_on_SM_breakpoint exception: ' + JSON.stringify(e));
      }
      done()
    });
  });
}
