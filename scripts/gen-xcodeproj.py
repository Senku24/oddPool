#!/usr/bin/env python3
"""Generate OddPool.xcodeproj (objectVersion 77, folder-synchronized groups). Run from repo root."""
import hashlib, os, subprocess

ROOT = os.getcwd()

def oid(name):
    return hashlib.md5(name.encode()).hexdigest()[:24].upper()

def q(v):
    s = str(v)
    if s and all(c.isalnum() or c in "._/" for c in s):
        return s
    return '"' + s.replace('\\', '\\\\').replace('"', '\\"') + '"'

def ctx_files(folder):
    out = []
    for dp, _, fs in os.walk(os.path.join(ROOT, folder)):
        for f in fs:
            if f == "context.md":
                out.append(os.path.relpath(os.path.join(dp, f), os.path.join(ROOT, folder)))
    return sorted(out)

objs = {}  # id -> (isa, dict)
def add(key, isa, **kw):
    i = oid(key); objs[i] = (isa, kw); return i

def render_val(v, ind):
    pad = "\t" * ind
    if isinstance(v, dict):
        s = "{\n"
        for k, x in v.items():
            s += f"{pad}\t{q(k)} = {render_val(x, ind + 1)};\n"
        return s + pad + "}"
    if isinstance(v, list):
        s = "(\n"
        for x in v:
            s += f"{pad}\t{render_val(x, ind + 1)},\n"
        return s + pad + ")"
    return q(v)

PROJ = oid("project")
TARGETS = {
    "OddPool": dict(type="com.apple.product-type.application", product="OddPool.app", ftype="wrapper.application", folder="App"),
    "OddPoolWidgets": dict(type="com.apple.product-type.app-extension", product="OddPoolWidgets.appex", ftype="wrapper.app-extension", folder="OddPoolWidgets"),
    "OddPoolTests": dict(type="com.apple.product-type.bundle.unit-test", product="OddPoolTests.xctest", ftype="wrapper.cfbundle", folder="OddPoolTests"),
    "OddPoolUITests": dict(type="com.apple.product-type.bundle.ui-testing", product="OddPoolUITests.xctest", ftype="wrapper.cfbundle", folder="OddPoolUITests"),
}
T = {n: oid("target." + n) for n in TARGETS}

# products
prod = {n: add("product." + n, "PBXFileReference", explicitFileType=c["ftype"], includeInIndex=0,
                path=c["product"], sourceTree="BUILT_PRODUCTS_DIR") for n, c in TARGETS.items()}
products_group = add("group.products", "PBXGroup", children=list(prod.values()), name="Products", sourceTree="<group>")

# synchronized folders with exceptions (context.md files, Info.plist)
extra_exc = {"OddPool": ["Resources/Info.plist"], "OddPoolWidgets": ["Info.plist"]}
# App files also compiled into the widget extension. Keep them extension-safe (agents.md §5).
SHARED_FOLDERS = ["DesignSystem/Flip", "DesignSystem/PinnedPlan"]
SHARED_FILES = ["DesignSystem/Components/HalftoneCorners.swift", "DesignSystem/Formatting/DistanceText.swift",
                "DesignSystem/Formatting/WallText.swift", "DesignSystem/Lane/LaneRoute.swift", "DesignSystem/Lane/LaneRouteGeometry.swift",
                "DesignSystem/Tokens/MotionPolicy.swift", "DesignSystem/Tokens/OddFont.swift", "DesignSystem/Tokens/Palette.swift", "DesignSystem/Tokens/Space.swift",
                "LiveActivity/NextSetAction.swift", "LiveActivity/NextSetIntent.swift",
                "LiveActivity/WorkoutActivityAttributes.swift", "Navigation/WorkoutLink.swift", "Persistence/WidgetSnapshotFile.swift", "Resources/Assets.xcassets"]
shared = sorted(SHARED_FILES + [f"{d}/{f}" for d in SHARED_FOLDERS for f in os.listdir(os.path.join(ROOT, "App", d))
                                if f.endswith(".swift")])
sync = {}
for n, c in TARGETS.items():
    excs = ctx_files(c["folder"]) + extra_exc.get(n, [])
    ex = add("exc." + n, "PBXFileSystemSynchronizedBuildFileExceptionSet", membershipExceptions=excs, target=T[n])
    exs = [ex]
    if n == "OddPool":
        # For a target that does not own the folder, membershipExceptions lists the files it adds.
        exs.append(add("exc.shared", "PBXFileSystemSynchronizedBuildFileExceptionSet", membershipExceptions=shared,
                       target=T["OddPoolWidgets"]))
    sync[n] = add("sync." + n, "PBXFileSystemSynchronizedRootGroup", exceptions=exs, path=c["folder"], sourceTree="<group>")

# configs group
cfg_files = ["Base.xcconfig", "Debug.xcconfig", "Release.xcconfig", "OddPool.entitlements", "OddPoolWidgets.entitlements"]
cfg_ref = {f: add("cfg." + f, "PBXFileReference", lastKnownFileType="text.xcconfig" if f.endswith("xcconfig") else "text.plist.entitlements",
                   path=f, sourceTree="<group>") for f in cfg_files}
configs_group = add("group.configs", "PBXGroup", children=list(cfg_ref.values()), path="Configs", sourceTree="<group>")
main_group = add("group.main", "PBXGroup", children=[sync["OddPool"], sync["OddPoolWidgets"], sync["OddPoolTests"],
                                                     sync["OddPoolUITests"], configs_group, products_group], sourceTree="<group>")

# package
pkg = add("pkg.core", "XCLocalSwiftPackageReference", relativePath="Packages/OddPoolCore")
dep = {n: add("pkgdep." + n, "XCSwiftPackageProductDependency", productName="OddPoolCore") for n in ("OddPool", "OddPoolWidgets")}
dep_bf = {n: add("pkgbf." + n, "PBXBuildFile", productRef=dep[n]) for n in dep}

# embed widget
embed_bf = add("embed.bf", "PBXBuildFile", fileRef=prod["OddPoolWidgets"], settings={"ATTRIBUTES": ["RemoveHeadersOnCopy"]})
embed_phase = add("embed.phase", "PBXCopyFilesBuildPhase", buildActionMask=2147483647, dstPath="", dstSubfolderSpec=13,
                  files=[embed_bf], name="Embed Foundation Extensions", runOnlyForDeploymentPostprocessing=0)

def dependency(frm, to):
    proxy = add(f"proxy.{frm}.{to}", "PBXContainerItemProxy", containerPortal=PROJ, proxyType=1, remoteGlobalIDString=T[to], remoteInfo=to)
    return add(f"dep.{frm}.{to}", "PBXTargetDependency", target=T[to], targetProxy=proxy)

deps = {"OddPool": [dependency("OddPool", "OddPoolWidgets")],
        "OddPoolWidgets": [], "OddPoolTests": [dependency("OddPoolTests", "OddPool")],
        "OddPoolUITests": [dependency("OddPoolUITests", "OddPool")]}

common = {"PRODUCT_NAME": "$(TARGET_NAME)", "GENERATE_INFOPLIST_FILE": "YES", "SWIFT_EMIT_LOC_STRINGS": "YES"}
settings = {
    "OddPool": {**common,
        "ASSETCATALOG_COMPILER_APPICON_NAME": "AppIcon",
        "CODE_SIGN_ENTITLEMENTS": "Configs/OddPool.entitlements",
        "ENABLE_PREVIEWS": "YES",
        "INFOPLIST_FILE": "App/Resources/Info.plist",
        "INFOPLIST_KEY_CFBundleDisplayName": "OddPool",
        "INFOPLIST_KEY_UIApplicationSceneManifest_Generation": "YES",
        "INFOPLIST_KEY_UIApplicationSupportsIndirectInputEvents": "YES",
        "INFOPLIST_KEY_UISupportedInterfaceOrientations": "UIInterfaceOrientationPortrait UIInterfaceOrientationLandscapeLeft UIInterfaceOrientationLandscapeRight",
        "LD_RUNPATH_SEARCH_PATHS": "$(inherited) @executable_path/Frameworks",
        "PRODUCT_BUNDLE_IDENTIFIER": "$(ODDPOOL_BUNDLE_PREFIX)"},
    "OddPoolWidgets": {**common,
        "APPLICATION_EXTENSION_API_ONLY": "YES",
        "CODE_SIGN_ENTITLEMENTS": "Configs/OddPoolWidgets.entitlements",
        "INFOPLIST_FILE": "OddPoolWidgets/Info.plist",
        "INFOPLIST_KEY_CFBundleDisplayName": "OddPool",
        "LD_RUNPATH_SEARCH_PATHS": "$(inherited) @executable_path/Frameworks @executable_path/../../Frameworks",
        "PRODUCT_BUNDLE_IDENTIFIER": "$(ODDPOOL_BUNDLE_PREFIX).widgets",
        "SKIP_INSTALL": "YES"},
    "OddPoolTests": {**common,
        "BUNDLE_LOADER": "$(TEST_HOST)",
        "PRODUCT_BUNDLE_IDENTIFIER": "$(ODDPOOL_BUNDLE_PREFIX).tests",
        "TEST_HOST": "$(BUILT_PRODUCTS_DIR)/OddPool.app/$(BUNDLE_EXECUTABLE_FOLDER_PATH)/OddPool"},
    "OddPoolUITests": {**common,
        "PRODUCT_BUNDLE_IDENTIFIER": "$(ODDPOOL_BUNDLE_PREFIX).uitests",
        "TEST_TARGET_NAME": "OddPool"},
}

def config_list(key, s, base=None):
    ids = []
    for c in ("Debug", "Release"):
        kw = dict(buildSettings=s, name=c)
        if base:
            kw = dict(baseConfigurationReference=cfg_ref[f"{c}.xcconfig"], **kw)
        ids.append(add(f"cfg.{key}.{c}", "XCBuildConfiguration", **kw))
    return add(f"cfglist.{key}", "XCConfigurationList", buildConfigurations=ids, defaultConfigurationIsVisible=0, defaultConfigurationName="Release")

for n, c in TARGETS.items():
    phases = [add(f"phase.{n}.sources", "PBXSourcesBuildPhase", buildActionMask=2147483647, files=[], runOnlyForDeploymentPostprocessing=0),
              add(f"phase.{n}.frameworks", "PBXFrameworksBuildPhase", buildActionMask=2147483647,
                  files=[dep_bf[n]] if n in dep_bf else [], runOnlyForDeploymentPostprocessing=0),
              add(f"phase.{n}.resources", "PBXResourcesBuildPhase", buildActionMask=2147483647, files=[], runOnlyForDeploymentPostprocessing=0)]
    if n == "OddPool":
        phases.append(embed_phase)
    kw = dict(buildConfigurationList=config_list(n, settings[n]), buildPhases=phases, buildRules=[], dependencies=deps[n],
              fileSystemSynchronizedGroups=[sync[n]], name=n)
    if n in dep:
        kw["packageProductDependencies"] = [dep[n]]
    kw.update(productName=n, productReference=prod[n], productType=c["type"])
    objs[T[n]] = ("PBXNativeTarget", kw)

objs[PROJ] = ("PBXProject", dict(
    attributes={"BuildIndependentTargetsInParallel": 1, "LastSwiftUpdateCheck": 2720, "LastUpgradeCheck": 2720,
                "TargetAttributes": {T[n]: {"CreatedOnToolsVersion": "27.2"} for n in TARGETS}},
    buildConfigurationList=config_list("project", {}, base=True),
    developmentRegion="en", hasScannedForEncodings=0, knownRegions=["en", "Base"], mainGroup=main_group,
    minimizedProjectReferenceProxies=1, packageReferences=[pkg], preferredProjectObjectVersion=77,
    productRefGroup=products_group, projectDirPath="", projectRoot="", targets=[T[n] for n in TARGETS]))

out = "// !$*UTF8*$!\n{\n\tarchiveVersion = 1;\n\tclasses = {\n\t};\n\tobjectVersion = 77;\n\tobjects = {\n"
for isa in sorted({v[0] for v in objs.values()}):
    out += f"\n/* Begin {isa} section */\n"
    for i in sorted(k for k, v in objs.items() if v[0] == isa):
        out += f"\t\t{i} = {render_val({'isa': isa, **objs[i][1]}, 2)};\n"
    out += f"/* End {isa} section */\n"
out += f"\t}};\n\trootObject = {PROJ};\n}}\n"

os.makedirs("OddPool.xcodeproj/xcshareddata/xcschemes", exist_ok=True)
open("OddPool.xcodeproj/project.pbxproj", "w").write(out)

def ref(n):
    return (f'<BuildableReference BuildableIdentifier = "primary" BlueprintIdentifier = "{T[n]}" '
            f'BuildableName = "{TARGETS[n]["product"]}" BlueprintName = "{n}" ReferencedContainer = "container:OddPool.xcodeproj">\n</BuildableReference>')

scheme = f'''<?xml version="1.0" encoding="UTF-8"?>
<Scheme LastUpgradeVersion = "2720" version = "1.7">
   <BuildAction parallelizeBuildables = "YES" buildImplicitDependencies = "YES">
      <BuildActionEntries>
         <BuildActionEntry buildForTesting = "YES" buildForRunning = "YES" buildForProfiling = "YES" buildForArchiving = "YES" buildForAnalyzing = "YES">
            {ref("OddPool")}
         </BuildActionEntry>
      </BuildActionEntries>
   </BuildAction>
   <TestAction buildConfiguration = "Debug" selectedDebuggerIdentifier = "Xcode.DebuggerFoundation.Debugger.LLDB" selectedLauncherIdentifier = "Xcode.DebuggerFoundation.Launcher.LLDB" shouldUseLaunchSchemeArgsEnv = "YES" shouldAutocreateTestPlan = "YES">
      <Testables>
         <TestableReference skipped = "NO" parallelizable = "YES">
            {ref("OddPoolTests")}
         </TestableReference>
         <TestableReference skipped = "NO" parallelizable = "NO">
            {ref("OddPoolUITests")}
         </TestableReference>
      </Testables>
   </TestAction>
   <LaunchAction buildConfiguration = "Debug" selectedDebuggerIdentifier = "Xcode.DebuggerFoundation.Debugger.LLDB" selectedLauncherIdentifier = "Xcode.DebuggerFoundation.Launcher.LLDB" launchStyle = "0" useCustomWorkingDirectory = "NO" ignoresPersistentStateOnLaunch = "NO" debugDocumentVersioning = "YES" debugServiceExtension = "internal" allowLocationSimulation = "NO">
      <BuildableProductRunnable runnableDebuggingMode = "0">
         {ref("OddPool")}
      </BuildableProductRunnable>
   </LaunchAction>
   <ProfileAction buildConfiguration = "Release" shouldUseLaunchSchemeArgsEnv = "YES" savedToolIdentifier = "" useCustomWorkingDirectory = "NO" debugDocumentVersioning = "YES">
      <BuildableProductRunnable runnableDebuggingMode = "0">
         {ref("OddPool")}
      </BuildableProductRunnable>
   </ProfileAction>
   <AnalyzeAction buildConfiguration = "Debug">
   </AnalyzeAction>
   <ArchiveAction buildConfiguration = "Release" revealArchiveInOrganizer = "YES">
   </ArchiveAction>
</Scheme>
'''
open("OddPool.xcodeproj/xcshareddata/xcschemes/OddPool.xcscheme", "w").write(scheme)
print("written", len(objs), "objects")
