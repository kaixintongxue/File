import { ArrayUtil, PreferencesUtil } from "@q/harmony-utils";
import { PreferenceFlag } from "../utils/PreferenceCount";
import { PhotoView } from "../views/PhotoView"

@Entry
@Component
struct PhotoPage {
  @StorageProp('safeBottom') safeTop: number = 0 /*  安全区域,用于沉浸式 */
  @State imgList: string[] = [];

  build() {
    Column() {
      PhotoView()
    }
    .height('100%')
    .width('100%')
    .padding({ bottom: this.safeTop })
  }
}