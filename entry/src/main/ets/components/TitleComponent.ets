import { RouterUtils } from "../utils/RouterUtils"

@Component
export struct TitleComponent {
  @Prop title: string
  @Prop subTitle?: string

  build() {
    Column() {
      Row() {
        Image($r('app.media.back'))
          .margin({ left: 15 })
          .width(20)
          .onClick(() => {
            RouterUtils.routerBack()
          })
        Text(this.title)
          .fontSize(19)
          .fontWeight(500)
        Text(this.subTitle).margin({ right: 15 })
      }
      .margin({ top: 45 })
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)
    }
    .backgroundColor(Color.White)
    .height(100)
    .width('100%')
  }
}