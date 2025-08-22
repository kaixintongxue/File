import { router, } from "@kit.ArkUI";

export class RouterUtils {

  /**
   * 路由跳转Replace
   * @param url
   * @param params
   */
  static routerReplace(url: string, params?: ESObject) {
    router.replaceUrl({
      url: `pages/${url}`,
      params: params
    })
  }

  /**
   * 路由跳转push
   * @param url
   * @param params
   */
  static routerPush(url: string, params?: ESObject) {
    router.pushUrl({
      url: `pages/${url}`,
      params: params
    })
  }

  /**
   * 路由返回back
   * @param url
   * @param params
   */
  static routerBack() {
    router.back()
  }
}