import { AudioView } from "../views/AudioView"

@Entry
@Component
struct AudioPage {
  @StorageProp('safeBottom') safeTop: number = 0 /*  安全区域,用于沉浸式 */

  build() {
    Column() {
      AudioView()
    }
    .height('100%')
    .width('100%')
    .padding({ bottom: this.safeTop })
  }
}