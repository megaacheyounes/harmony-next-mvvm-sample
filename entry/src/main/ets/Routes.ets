export default class Routes {
  private static getPath = (page: string, folder?: string) => folder ? `pages/${folder}/${page}` : `pages/${page}`
  static Main = Routes.getPath('Main')
}