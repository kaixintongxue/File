import { TitleComponent } from "../components/TitleComponent";
import { router } from "@kit.ArkUI";
import { photoInfo } from "../views/PhotoView";
import { ObjectUtil } from "@q/harmony-utils";
import { photoInfoData } from "../views/ManageMentView";

@Entry
@Component
struct PicturePreviewPage {
  @StorageProp('safeBottom') safeTop: number = 0 /*  安全区域,用于沉浸式 */
  @State image: ResourceStr = ''

  aboutToAppear(): void {
    const imageData = router.getParams() as photoInfoData
    if (ObjectUtil.isNull(imageData)) {
      return;
    }
    this.image = imageData.imgUrl
  }

  build() {
    Column() {
      TitleComponent({ title: '图片预览', subTitle: '' })
      Image(this.image)
        .width('100%')
        .height(300)
        .margin({ top: 150})

    }
    .height('100%')
    .width('100%')
    .backgroundColor(Color.White)
    .padding({ bottom: this.safeTop })
  }
}