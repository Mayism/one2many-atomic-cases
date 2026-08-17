# 通用日程提醒组件快速入门

## 目录

- [简介](#简介)
- [约束与限制](#约束与限制)
- [使用](#使用)
- [API参考](#API参考)
- [示例代码](#示例代码)

## 简介

本组件提供了通用的日程提醒功能，支持添加/编辑日程并同步至系统日历，支持查看日程详情。

<div style='overflow-x:auto'>
  <table style='min-width:800px'>
    <tr>
      <th></th>
      <th>直板机</th>
      <th>折叠屏</th>
      <th>平板</th>
    </tr>
    <tr>
      <th scope='row'>日程表单页</th>
      <td valign='top'><img src='screenshots/calendar_phone_form.jpg' style='max-height:350px;object-fit:contain'></td>
      <td valign='top'><img src='screenshots/calendar_foldable_form.jpg' style='max-height:350px;object-fit:contain'></td>
      <td valign='top'><img src='screenshots/calendar_tablet_form.jpg' style='max-height:350px;object-fit:contain'></td>
    </tr>
    <tr>
      <th scope='row'>日程详情页</th>
      <td valign='top'><img src='screenshots/calendar_phone_detail.jpg' style='max-height:350px;object-fit:contain'></td>
      <td valign='top'><img src='screenshots/calendar_foldable_detail.jpg' style='max-height:350px;object-fit:contain'></td>
      <td valign='top'><img src='screenshots/calendar_tablet_detail.jpg' style='max-height:350px;object-fit:contain'></td>
    </tr>
  </table>
</div>

## 约束与限制

### 环境

- DevEco Studio版本：DevEco Studio 5.1.1 Release及以上
- HarmonyOS SDK版本：HarmonyOS 5.1.1 Release SDK及以上
- 设备类型：华为手机（包括双折叠和阔折叠）、华为平板
- 系统版本：HarmonyOS 5.1.1(19)及以上

### 权限

- 振动权限：ohos.permission.VIBRATE
- 日历读权限：ohos.permission.READ_CALENDAR
- 日历写权限：ohos.permission.WRITE_CALENDAR

### 注意事项

- 当前组件向系统日历同步日程时，重要日会以全天日程的形式同步至系统日历。

## 使用

1. 安装组件

   如果是在 DevEco Studio 使用插件集成组件，则无需安装组件，请忽略此步骤。

   如果是从生态市场下载组件，请参考以下步骤安装组件。

   a. 解压下载的组件包，将包中所有文件夹拷贝至您工程根目录的 XXX 目录下。

   b. 在项目根目录 build-profile.json5 添加 calendar_reminder 模块。

    ```
    // 在项目根目录 build-profile.json5 填写 calendar_reminder 路径。其中 XXX 为组件存放的目录名
    "modules": [
      {
        "name": "calendar_reminder",
        "srcPath": "./XXX/calendar_reminder"
      }
    ]
    ```

   c. 在项目根目录 oh-package.json5 中添加依赖。

    ```
    // XXX 为组件存放的目录名称
    {
      "dependencies": {
        "calendar_reminder": "file:./XXX/calendar_reminder"
      }
    }
    ```

2. 引入组件。

    ```
    import {
      CalendarReminder,
      EventInfoDTO,
      CalendarReminderFormMode,
      goToEventDetailPage,
      PermissionUtils,
      EventService
    } from 'calendar_reminder';
    ```

## API参考

### 子组件

无

### 接口

### goToEventDetailPage(navPathStack: NavPathStack, params: EventDetailPageParams): void

前往日程详情页。

**参数：**

| 参数名          | 类型                                                                                                                              | 是否必填  | 说明               |
|--------------|---------------------------------------------------------------------------------------------------------------------------------|-------|------------------|
| navPathStack | [NavPathStack](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/ts-basic-components-navigation#navpathstack10) | 是     | Navigation 导航控制器 |
| params       | [EventDetailPageParams](#EventDetailPageParams)                                                                                 | 是     | 日程详情页面路由参数       |

### CalendarReminder

#### constructor(uiContext: UIContext)

CalendarReminder 的构造函数。

**参数：**

| 参数名       | 类型                                                                                                            | 是否必填   | 说明        |
|-----------|---------------------------------------------------------------------------------------------------------------|--------|-----------|
| uiContext | [UIContext](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/arkts-apis-uicontext-uicontext) | 是      | 应用 UI 上下文 |

#### reset(): CalendarReminder

重置控制器内部状态，包括日程数据、日程类型以及表单模式。

**返回值**

| 类型                                    | 说明             |
|---------------------------------------|----------------|
| [CalendarReminder](#CalendarReminder) | 日程提醒控制器，用于链式调用 |

#### setFormMode(mode: CalendarReminderFormMode): CalendarReminder

设置表单模式。

**参数**

| 参数名  | 类型                                                    | 是否必填  | 说明                |
|------|-------------------------------------------------------|-------|-------------------|
| mode | [CalendarReminderFormMode](#CalendarReminderFormMode) | 是     | 表单模式，分为创建、编辑和预览模式 |

**返回值**

| 类型                                    | 说明             |
|---------------------------------------|----------------|
| [CalendarReminder](#CalendarReminder) | 日程提醒控制器，用于链式调用 |

#### setEventInfo(dto: EventInfoDTO): CalendarReminder

设置日程信息。

**参数**

| 参数名  | 类型                            | 是否必填  | 说明      |
|------|-------------------------------|-------|---------|
| dto  | [EventInfoDTO](#EventInfoDTO) | 是     | 日程信息DTO |

**返回值**

| 类型                                    | 说明             |
|---------------------------------------|----------------|
| [CalendarReminder](#CalendarReminder) | 日程提醒控制器，用于链式调用 |

#### onConfirm(callback: (dto: EventInfoDTO) => Promise\<void\> | void): CalendarReminder

监听表单确认事件。

**参数：**

| 参数名      | 类型                                                      | 是否必填  | 说明       |
|----------|---------------------------------------------------------|-------|----------|
| callback | (dto: [EventInfoDTO](#EventInfoDTO)) => Promise\<void\> | 是     | 表单确认回调函数 |

**返回值**

| 类型                                    | 说明             |
|---------------------------------------|----------------|
| [CalendarReminder](#CalendarReminder) | 日程提醒控制器，用于链式调用 |

#### onWillDismiss(callback: (reason: DismissReason) => void): CalendarReminder

监听交互式关闭事件。

**参数：**

| 参数名      | 类型                                                                                                                                                     | 是否必填  | 说明                                        |
|----------|--------------------------------------------------------------------------------------------------------------------------------------------------------|-------|-------------------------------------------|
| callback | (reason: [DismissReason](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/ts-universal-attributes-popup#dismissreason12枚举说明)) => void | 是     | 交互式关闭回调函数，其中 reason 为交互类型，回调注册后模态窗将不会自动关闭 |

**返回值**

| 类型                                    | 说明             |
|---------------------------------------|----------------|
| [CalendarReminder](#CalendarReminder) | 日程提醒控制器，用于链式调用 |

#### onWillSpringBackWhenDismiss(callback: (action: SpringBackAction) => void): CalendarReminder

监听模态窗关闭前回弹事件。

**参数：**

| 参数名      | 类型                                                                                                                                                                            | 是否必填  | 说明                           |
|----------|-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|-------|------------------------------|
| callback | callback: (action: [SpringBackAction](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/ts-universal-attributes-sheet-transition#springbackaction12)) => void | 是     | 模态窗回弹回调函数，其中 action 用于主动触发回弹 |

**返回值**

| 类型                                    | 说明             |
|---------------------------------------|----------------|
| [CalendarReminder](#CalendarReminder) | 日程提醒控制器，用于链式调用 |

#### open(): Promise\<boolean\>

打开日程提醒表单模态窗。

**返回值：**

| 类型                 | 说明                      |
|--------------------|-------------------------|
| Promise\<boolean\> | true: 打开成功, false: 打开失败 |

#### close(): Promise\<void\>

关闭日程提醒表单模态窗。

### EventService

#### constructor(context: common.Context)

EventService 的构造函数。

**参数：**

| 参数名     | 类型                                                                                                             | 是否必填  | 说明    |
|---------|----------------------------------------------------------------------------------------------------------------|-------|-------|
| context | [Context](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/js-apis-inner-application-context) | 是     | 上下文基类 |

#### addEvent(eventInfo: EventInfoDTO): Promise\<number\>

向系统日历添加日程。

**参数**

| 参数名       | 类型                            | 是否必填  | 说明      |
|-----------|-------------------------------|-------|---------|
| eventInfo | [EventInfoDTO](#EventInfoDTO) | 是     | 日程信息DTO |

**返回值**

| 类型                | 说明   |
|-------------------|------|
| Promise\<number\> | 日程id |

#### updateEvent(eventInfo: EventInfoDTO): Promise\<void\>

更新系统日历中的日程。

**参数**

| 参数名       | 类型                            | 是否必填  | 说明      |
|-----------|-------------------------------|-------|---------|
| eventInfo | [EventInfoDTO](#EventInfoDTO) | 是     | 日程信息DTO |

#### deleteEvent(id: number): Promise\<void\>

删除系统日历中的日程。

**参数**

| 参数名 | 类型     | 是否必填  | 说明   |
|-----|--------|-------|------|
| id  | number | 是     | 日程id |

#### getEvent(id: number): Promise\<Event \| null\>

从系统日历获取日程对象。

**参数**

| 参数名  | 类型     | 是否必填  | 说明   |
|------|--------|-------|------|
| id   | number | 是     | 日程id |

**返回值**

| 类型                                                                                                                          | 说明   |
|-----------------------------------------------------------------------------------------------------------------------------|------|
| Promise\<[Event](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/js-apis-calendarmanager#event) \| null\> | 日程对象 |

### PermissionUtils

#### requestCalendarPermissions(context: Context, allowSecondaryPrompt: boolean): Promise\<boolean\>

请求日历权限。

**参数：**

| 参数名                  | 类型                                                                                                             | 是否必填  | 说明              |
|----------------------|----------------------------------------------------------------------------------------------------------------|-------|-----------------|
| context              | [Context](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/js-apis-inner-application-context) | 是     | 上下文基类           |
| allowSecondaryPrompt | boolean                                                                                                        | 否     | 是否允许二次申请弹窗，默认允许 |

**返回值**

| 类型                 | 说明     |
|--------------------|--------|
| Promise\<boolean\> | 权限申请结果 |

#### verifyCalendarPermissionsSync(): boolean

同步验证日历权限。

**返回值**

| 类型      | 说明     |
|---------|--------|
| boolean | 权限验证结果 |

### EventInfoDTO

日程信息结构体。

| 字段名                 | 类型                                                                                                                         | 是否必填  | 说明                                                                                                                                       |
|---------------------|----------------------------------------------------------------------------------------------------------------------------|-------|------------------------------------------------------------------------------------------------------------------------------------------|
| eventId             | number                                                                                                                     | 否     | 日程id                                                                                                                                     |
| type                | [EventType](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/js-apis-calendarmanager#eventtype)           | 是     | 日程类型                                                                                                                                     |
| title               | string                                                                                                                     | 是     | 日程标题                                                                                                                                     |
| startTime           | number                                                                                                                     | 是     | 日程开始时间                                                                                                                                   |
| endTime             | number                                                                                                                     | 是     | 日程结束时间                                                                                                                                   |
| isAllDay            | boolean                                                                                                                    | 是     | 是否为全天日程                                                                                                                                  |
| isLunar             | boolean                                                                                                                    | 是     | 是否为农历日程                                                                                                                                  |
| reminderTime        | number[]                                                                                                                   | 是     | 日程提醒时间，单位为分钟。规则与[Event](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/js-apis-calendarmanager#event)中的reminderTime一致 |
| rule                | [RecurrenceRule](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/js-apis-calendarmanager#recurrencerule) | 否     | 日程重复规则                                                                                                                                   |
| ruleType            | [RecurrenceRuleType](#RecurrenceRuleType)                                                                                  | 否     | 日程重复规则类型                                                                                                                                 |
| description         | string                                                                                                                     | 否     | 日程描述                                                                                                                                     |

### EventDetailPageParams

日程详情页面路由参数。

| 字段名            | 类型                                                                                            | 是否必填  | 说明         |
|----------------|-----------------------------------------------------------------------------------------------|-------|------------|
| eventInfo      | [EventInfoDTO](#EventInfoDTO)                                                                 | 是     | 日程信息DTO    |
| onEventChanged | (dto: [EventInfoDTO](#EventInfoDTO), sync: Callback\<[EventInfoDTO](#EventInfoDTO)\>) => void | 否     | 日程更新事件回调函数 |
| onEventDeleted | (dto: [EventInfoDTO](#EventInfoDTO)) => void                                                  | 否     | 日程删除事件回调函数 |

### CalendarReminderFormMode

日程提醒表单模式枚举。

| 名称      | 说明   |
|---------|------|
| CREATE  | 创建模式 |
| EDIT    | 编辑模式 |
| PREVIEW | 预览模式 |

### RecurrenceRuleType

重复规则类型枚举。

| 名称           | 说明     |
|--------------|--------|
| DEFAULT      | 默认不重复  |
| DAILY        | 每天重复   |
| WEEKLY       | 每周重复   |
| MONTHLY      | 每月重复   |
| YEARLY       | 每年重复   |
| LUNAR_YEARLY | 农历每年重复 |

## 示例代码

```
import {
  CalendarReminder,
  EventInfoDTO,
  CalendarReminderFormMode,
  goToEventDetailPage,
  PermissionUtils,
  EventService
} from 'calendar_reminder';
import { common } from '@kit.AbilityKit';

@Entry
@ComponentV2
struct Index {

  private navPathStack: NavPathStack = new NavPathStack();

  private uiContext: UIContext = this.getUIContext();

  private abilityContext: common.UIAbilityContext = this.uiContext.getHostContext() as common.UIAbilityContext;

  private eventService: EventService = new EventService(this.abilityContext);

  private calendarReminder: CalendarReminder = new CalendarReminder(this.uiContext)
    .onConfirm((dto: EventInfoDTO) => {
      this.eventInfo = dto;
      this.saveOrUpdateEvent(dto);
      this.calendarReminder.close();
    });

  @Local
  private eventInfo: EventInfoDTO | undefined = undefined;

  public build(): void {
    Navigation(this.navPathStack) {
      Column({ space: 20 }) {
        Button('权限申请')
          .width(180)
          .onClick(async () => {
            if (await PermissionUtils.requestCalendarPermissions(this.abilityContext)) {
              this.showToast('权限申请成功');
            } else {
              this.showToast('权限申请失败');
            }
          })
        Button(Boolean(this.eventInfo) ? '编辑日程' : '添加日程')
          .width(180)
          .onClick(async () => {
            if (!PermissionUtils.verifyCalendarPermissionsSync()) {
              this.showToast('请先进行权限申请');
              return;
            }
            if (this.eventInfo) {
              this.calendarReminder
                .reset()
                .setFormMode(CalendarReminderFormMode.EDIT)
                .setEventInfo(this.eventInfo)
                .open();
            } else {
              this.calendarReminder.reset().open();
            }
          })
        Button('查看日程详情')
          .width(180)
          .enabled(Boolean(this.eventInfo))
          .onClick(() => {
            if (this.eventInfo) {
              goToEventDetailPage(this.navPathStack, {
                eventInfo: this.eventInfo,
                onEventChanged: (dto: EventInfoDTO, sync: Callback<EventInfoDTO>) => {
                  this.eventInfo = dto;
                  this.saveOrUpdateEvent(dto).then(() => sync(dto));
                },
                onEventDeleted: (dto: EventInfoDTO) => {
                  this.eventInfo = undefined;
                  this.deleteEvent(dto);
                  this.navPathStack.pop();
                }
              });
            }
          })
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Center)
    }
    .hideTitleBar(true)
    .mode(NavigationMode.Stack)
  }

  private async saveOrUpdateEvent(dto: EventInfoDTO): Promise<void> {
    try {
      if (dto.eventId && await this.eventService.getEvent(dto.eventId)) {
        await this.eventService.updateEvent(dto);
      } else {
        dto.eventId = await this.eventService.addEvent(dto);
      }
      this.showToast('保存成功');
    } catch (e) {
      this.showToast(e.message ?? 'unknown error');
    }
  }

  private async deleteEvent(dto: EventInfoDTO): Promise<void> {
    try {
      if (dto.eventId === undefined) {
        return;
      }
      this.eventService.deleteEvent(dto.eventId);
      this.showToast('删除成功');
    } catch (e) {
      this.showToast(e.message ?? 'unknown error');
    }
  }

  private showToast(msg: string): void {
    try {
      this.uiContext.getPromptAction().showToast({ message: msg });
    } catch (e) {
      console.error(e);
    }
  }
}
```
