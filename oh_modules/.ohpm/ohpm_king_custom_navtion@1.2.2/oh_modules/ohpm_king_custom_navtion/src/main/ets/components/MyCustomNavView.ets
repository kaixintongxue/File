import { router } from '@kit.ArkUI';

@Component
export struct AppCustomTitleView{

  //该组件将导航栏分为两个区域
  // 1.设备顶部安全区域  topStateHeight 默认高度0
  // 2.标题区域（需要展示标题的部分） titleViewHeight  默认高度50

  /**
   * 是否是全屏模式 默认为false ,  false:从设备顶部安全区域以下开始布局 true:从设备顶部开始布局
   * 为true的时候一定要传  topStateHeight 的高度，
   */
  @Prop isFullScreen : boolean = false

  /**
   *  默认为值为0，如果设置为全屏模式 需要将顶部安全区域（状态栏）高度传入，
   */
  @Prop topStateHeight : number = 0

  /**
   * 内容区域的高度 ： 默认50
   */
  @Prop titleViewHeight : number = 50

  /**
   * 导航栏背景颜色
   */
  @Prop navBgColor : ResourceColor = '#ffffff'

  /**
   * 标题颜色
   */
  @Prop titleColor : ResourceColor = '#333333'

  /**
   * 标题字体样式
   */
  @Prop titleFontWeight : number | FontWeight | string = FontWeight.Medium

  /**
   * 标题字体大小
   */
  @Prop titleFontSize : number | string | Resource

  /**
   * 返回按钮图片
   */
  @Prop backButtonImage : PixelMap | ResourceStr | DrawableDescriptor = $r('app.media.appBack_img')

  /**
   * 返回按钮文字设置
   */
  @Prop backButtonStr : string | ResourceStr

  /**
   * 返回按钮字体颜色
   */
  @Prop backButtonStrColor : ResourceColor = '#333333'

  /**
   * 返回按钮文字字体样式
   */
  @Prop backButtonFontWeight : number | FontWeight | string = FontWeight.Medium

  /**
   * 返回按钮字体大小
   */
  @Prop backButtonStrFontSize : number | string | Resource


  /**
   * 自定义返回按钮,  后续支持，该版本暂时不支持
   */
  @BuilderParam
  customBackButton : CustomBuilder

  /**
   * 是否隐藏返回键
   */
  @Prop hideBackButton? : boolean = false

  /**
   * 可以自定义返回事件，默认返回上一页
   */
  backAction? : ()=>void

  /**
   * //默认标题
   */
  @Prop title? : string = 'Harmony OS导航栏';

  /**
   * 右侧第一个按钮
   * rightFirstButtonImgSrc  图标按钮
   * rightFirstButtonStr 文字按钮
   * 二者配置二选一
   */
  @Prop rightFirstButtonImgSrc : PixelMap | ResourceStr | DrawableDescriptor

  @Prop rightFirstButtonStr : string | ResourceStr

  /**
   * 右侧第一个按钮的点击事件
   */
  rightFirstButtonAction? : ()=>void

  /**
   * 右侧第二个按钮
   * rightSecondButtonImgSrc  图标按钮
   * rightSecondButtonStr 文字按钮
   * 二者配置二选一
   */
  @Prop rightSecondButtonImgSrc : PixelMap | ResourceStr | DrawableDescriptor
  @Prop rightSecondButtonStr : string | ResourceStr

  /**
   * 右侧第二个按钮的点击事件
   */
  rightSecondButtonAction? : ()=>void

  /**
   *  是否隐藏底部横线
   */
  @Prop hiddenBottomLine : boolean = true

  /**
   *   lineColor 底部线条颜色
   */
  @Prop lineColor? : string | ResourceColor = '#e5e5e5'

  build() {
    Column(){
      Row(){

      }
      .width('100%')
      .height(this.topStateHeight)
      Row(){
        if (this.backButtonStr){
          Text(this.backButtonStr)
            .width(this.hideBackButton?0:44)
            .height('100%')
            .fontColor(this.backButtonStrColor)
            .fontSize(this.backButtonStrFontSize)
            .fontWeight(this.backButtonFontWeight)
            .visibility(this.hideBackButton?Visibility.Hidden:Visibility.Visible)
            .onClick(()=>{
              if (this.backAction) {
                this.backAction()
              } else {
                router.back()
              }
            })
        }else {
          Image(this.backButtonImage)
            .width(this.hideBackButton?0:44)
            .height(44)
            .padding(13)
            .visibility(this.hideBackButton?Visibility.Hidden:Visibility.Visible)
            .onClick(()=>{
              if (this.backAction) {
                this.backAction()
              } else {
                router.back()
              }
            })
        }

        Text(this.title)
          .height(44)
          .fontWeight(FontWeight.Medium)
          .fontSize(18)
          .fontColor(this.titleColor)

        Blank()

        if (this.rightSecondButtonStr){
          Text(this.rightSecondButtonStr)
            .fontColor('#333333')
            .height(44)
            .onClick(()=>{
              if (this.rightSecondButtonAction) {
                this.rightSecondButtonAction()
              }
            })
        }else {
          if (this.rightSecondButtonImgSrc){
            Image(this.rightSecondButtonImgSrc)
              .width(44)
              .height(44)
              .padding(13)
              .onClick(()=>{
                if (this.rightSecondButtonAction) {
                  this.rightSecondButtonAction()
                }
              })
          }
        }
        Blank().width('12')
        if (this.rightFirstButtonStr){
          Text(this.rightFirstButtonStr)
            .height(44)
            .onClick(()=>{
              if (this.rightFirstButtonAction) {
                this.rightFirstButtonAction()
              }
            })
            .margin({right:12})
        }else {
          if (this.rightFirstButtonImgSrc) {
            Image(this.rightFirstButtonImgSrc)
              .width(44)
              .height(44)
              .padding(13)
              .onClick(()=>{
                if (this.rightFirstButtonAction) {
                  this.rightFirstButtonAction()
                }
              })
          }
        }
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)
      .height(this.titleViewHeight)
      if (!this.hiddenBottomLine){
        Divider().strokeWidth(0.5).color(this.lineColor).width('100%').margin({top:-0.5})
      }
    }
    .backgroundColor(this.navBgColor)
    .width('100%')
    .height(this.topStateHeight+this.titleViewHeight)
  }
}

@Component
struct MyCustomNavView {
  /**
   * 已废弃，不在维护
   */
  //该组件将导航栏分为两个区域
  // 1.设备顶部安全区域
  // 2.标题区域（需要展示标题的部分）

  /**
   * 是否是全屏模式 默认为false ,  false:从设备顶部安全区域以下开始布局 true:从设备顶部开始布局
   */
  @Prop isFullScreen : boolean = false

  /**
   *  默认为值为0，如果设置为全屏模式 需要将顶部安全区域（状态栏）高度传入，
   */
  @Prop topStateHeight : number = 0

  @Prop navHeight : number = 0

  /**
   * 是否隐藏返回键
   */
  hideBackButton? : boolean = false

  /**
   * 可以自定义返回事件，默认返回上一页
   */
  backAction? : ()=>void

  /**
   * //默认标题
   */
  @Prop title? : string = '我是标题';

  /**
   * 右侧第一个按钮
   * rightFirstButtonImgSrc  图标按钮
   * rightFirstButtonStr 文字按钮
   * 二者配置二选一
   */
  @Prop rightFirstButtonImgSrc? : Resource
  @Prop rightFirstButtonStr? : string

  /**
   * 右侧第一个按钮的点击事件
   */
  rightFirstButtonAction? : ()=>void

  /**
   * 右侧第二个按钮
   * rightSecondButtonImgSrc  图标按钮
   * rightSecondButtonStr 文字按钮
   * 二者配置二选一
   */
  @Prop rightSecondButtonImgSrc ? : Resource
  @Prop rightSecondButtonStr ? : string

  /**
   * 右侧第二个按钮的点击事件
   */
  rightSecondButtonAction? : ()=>void

  /**
   *  导航栏背景颜色
   */
  @Prop navBackgroundColor? : string | ResourceColor

  /**
   *  是否隐藏底部横线
   */
  @Prop hiddenBottomLine? : boolean = true

  /**
   *   lineColor 底部线条颜色
   */
  @Prop lineColor? : string | ResourceColor = '#e5e5e5'


  build() {
    Column(){
      Row(){
        Image($r('app.media.appBack_img'))
          .width(this.hideBackButton?0:44)
          .height(44)
          .padding(13)
          .visibility(this.hideBackButton?Visibility.Hidden:Visibility.Visible)
          .onClick(()=>{
            if (this.backAction) {
              this.backAction()
            } else {
              router.back()
            }
          })
        Text(this.title)
          .fontWeight(FontWeight.Medium)
          .fontSize(18)
        Blank()

        if (this.rightSecondButtonStr){
          Text(this.rightSecondButtonStr)
            .fontColor('#333333')
            .height(44)
            .onClick(()=>{
              if (this.rightSecondButtonAction) {
                this.rightSecondButtonAction()
              }
            })
        }else {
          if (this.rightSecondButtonImgSrc){
            Image(this.rightSecondButtonImgSrc)
              .width(44)
              .height(44)
              .padding(13)
              .onClick(()=>{
                if (this.rightSecondButtonAction) {
                  this.rightSecondButtonAction()
                }
              })
          }
        }
        Blank().width('12')
        if (this.rightFirstButtonStr){
          Text(this.rightFirstButtonStr)
            .height(44)
            .onClick(()=>{
              if (this.rightFirstButtonAction) {
                this.rightFirstButtonAction()
              }
            })
            .margin({right:12})
        }else {
          if (this.rightFirstButtonImgSrc) {
            Image(this.rightFirstButtonImgSrc)
              .width(44)
              .height(44)
              .padding(13)
              .onClick(()=>{
                if (this.rightFirstButtonAction) {
                  this.rightFirstButtonAction()
                }
              })
          }
        }
      }
      .width('100%')
      .height(44)
      .margin({top:this.navHeight-44})
      if (!this.hiddenBottomLine){
        Divider().strokeWidth(0.5).color(this.lineColor).width('100%').margin({top:-0.5})
      }
    }
    .backgroundColor(this.navBackgroundColor?this.navBackgroundColor:'#ffffff')
    .width('100%')
    .height(this.navHeight)
  }
}

