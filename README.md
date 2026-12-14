# Vega Productions Suite

One installer for every Vega Productions plugin (Windows x64, VST3).

**Download:** Releases → newest `VegaProductions-Suite-Setup.exe` → run it.
Plugins install to `C:\Program Files\Common Files\VST3`. Then in FL Studio: Options → Manage plugins → Find plugins.

The build (GitHub Actions) pulls the newest Windows x64 build from each repo listed in `repos.txt`
(its latest release, or its latest successful build) and packages them with Inno Setup.
To rebuild after updating a plugin: Actions → Build Vega Productions Suite → Run workflow.
