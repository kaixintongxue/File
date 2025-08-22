@CustomDialog
export struct CustomDialogExampleTwo {
  controllerTwo: CustomDialogController;

  confirm: () => void = () => {
  }
  @Prop title: string

  build() {
    Column() {
      Text('提示')
      Text(`确定要删除保存的${this.title}嘛?`)
      Row() {
        Text('确定')
          .textAlign(TextAlign.Center)
          .backgroundColor('#f8fbff')
          .margin({left:15})
          .onClick(()=>{
            this.confirm()
            this.controllerTwo.close()
          })
        Text('|')
          .fontSize(20)
        Text('取消')
          .onClick(() => {
            this.controllerTwo.close()
          })
          .textAlign(TextAlign.Center)
          .margin({right:15})
      }
      .width('100%')
      .height(50)
      .justifyContent(FlexAlign.SpaceBetween)
    }
    .justifyContent(FlexAlign.SpaceAround)
    .height(150)
    .width(250)
    .borderRadius(20)
  }
}