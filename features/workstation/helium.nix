{
  inputs,
  lib,
  pkgs,
  ...
}: let
  helium = inputs.helium.packages.${pkgs.stdenv.hostPlatform.system}.default;
  webStoreUpdateUrl =
    lib.throwIf (helium.version != "0.22.5.1")
    "features/workstation/helium.nix: prodversion = wersja Chromium z helium --version dla Helium ${helium.version}; Helium go nie wysyła, więc Web Store odpowiada noupdate (imputnet/helium#1737)"
    "https://clients2.google.com/service/update2/crx?prodversion=158.0";
in {
  environment.etc."chromium/policies/managed/helium.json".text = builtins.toJSON {
    ExtensionInstallForcelist = [
      "aeblfdkhhhdcdjpifhhbdiojplfjncoa;${webStoreUpdateUrl}"
      "omkfmpieigblcllmkgbflkikinpkodlk;${webStoreUpdateUrl}"
    ];
    DefaultSearchProviderEnabled = true;
    DefaultSearchProviderName = "Google";
    DefaultSearchProviderKeyword = "google.com";
    DefaultSearchProviderSearchURL = "https://www.google.com/search?q={searchTerms}";
    DefaultSearchProviderSuggestURL = "https://www.google.com/complete/search?client=chrome&q={searchTerms}";
    PasswordManagerEnabled = false;
    AutofillAddressEnabled = false;
    AutofillCreditCardEnabled = false;
  };
}
