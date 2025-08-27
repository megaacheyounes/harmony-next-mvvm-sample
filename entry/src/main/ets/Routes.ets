export default class Routes {
  private static getPath = (page: string, folder?: string) => `pages/${folder || page}/${page}`

  static Main = Routes.getPath('Main', 'main')
}