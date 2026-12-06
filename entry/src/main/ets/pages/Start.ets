import { router } from '@kit.ArkUI';
import { SAFE_TOP } from '../constants';
@Entry
@Component
struct Start {
  @StorageProp(SAFE_TOP) safeTop: number = 0;
  timerId: number = 0;
  aboutToAppear(): void {
    this.timerId = setTimeout(() => {
      router.replaceUrl({ url: 'pages/Index' });
    }, 5000);
  }
  aboutToDisappear() {
    clearTimeout(this.timerId);
  }
  build() {
    Stack({ alignContent: Alignment.TopEnd }) {
      Image($r('app.media.ad'))
        .width('100%')
        .height('100%')
        .objectFit(ImageFit.Cover)
      Button('跳过')
        .margin({ top: this.safeTop + 10, right: 10 })
        .backgroundColor('#4d000000')
        .width(60)
        .height(30)
        .fontSize(14)
        .onClick(() => {
          router.replaceUrl({ url: 'pages/Index' });
        })
    }
    .width('100%')
    .height('100%')
  }
}