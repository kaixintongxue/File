import { PromptActionClass } from './PromptActionClass'
import { ComponentContent, window } from '@kit.ArkUI'
import { common } from '@kit.AbilityKit'

export interface AlertMessageParams{
  title:string, //标题
  titleColor?:ResourceColor, //标题
  titleFontSize?:number | string | Resource, //标题字号
  titleFontWeight?:number | FontWeight | string, //标题字样
  content:string, //内容
  contentColor?:ResourceColor, //内容颜色
  contentFontSize?:number | string | Resource,//内容字号
  contentFontWeight?:number | FontWeight | string, //内容字样
  leftButtonTitle?:string, //左边按钮标题
  leftButtonTitleColor?:ResourceColor, //左边按钮标题颜色
  rightButtonTitle?:string, //右边按钮标题
  rightButtonTitleColor?:ResourceColor, //右边按钮标题颜色
  rightButtonBGColor?:ResourceColor, //右边按钮背景颜色
  promptAction?:PromptActionClass
  alertStyle?:number, //1 一个按钮，2 两个按钮
  cancelButtonAction?: (alertId:number)=>void,
  okButtonAction?: (alertId:number)=>void
  alertId?:number
}

export interface AlertCustomParams{
  offset?:Offset
  maskColor?: ResourceColor;
  alignment?:DialogAlignment
  backgroundDismissEnable?:boolean
  promptAction?:PromptActionClass
  /**
   * 页面入参
   */
  customPar?:Map<string,string>
  /**
   * type 回调类型
   * obj  回调对象
   * @param type
   * @param obj
   */
  callBack?:(type:number,obj:object)=>void
}

export class PCUtilAlertTool {
  alertMessage(contentObj:AlertMessageParams,promptAction?:PromptActionClass,contentNode?:ComponentContent<object>){
    if (!promptAction) {
      promptAction = new PromptActionClass()
    }
    let uiContext :common.UIAbilityContext = getContext() as common.UIAbilityContext
    let win: window.Window = uiContext.windowStage.getMainWindowSync();
    let ctx = win.getUIContext()
    let messageObj : AlertMessageParams = {
      title:contentObj.title?contentObj.title:'温馨提示',
      titleColor:contentObj.titleColor?contentObj.titleColor:'#121212',
      titleFontSize:contentObj.titleFontSize?contentObj.titleFontSize:16,
      titleFontWeight:contentObj.titleFontWeight?contentObj.titleFontWeight:FontWeight.Regular,
      content:contentObj.content?contentObj.content:'我是内容',
      contentColor:contentObj.contentColor?contentObj.contentColor:'#121212',
      contentFontSize:contentObj.contentFontSize?contentObj.contentFontSize:14,
      contentFontWeight:contentObj.contentFontWeight?contentObj.contentFontWeight:FontWeight.Regular,
      leftButtonTitle:contentObj.leftButtonTitle?contentObj.leftButtonTitle:'取消',
      leftButtonTitleColor:contentObj.leftButtonTitleColor?contentObj.leftButtonTitleColor:Color.White,
      rightButtonTitle:contentObj.rightButtonTitle?contentObj.rightButtonTitle:'确定',
      rightButtonBGColor:contentObj.rightButtonBGColor?contentObj.rightButtonBGColor:Color.Blue,
      rightButtonTitleColor:contentObj.rightButtonTitleColor?contentObj.rightButtonTitleColor:Color.White,
      promptAction:promptAction,
      alertStyle:contentObj.alertStyle?contentObj.alertStyle:0,
      cancelButtonAction:contentObj.cancelButtonAction,
      okButtonAction:contentObj.okButtonAction,
      alertId:contentObj.alertId
    }
    if (!contentNode) {
      contentNode = new ComponentContent(ctx, wrapBuilder(buildText), messageObj)
    }
    promptAction.setContext(ctx)
    promptAction.setOptions({
      alignment: DialogAlignment.Center,
      offset: { dx: 0, dy: 0 },
      autoCancel: false
    })
    promptAction.setContentNode(contentNode)
    promptAction.openDialog()
  }

  alertCustomView(customBuilder:WrappedBuilder<[AlertCustomParams]>,contentObj?:AlertCustomParams) {
    let promptAction : PromptActionClass = new PromptActionClass()
    let uiContext :common.UIAbilityContext = getContext() as common.UIAbilityContext
    let win: window.Window = uiContext.windowStage.getMainWindowSync();
    let ctx = win.getUIContext()
    let newMessageObj : AlertCustomParams = {
      backgroundDismissEnable:contentObj?.backgroundDismissEnable?contentObj.backgroundDismissEnable:false,
      promptAction:promptAction,
      customPar:contentObj?.customPar?contentObj.customPar:undefined,
      callBack:contentObj?.callBack?contentObj.callBack:undefined,
      alignment:contentObj?.alignment?contentObj.alignment:DialogAlignment.Center,
      maskColor:contentObj?.maskColor?contentObj.maskColor:undefined,
      offset:contentObj?.offset?contentObj.offset:undefined
    }
    let contentNode : ComponentContent<object> = new ComponentContent(ctx, customBuilder,newMessageObj)
    promptAction.setContext(ctx)
    promptAction.setOptions({
      alignment: newMessageObj.alignment,
      offset: newMessageObj.offset,
      autoCancel: newMessageObj.backgroundDismissEnable,
      maskColor:newMessageObj.maskColor
    })
    promptAction.setContentNode(contentNode)
    promptAction.openDialog()
  }
}

const PCAlertUtil = new PCUtilAlertTool()

export default PCAlertUtil as PCUtilAlertTool

@Builder
export function buildText(params: AlertMessageParams) {
  if (params.alertStyle == 0||params.alertStyle == 1) {
    buildText1(params)
  }else if(params.alertStyle==2){
    buildText2(params)
  }
}

/**
 * 一个按钮的弹窗
 * @param params
 */
@Builder
function buildText1(params: AlertMessageParams) {
  Column({space:16}) {

    Text(params.title)
      .height('22')
      .fontSize(params.titleFontSize)
      .fontWeight(params.titleFontWeight)
      .fontColor(params.titleColor)

    Text(params.content)
      .fontSize(params.contentFontSize)
      .fontWeight(params.contentFontWeight)
      .fontColor(params.contentColor)
      .lineHeight('20')
      .textAlign(TextAlign.Center)

    Button('确定')
      .margin({ top: 8 })
      .width('100%')
      .height('40')
      .backgroundColor(params.rightButtonBGColor)
      .fontColor(params.rightButtonTitleColor)
      .onClick(() => {
        params.promptAction?.closeDialog()
        if (params.cancelButtonAction) {
          params.cancelButtonAction(0)
        }
      })
  }
  .margin({left:65,right:65})
  .padding(16)
  .borderRadius(16)
  .backgroundColor('#FFF0F0F0')
}

/**
 * 两个按钮的弹窗
 * @param params
 */
@Builder
function buildText2(params: AlertMessageParams) {
  Column({space:16}) {

    Text(params.title)
      .height('22')
      .fontSize(params.titleFontSize)
      .fontWeight(params.titleFontWeight)
      .fontColor(params.titleColor)

    Text(params.content)
      .fontSize(params.contentFontSize)
      .fontWeight(params.contentFontWeight)
      .fontColor(params.contentColor)
      .lineHeight('20')
      .textAlign(TextAlign.Center)

    Row() { // 子组件多行布局
      Row() {
        Button(params.leftButtonTitle?params.leftButtonTitle:'取消')
          .height('40')
          .width('100%')
          .fontSize(14)
          .backgroundColor(params.leftButtonTitleColor)
          .fontColor('#999999')
          .borderWidth(0.5)
          .borderColor('#CCCCCC')
          .onClick(() => {
            params.promptAction?.closeDialog()
            if (params.cancelButtonAction) {
              params.cancelButtonAction(0)
            }
          })
      }
      .padding({ right: 4 })
      .width('50%')

      Row() {
        Button(params.rightButtonTitle?params.rightButtonTitle:'确定')
          .height('40')
          .width('100%')
          .fontSize(14)
          .backgroundColor(params.rightButtonBGColor)
          .fontColor(params.rightButtonTitleColor)
          .onClick(() => {
            params.promptAction?.closeDialog()
            if (params.okButtonAction) {
              params.okButtonAction(0)
            }
          })
      }.width('50%')
      .padding({ left: 4 })

    }
    .justifyContent(FlexAlign.SpaceBetween)
    .height('40')
    .width('100%')
    .margin({ top: 8 })
  }
  .margin({left:65,right:65})
  .padding(16)
  .borderRadius(16)
  .backgroundColor('#FFF0F0F0')
}
