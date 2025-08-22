import { RouterUtils } from "../utils/RouterUtils";

@Entry
@Component
struct AdvertisingPage {
  @State message: string = 'Hello World';
  @State timeIndex: number = -1
  @State timeCount: number = 5

  aboutToAppear(): void {
    this.timeIndex = setInterval(() => {
      if (this.timeCount === 0) {
        RouterUtils.routerReplace('Index')
        clearInterval(this.timeIndex)
      } else {
        this.timeCount--
      }
    }, 1000)
  }

  aboutToDisappear(): void {
    clearInterval(this.timeIndex)
  }

  build() {
    Stack() {
      Image($r('app.media.image'))
        .width('100%')
        .height('100%')
        .objectFit(ImageFit.Cover)
      Row() {
            Text(`跳过 ${this.timeCount}s`)
          .textAlign(TextAlign.Center)
          .fontColor(Color.Orange)
          .fontWeight(700)
          .fontSize(12)
      }
      .margin({ top: 40, right: 45 })
      .width(60)
      .height(25)
      .backgroundColor('#80f8fbff')
      .justifyContent(FlexAlign.Center)
      .borderRadius(12)
      .alignItems(VerticalAlign.Center)
      .onClick(() => {
        RouterUtils.routerReplace('Index')
        clearInterval(this.timeIndex)
      })
    }
    .alignContent(Alignment.TopEnd)
    .height('100%')
    .width('100%')
  }
}