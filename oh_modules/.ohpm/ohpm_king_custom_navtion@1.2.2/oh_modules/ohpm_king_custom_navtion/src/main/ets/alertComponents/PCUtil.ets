import { PromptActionClass } from './PromptActionClass'
import { ComponentContent, window } from '@kit.ArkUI'
import { common } from '@kit.AbilityKit'

class MessageObj{
  public message : string = ''
  public promptAction : PromptActionClass = new PromptActionClass()
  public toastConfig : ToastConfig = {
    textColor:Color.White,
    textFontWeight:FontWeight.Regular,
    textFontSize:15,
    textFontStyle:FontStyle.Normal,
    bgColor:Color.Black,
    borderRadius:8,
    padding:16,
    backgroundTapDismissEnable:true,
    alertTime:2000,
    maskColor:undefined,
    alignment:DialogAlignment.Center,
    offset:undefined
  }
}

export class PCUtilTool {
  toastMessage(message:string,toastC?:ToastConfig){
    if ((typeof message === 'string' && message.length > 0) || message) {
      let uiContext :common.UIAbilityContext = getContext() as common.UIAbilityContext
      let win: window.Window = uiContext.windowStage.getMainWindowSync();
      let ctx = win.getUIContext()
      let promptAction = new PromptActionClass()
      let messageObj : MessageObj = new MessageObj()
      messageObj.message = message
      messageObj.promptAction = promptAction
      if (toastC) {
        messageObj.toastConfig.textColor = toastC.textColor?toastC.textColor:Color.White
        messageObj.toastConfig.textFontWeight = toastC.textFontWeight?toastC.textFontWeight:FontWeight.Regular
        messageObj.toastConfig.textFontSize = toastC.textFontSize?toastC.textFontSize:15
        messageObj.toastConfig.textFontStyle = toastC.textFontStyle?toastC.textFontStyle:FontStyle.Normal
        messageObj.toastConfig.bgColor = toastC.bgColor?toastC.bgColor:Color.Black
        messageObj.toastConfig.borderRadius = toastC.borderRadius?toastC.borderRadius:8
        messageObj.toastConfig.padding = toastC.padding?toastC.padding:16
        messageObj.toastConfig.backgroundTapDismissEnable = toastC.backgroundTapDismissEnable==undefined?true:toastC.backgroundTapDismissEnable
        messageObj.toastConfig.alertTime = toastC.alertTime?toastC.alertTime:2000
        messageObj.toastConfig.maskColor = toastC.maskColor?toastC.maskColor:undefined
        messageObj.toastConfig.alignment = toastC.alignment?toastC.alignment:DialogAlignment.Center
        messageObj.toastConfig.offset = toastC.offset?toastC.offset:undefined
      }
      let contentNode = new ComponentContent(ctx, wrapBuilder(ToastMessageView), messageObj)
      promptAction.setContext(ctx)
      promptAction.setOptions({
        autoCancel:messageObj.toastConfig.backgroundTapDismissEnable,
        alignment:messageObj.toastConfig.alignment,
        offset:messageObj.toastConfig.offset,
        maskColor:messageObj.toastConfig.maskColor
      })
      promptAction.setContentNode(contentNode)
      promptAction.openDialog()
      setTimeout(() => {
        promptAction.closeDialog()
      }, messageObj.toastConfig.alertTime)
    }
  }
}

const PCUtil = new PCUtilTool()
export default PCUtil as PCUtilTool

@Builder
function ToastMessageView(messageObj:MessageObj){
  Column(){
    Text(messageObj.message)
      .fontColor(messageObj.toastConfig.textColor)
      .fontWeight(messageObj.toastConfig.textFontWeight)
      .fontSize(messageObj.toastConfig.textFontSize)
      .fontStyle(messageObj.toastConfig.textFontStyle)
      .backgroundColor(messageObj.toastConfig.bgColor)
      .borderRadius(messageObj.toastConfig.borderRadius)
      .padding(messageObj.toastConfig.padding)
  }
  .padding({left:16,right:16})
  .backgroundColor(Color.Transparent)
  .width('100%')
}

export interface ToastConfig{
  textColor ?: ResourceColor
  textFontWeight ?: FontWeight
  textFontSize ?: number
  textFontStyle ?: FontStyle
  bgColor ?: ResourceColor
  borderRadius ?: number
  padding ?: Padding | Length | LocalizedPadding
  backgroundTapDismissEnable ?: boolean | undefined
  alertTime ?: number | undefined
  maskColor?: ResourceColor;
  alignment?:DialogAlignment
  offset?:Offset
}