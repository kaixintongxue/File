import { PackageView } from "../views/PackageView"

@Entry
@Component
struct PackagePage {
  @StorageProp('safeBottom') safeTop: number = 0 /*  安全区域,用于沉浸式 */
  build() {
    Column() {
      PackageView()
    }
    .height('100%')
    .width('100%')
    .padding({ bottom: this.safeTop })
  }
}