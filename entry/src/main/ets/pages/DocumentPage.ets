import { DocumentView } from "../views/DocumentView"

@Entry
@Component
struct DocumentPage {
  @StorageProp('safeBottom') safeTop: number = 0 /*  安全区域,用于沉浸式 */

  build() {
    Column() {
      DocumentView()
    }
    .height('100%')
    .width('100%')
    .padding({ bottom: this.safeTop })
  }
}