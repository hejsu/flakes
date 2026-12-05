{ lib
, stdenvNoCC
, fetchurl
, unzip
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "moepeek";
  version = "0.21.0";

  __structuredAttrs = true;
  strictDeps = true;

  src = fetchurl {
    url = "https://github.com/cosZone/MoePeek/releases/download/v${finalAttrs.version}/MoePeek-v${finalAttrs.version}-macOS.zip";
    hash = "sha256-0bXE2yzmJlanmL+gspEzgGzEgQ7TQSF/o3fotkuxvy0=";
  };

  nativeBuildInputs = [ unzip ];
  sourceRoot = ".";

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    mkdir -p "$out/Applications"
    cp -R MoePeek.app "$out/Applications/"

    runHook postInstall
  '';

  # Keep the upstream code signature intact.
  dontFixup = true;

  meta = {
    homepage = "https://github.com/cosZone/MoePeek";
    description = "Lightweight macOS menu-bar translator";
    license = lib.licenses.agpl3Only;
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    platforms = lib.platforms.darwin;
    mainDarwinApp = "MoePeek.app";
  };
})
