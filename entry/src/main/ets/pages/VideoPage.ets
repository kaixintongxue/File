import { VideoView } from "../views/VideoView";

@Entry
@Component
struct VideoPage {
  @State message: string = 'Hello World';
  @StorageProp('safeBottom') safeTop: number = 0 /*  安全区域,用于沉浸式 */
  build() {
    Column() {
      VideoView()
    }
    .height('100%')
    .width('100%')
    .padding({ bottom: this.safeTop })
  }
}