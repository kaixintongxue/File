import { router } from '@kit.ArkUI';

interface LinearGradient {
  angle?: number | string;
  direction?: GradientDirection;
  colors: Array<[
    ResourceColor,
    number
  ]>;
  repeating?: boolean;
}

@Component
export struct ApplicationTitle {
/**
 * 本导航栏 由状态栏高度和导航区域组成  所以整体高度为：  tStateHeight + tHeight
 * 全屏模式的时候需要传  tStateHeight：系统状态栏高度（顶部安全区域高度）
 * tHeight 默认高度为50
 */
  /**
   * 导航顶部安全区域  默认0
   */
  @Prop tStateHeight : number = 0

  /**
   * 导航区域 默认 50
   */
  @Prop tHeight : number = 50

  /**
   * 导航栏背景颜色
   */
  @Prop tBgColor : string | ResourceColor = '#ffffff'

  @Prop bgColorGradient : LinearGradient

  /**
   * 导航底部横线是否显示
   */
  @Prop hiddenBottomLine : boolean = false

  /**
   * 导航底部横线的大小
   */
  @Prop bottomLineHeight : number = 0.5

  /**
   * 导航底部横线的颜色
   */
  @Prop bottomLineColor : string | ResourceColor = '#e5e5e5'

  /**
   * 是否隐藏返回按钮
   */
  @Prop @Watch('onWatchWidthChange') hiddeBackButton? : boolean = false

  /**
   * 返回图标
   */
  @Prop backButtonImage : PixelMap | ResourceStr | DrawableDescriptor = $r('app.media.appBack_img')
  /**
   * 返回事件的文字
   */
  @Prop backButtonStr : string | ResourceStr = ''

  /**
   * 返回事件的文字颜色
   */
  @Prop backButtonStrColor : ResourceColor = '#333333'

  /**
   * 返回按钮文字字体样式
   */
  @Prop backButtonFontWeight : number | FontWeight | string = FontWeight.Medium

  /**
   * 返回按钮字体大小
   */
  @Prop backButtonStrFontSize : number | string | Resource = 15

  /**
   * 返回按钮的padding 内边距，值针对设置图片按钮有效
   */
  @Prop backButtonPadding : Padding | Length | LocalizedPadding = 13

  /**
   * 导航栏返回事件
   */
  backAction?: ()=>void

  /**
   * 导航栏返回按钮的长度
   */
  @Prop @Watch('onWatchWidthChange') backButtonWidth : number = 44


  /**
   * 是否隐藏返回键旁边的按钮
   */
  @Prop @Watch('onWatchWidthChange') hiddenLightBackButton : boolean = true

  /**
   * 返回键旁边的按钮：左侧两个按钮一般用于web页面
   */
  @Prop @Watch('onWatchWidthChange') lightBackButtonWidth : number = 44

  /**
   * 返回键旁边的按钮：图标设置
   */
  @Prop lightBackButtonImage : PixelMap | ResourceStr | DrawableDescriptor = $r('sys.media.ohos_ic_public_close')

  /**
   * 返回键旁边的按钮:文字设置
   */
  @Prop lightBackButtonStr : string | ResourceStr = ''
  /**
   * 返回键旁边的按钮:文字颜色
   */
  @Prop lightBackButtonStrColor : ResourceColor = '#333333'

  /**
   * 返回键旁边的按钮:文字样式
   */
  @Prop lightBackButtonFontWeight : number | FontWeight | string = FontWeight.Medium

  /**
   * 返回键旁边的按钮:文字字体大小
   */
  @Prop lightBackButtonStrFontSize : number | string | Resource = 15

  /**
   * 返回键旁边的按钮:返回按钮的padding 内边距，值针对设置图片按钮有效
   */
  @Prop lightBackButtonPadding : Padding | Length | LocalizedPadding = 13

  /**
   * 返回键旁按钮事件
   */
  lightBackAction?: ()=>void


  /**
   * 标题栏
   * 标题文字
   */
  @Prop title : string = '';

  /**
   * 标题颜色
   */
  @Prop titleColor : string | ResourceColor = '#333333'

  /**
   * 标题背景颜色
   */
  @Prop titleBgColor : string | ResourceColor = Color.Transparent

  /**
   * 标题背景图片
   */
  @Prop titleBgImg : PixelMap | ResourceStr | DrawableDescriptor = ''


  /**
   * 标题背景图片填充方式 默认值：ImageFit.Auto
   */
  @Prop titleBgImgFit : ImageFit = ImageFit.Auto

  /**
   * 标题字体样式
   */
  @Prop titleFontWeight : number | FontWeight | string = FontWeight.Medium

  /**
   * 标题超出 省略模式
   */
  @Prop titleOverflow : TextOverflow = TextOverflow.None

  /**
   * 标题显示位置（居左，中，右）
   */
  @Prop @Watch('onWatchWidthChange') titleTextAlign : TextAlign = TextAlign.Center

  /**
   * 标题最大显示几行
   */
  @Prop titleMaxLines : number = 1

  /**
   * 设置标题内间距
   */
  @Prop titlePadding : Padding | Length | LocalizedPadding = { left:12 , right:12 }

  /**
   * 标题字体大小
   */
  @Prop titleFontSize : number | string | Resource = 16

  /**
   * 标题位置，可不设置，根据titleTextAlign已经计算过
   */
  @Prop titleMargin: Margin | Length | LocalizedMargin = {left:0,right:0}

  @BuilderParam
  centerCustomView : ()=>void

  @Prop centerCustomViewPadding : Padding | Length | LocalizedPadding = { left:12 , right:12 }

  /**
   * 右侧第一个按钮
   * 右侧第一个按钮长度设置 默认0
   */
  @Prop @Watch('onWatchWidthChange') rightFirstButtonWidth :  number = 0

  /**
   * 右侧第一个按钮标题设置
   */
  @Prop rightFirstButtonStr :  string | ResourceStr = ''
  /**
   * 右侧第一个按钮图片设置
   */
  @Prop rightFirstButtonFontWeight : number | FontWeight | string = FontWeight.Medium

  @Prop rightFirstButtonFontSize : number | string | Resource = 16

  @Prop rightFirstButtonFontColor : string | ResourceColor = '#333333'

  @Prop rightFirstButtonImage : PixelMap | ResourceStr | DrawableDescriptor = ''

  @Prop rightFirstButtonPadding : Padding | Length | LocalizedPadding = 0

  rightFirstAction?: ()=>void

  /**
   * 右侧第二个按钮
   * 右侧第二个按钮长度设置 默认0
   */
  @Prop @Watch('onWatchWidthChange') rightSecondButtonWidth :  number = 0

  @Prop rightSecondButtonStr :  string | ResourceStr = ''

  @Prop rightSecondButtonFontWeight : number | FontWeight | string = FontWeight.Medium

  @Prop rightSecondButtonFontSize : number | string | Resource = 16

  @Prop rightSecondButtonFontColor : string | ResourceColor = '#333333'

  @Prop rightSecondButtonImage : PixelMap | ResourceStr | DrawableDescriptor = ''

  @Prop rightSecondButtonPadding : Padding | Length | LocalizedPadding = 0

  rightSecondAction?: ()=>void


  /**
   * 底部进度条
   */
  @Prop hiddenProgressLine : boolean = true

  /**
   * 进度条前景颜色
   */
  @Prop progressLineColor : string | ResourceColor = $r('sys.color.ohos_id_color_badge_red')

  /**
   * 进度条背景颜色
   */
  @Prop progressBackgroundColor : string | ResourceColor = $r('sys.color.gray_03')

  /**
   * 进度条高度
   */
  @Prop progressLineHeight :  number = 3

  /**
   * 进度 ：取值【0,100】
   */
  @Prop progress : number = 0

  /**
   * 进度条圆角设置
   */
  @Prop progressBorderRadius :  number = 0

  aboutToAppear(): void {
    this.onWatchWidthChange()
  }
  onWatchWidthChange() {
    let left : number =  0
    let right : number = 0
    left = this.hiddeBackButton?0:this.backButtonWidth + (this.hiddenLightBackButton?0:this.lightBackButtonWidth)
    right = this.rightFirstButtonWidth + this.rightSecondButtonWidth
    if (this.titleTextAlign==TextAlign.Center) {
      let space : number = left >= right ? left : right
      this.titleMargin = {left:space,right:space}
    }else {
      this.titleMargin = {left:left,right:right}
    }
  }


  @Builder LightBackBuilder(){
    if (this.lightBackButtonStr){
      Text(this.lightBackButtonStr)
        .width(this.lightBackButtonWidth)
        .height(this.tHeight)
        .fontColor(this.lightBackButtonStrColor)
        .fontSize(this.lightBackButtonStrFontSize)
        .fontWeight(this.lightBackButtonFontWeight)
        .visibility(this.hiddenLightBackButton?Visibility.Hidden:Visibility.Visible)
        .onClick(()=>{
          if (this.lightBackAction) {
            this.lightBackAction()
          }
        })
    } else {
      Image(this.lightBackButtonImage)
        .width(this.lightBackButtonWidth).aspectRatio(1)
        .padding(this.lightBackButtonPadding)
        .onClick(()=>{
          if (this.lightBackAction) {
            this.lightBackAction()
          }
        })
    }
  }

  @Builder BackBuilder(){
    if (this.backButtonStr){
      Text(this.backButtonStr)
        .width(this.backButtonWidth)
        .height(this.tHeight)
        .fontColor(this.backButtonStrColor)
        .fontSize(this.backButtonStrFontSize)
        .fontWeight(this.backButtonFontWeight)
        .visibility(this.hiddeBackButton?Visibility.Hidden:Visibility.Visible)
        .padding(this.backButtonPadding)
        .onClick(()=>{
          if (this.backAction) {
            this.backAction()
          } else {
            router.back()
          }
        })
    } else {
      Image(this.backButtonImage)
        .width(this.backButtonWidth)
        .height(this.tHeight)
        .objectFit(ImageFit.Auto)
        .padding(this.backButtonPadding)
        .onClick(()=>{
          if (this.backAction) {
            this.backAction()
          } else {
            router.back()
          }
        })
    }
  }

  build() {
    Stack(){
      Image(this.titleBgImg)
        .objectFit(this.titleBgImgFit)
        .width('100%')
        .height('100%')
      Column(){
        Row(){
          RelativeContainer(){
            Row(){
              if (!this.hiddeBackButton){
                this.BackBuilder()
              }
            }
            .id('leftButton')
            .width(this.hiddeBackButton?0:this.backButtonWidth)
            .height(this.tHeight)
            .alignRules({
              left:{anchor:'__container__',align:HorizontalAlign.Start},
              center:{anchor:'__container__',align:VerticalAlign.Center},
            })


            Row(){
              if (!this.hiddenLightBackButton){
                this.LightBackBuilder()
              }
            }
            .id('lightLeftButton')
            .width(this.hiddenLightBackButton?0:this.lightBackButtonWidth)
            .height(this.tHeight)
            .alignRules({
              left:{anchor:'leftButton',align:HorizontalAlign.End},
              center:{anchor:'__container__',align:VerticalAlign.Center},
            })

            Row(){
              if (this.rightFirstButtonStr) {
                Text(this.rightFirstButtonStr)
                  .width(this.rightFirstButtonWidth)
                  .height(this.tHeight)
                  .fontColor(this.rightFirstButtonFontColor)
                  .textAlign(TextAlign.Center)
                  .fontWeight(this.rightFirstButtonFontWeight)
                  .fontSize(this.rightFirstButtonFontSize)
                  .padding(this.rightFirstButtonPadding)
              }

              if (this.rightFirstButtonImage) {
                Image(this.rightFirstButtonImage)
                  .width(this.rightFirstButtonWidth)
                  .height(this.tHeight)
                  .objectFit(ImageFit.Auto)
                  .padding(this.rightFirstButtonPadding)
              }
            }
            .width(this.rightFirstButtonWidth)
            .visibility(this.rightFirstButtonWidth==0?Visibility.Hidden:Visibility.Visible)
            .height(this.tHeight)
            .id('rightFirstButton')
            .alignRules({
              right:{anchor:'__container__',align:HorizontalAlign.End},
              center:{anchor:'__container__',align:VerticalAlign.Center},
            })
            .onClick(()=>{
              if (this.rightFirstAction) {
                this.rightFirstAction()
              }
            })


            Row(){
              if (this.rightSecondButtonStr) {
                Text(this.rightSecondButtonStr)
                  .width(this.rightSecondButtonWidth)
                  .height(this.tHeight)
                  .fontColor(this.rightSecondButtonFontColor)
                  .fontSize(this.rightSecondButtonFontSize)
                  .fontWeight(this.rightSecondButtonFontWeight)
                  .textAlign(TextAlign.Center)
                  .padding(this.rightSecondButtonPadding)
              }
              if (this.rightSecondButtonImage) {
                Image(this.rightSecondButtonImage)
                  .width(this.rightSecondButtonWidth)
                  .height(this.tHeight)
                  .objectFit(ImageFit.Auto)
                  .padding(this.rightSecondButtonPadding)
              }

            }
            .width(this.rightSecondButtonWidth)
            .visibility(this.rightSecondButtonWidth==0?Visibility.Hidden:Visibility.Visible)
            .height(this.tHeight)
            .id('rightSecondButton')
            .alignRules({
              right:{anchor:'rightFirstButton',align:HorizontalAlign.Start},
              center:{anchor:'__container__',align:VerticalAlign.Center},
            })
            .onClick(()=>{
              if (this.rightSecondAction) {
                this.rightSecondAction()
              }
            })

            if (this.centerCustomView){
              Row(){
                this.centerCustomView()
              }
              .padding(this.centerCustomViewPadding)
              .height(this.tHeight)
              .alignRules({
                left:{anchor:'__container__',align:HorizontalAlign.Start},
                right:{anchor:'__container__',align:HorizontalAlign.End}
              }).margin(this.titleMargin)
            }else {
              Text(this.title)
                .maxLines(this.titleMaxLines)
                .textOverflow({overflow:this.titleOverflow})
                .textAlign(this.titleTextAlign)
                .height(this.tHeight)
                .backgroundColor(this.titleBgColor)
                .padding(this.titlePadding)
                .fontWeight(FontWeight.Medium)
                .fontSize(this.titleFontSize)
                .fontColor(this.titleColor)
                .alignRules({
                  left:{anchor:'__container__',align:HorizontalAlign.Start},
                  right:{anchor:'__container__',align:HorizontalAlign.End}
                }).margin(this.titleMargin)
            }
          }
        }
        .margin({top:this.tStateHeight})
        .width('100%')
        .height(this.tHeight)
        if (this.bottomLineHeight!=0 && !this.hiddenBottomLine){
          Divider().strokeWidth(this.bottomLineHeight).color(this.bottomLineColor).width('100%').margin({top:-this.bottomLineHeight})
        }
        if (!this.hiddenProgressLine&&this.progressLineHeight!=0){
          Progress({value:0,style:ProgressStyle.Linear})
            .height(this.progressLineHeight)
            .width('100%')
            .color(this.progressLineColor)
            .backgroundColor(this.progressBackgroundColor)
            .borderRadius(this.progressBorderRadius)
            .margin({top:-this.progressLineHeight})
            .value(this.progress==100?0:this.progress)
            .visibility(this.progress==100?Visibility.Hidden:Visibility.Visible)
        }
      }
      .linearGradient(this.bgColorGradient)
      .backgroundColor(this.titleBgImg?Color.Transparent:this.tBgColor)
      .height(this.tStateHeight+this.tHeight)
      .width('100%')
    }
    .height(this.tStateHeight+this.tHeight)
    .width('100%')
  }
}
