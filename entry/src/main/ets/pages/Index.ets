import { ManageView } from '../views/ManageMentView';
import { hidebug } from '@kit.PerformanceAnalysisKit';

@Entry
@Component
struct Index {
  @StorageProp('safeBottom') safeTop: number = 0 /*  安全区域,用于沉浸式 */
  @State totalMemGB: number = 0; /* 总内存 */
  @State usedMemGB: number = 0; /* 使用内存*/

  aboutToAppear() {
    const systemMemInfo = hidebug.getSystemMemInfo()
    this.totalMemGB = Number(systemMemInfo.totalMem) / 1000 / 1000;
    this.usedMemGB = this.totalMemGB - (Number(systemMemInfo.freeMem) / 1000 / 1000);
  }

  build() {
    Column() {
      ManageView({
        totalMemGB: this.totalMemGB,
      })
    }
    .height('100%')
    .width('100%')
    .padding({ bottom: this.safeTop })
  }
}