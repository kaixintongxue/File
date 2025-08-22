import { RouterUtils } from "../utils/RouterUtils"

@Entry
@Component
struct InitializationPage {
  @StorageProp('safeBottom') safeTop: number = 0 /*  安全区域,用于沉浸式 */

  build() {
    Row() {
      Button('跳转文件管理')
        .onClick(()=>{
          RouterUtils.routerPush('AdvertisingPage')
        })
    }
    .height('100%')
    .width('100%')
    .padding(100)
  }
}