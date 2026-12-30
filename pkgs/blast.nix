{
  lib,
  stdenv,
  fetchurl,
  makeWrapper,
  nodejs,
}:

let
  source = builtins.fromJSON (builtins.readFile ./sources.json);
in
stdenv.mkDerivation (finalAttrs: {
  pname = "blast";
  version = source.version;

  src = fetchurl {
    inherit (source) url sha256;
  };

  nativeBuildInputs = [
    makeWrapper
    nodejs
  ];

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    tarballVersion=$(node -p "require('./package.json').version")
    if [ "$tarballVersion" != "${finalAttrs.version}" ]; then
      echo "blast: the pin records ${finalAttrs.version} but the tarball contains $tarballVersion" >&2
      exit 1
    fi

    mkdir -p $out/lib/blast
    cp -r bin src package.json $out/lib/blast/
    cp LICENSE README.md CHANGELOG.md THIRD_PARTY_NOTICES.md $out/lib/blast/
    chmod +x $out/lib/blast/bin/blast.js
    patchShebangs $out/lib/blast/bin

    patch -p0 -d $out/lib/blast < ${./patches/copyof-staging.patch}

    makeWrapper $out/lib/blast/bin/blast.js $out/bin/blast \
      --prefix PATH : ${lib.makeBinPath [ nodejs ]}

    runHook postInstall
  '';

  meta = {
    description = "HostYourAI command line: a coding agent in your terminal on EU-served open-weights models";
    homepage = "https://hostyourai.com";
    changelog = "https://hostyourai.com/code/changelog";
    license = lib.licenses.mit;
    mainProgram = "blast";
    platforms = lib.platforms.unix;
    sourceProvenance = [ lib.sourceTypes.fromSource ];
  };
})
