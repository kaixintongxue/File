import { TitleComponent } from "../components/TitleComponent"
import router from "@ohos.router";
import { MeSize } from "../views/ManageMentView";

interface infoData {
  value: number,
  color: string
}

@Entry
@Component
struct MemoryPage {
  @StorageProp('safeBottom') safeTop: number = 0 /*  安全区域,用于沉浸式 */
  // 数据示例
  cavascontext: CanvasRenderingContext2D = new CanvasRenderingContext2D(
    new RenderingContextSettings(true)
  );
  @State data: infoData[] = [];
  aboutToAppear() {
    let data = router.getParams() as MeSize
    this.data = [
      {
      value: data.userSize,
      color: '#FF0000'
    },
      {
      value: data.totalSize,
      color: '#00FF00'
    }]
  }
  private drawPieChart(): void {
    const total = this.data.reduce((sum, item) => sum + item.value, 0);
    let startAngle = 0; // 起始角度
    this.data.forEach(item => {
      const sweepAngle = (item.value / total) * Math.PI * 2; // 当前项弧度
      this.cavascontext.beginPath();
      this.cavascontext.fillStyle = item.color;
      this.cavascontext.arc(150, 150, 100, startAngle, startAngle + sweepAngle);
      this.cavascontext.lineTo(150, 150); // 连接圆心形成扇形
      this.cavascontext.fill();
      startAngle += sweepAngle; // 更新起始角度
    });
  }

  build() {
    Column() {
      TitleComponent({ title: '内存数据分析图' })
        .margin({ bottom: 50 })
      Canvas(this.cavascontext)
        .width(300)
        .height(300)
        .onReady(() => {
          this.drawPieChart();
        })
    }
    .height('100%')
    .width('100%')
    .padding({ bottom: this.safeTop })
  }
}