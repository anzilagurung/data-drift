class UIAssets {
  static const String imageDir = "assets/images";
  static const String svgDir = "assets/svg";

  static String getImage(String imageName) {
    return "$imageDir/$imageName";
  }

  static String getSvg(String svgName) {
    return "$svgDir/$svgName";
  }
}
