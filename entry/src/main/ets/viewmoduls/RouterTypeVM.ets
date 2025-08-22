export class RouterTypeVM {
  static getRouterPage(id: string): string {
    switch (id) {
      case '01':
        return 'PhotoPage';
      case '02':
        return 'VideoPage';
      case '03':
        return 'AudioPage';
      case '04':
        return 'DocumentPage';
      case '05':
        return '';
      case '06':
        return 'PackagePage';
      default:
        return '#00000000';
    }
  }
}
