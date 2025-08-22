import { AppCustomTitleView } from '../src/main/ets/components/MyCustomNavView';

@Entry
@Component
struct SecondPage {
  @State message: string = 'Hello World';

  build() {
    Column(){
      AppCustomTitleView({
        title:'test',
        navBgColor:'#eee000'
      })
    }
  }
}