import { router } from "@kit.ArkUI";
import { TitleComponent } from "../components/TitleComponent";
import { uriData } from "../views/VideoView";

@Entry
@Component
struct VideoPlayer {
  private controller: VideoController = new VideoController();
  @State isPlaying: boolean = false;
  @State videoSrc: string = ''

  aboutToAppear(): void {
    let result = router.getParams() as uriData
    this.videoSrc = result.url
  }

  build() {
    Column({ space: 20 }) {
      TitleComponent({ title: '视频播放器' })
      Video({
        src: this.videoSrc,
        controller: this.controller
      })
        .width('100%')
        .height(300)
        .onStart(() => this.isPlaying = true)
        .onPause(() => this.isPlaying = false)

      Button(this.isPlaying ? '暂停' : '播放')
        .onClick(() => this.controller[this.isPlaying ? 'pause' : 'start']())
    }
    .width('100%')
    .height('100%')
  }
}