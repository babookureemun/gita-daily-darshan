"""Generate a dependency-free Xcode project. Run only if adding source paths."""
from pathlib import Path
import hashlib
root=Path(__file__).resolve().parents[1]
proj=root/'GitaDailyDarshan.xcodeproj'
proj.mkdir(exist_ok=True)
def uid(key): return hashlib.sha1(key.encode()).hexdigest()[:24].upper()
def q(s): return '"'+str(s).replace('"','\\"')+'"'
objects={}
def put(key,isa,fields):
    objects[uid(key)] = (isa,fields)
    return uid(key)
def arr(ids): return '('+', '.join(ids)+',)' if ids else '()'
def ref(path, filetype): return put('ref:'+path,'PBXFileReference',{'lastKnownFileType':filetype,'path':q(path),'sourceTree':q('SOURCE_ROOT')})
files={p:ref(p,t) for p,t in [
    ('Sources/Core/GitaCore.swift','sourcecode.swift'),('Sources/App/GitaApp.swift','sourcecode.swift'),('Sources/App/Wallpaper.swift','sourcecode.swift'),
    ('Sources/Widget/GitaWidget.swift','sourcecode.swift'),('Resources/verses.json','text.json'),('Resources/calendar.json','text.json'),('Resources/WidgetInfo.plist','text.plist.xml'),('Resources/Assets.xcassets','folder.assetcatalog')]}
app_product=put('app.product','PBXFileReference',{'explicitFileType':'wrapper.application','includeInIndex':'0','path':'"GitaDailyDarshan.app"','sourceTree':'BUILT_PRODUCTS_DIR'})
widget_product=put('widget.product','PBXFileReference',{'explicitFileType':'wrapper.app-extension','includeInIndex':'0','path':'"GitaWidget.appex"','sourceTree':'BUILT_PRODUCTS_DIR'})
def phase(target,kind,paths):
    builds=[put(target+kind+p,'PBXBuildFile',{'fileRef':files[p]}) for p in paths]
    return put(target+kind,'PBX'+kind+'BuildPhase',{'buildActionMask':'2147483647','files':arr(builds),'runOnlyForDeploymentPostprocessing':'0'})
app_sources=phase('app','Sources',['Sources/Core/GitaCore.swift','Sources/App/GitaApp.swift','Sources/App/Wallpaper.swift'])
widget_sources=phase('widget','Sources',['Sources/Core/GitaCore.swift','Sources/Widget/GitaWidget.swift'])
app_resources=phase('app','Resources',['Resources/verses.json','Resources/calendar.json','Resources/Assets.xcassets'])
widget_resources=phase('widget','Resources',['Resources/verses.json','Resources/calendar.json'])
app_frameworks=phase('app','Frameworks',[])
widget_frameworks=phase('widget','Frameworks',[])
embed_build=put('embed.widget','PBXBuildFile',{'fileRef':widget_product,'settings':'{ATTRIBUTES = (RemoveHeadersOnCopy, );}'})
embed=put('embed','PBXCopyFilesBuildPhase',{'buildActionMask':'2147483647','dstPath':'""','dstSubfolderSpec':'13','files':arr([embed_build]),'name':'"Embed App Extensions"','runOnlyForDeploymentPostprocessing':'0'})
products=put('products','PBXGroup',{'children':arr([app_product,widget_product]),'name':'Products','sourceTree':'"<group>"'})
main_group=put('main.group','PBXGroup',{'children':arr(list(files.values())+[products]),'sourceTree':'"<group>"'})
def conf(name,settings):
    cfg=[]
    for mode in ('Debug','Release'):
        opts=dict(settings)
        if name=='project':
            opts['SWIFT_OPTIMIZATION_LEVEL']=q('-Onone' if mode=='Debug' else '-O')
            opts['DEBUG_INFORMATION_FORMAT']=q('dwarf' if mode=='Debug' else 'dwarf-with-dsym')
        cfg.append(put(name+'.'+mode,'XCBuildConfiguration',{'buildSettings':'{'+''.join(f'{k} = {v}; ' for k,v in opts.items())+'}','name':mode}))
    return put(name+'.configuration','XCConfigurationList',{'buildConfigurations':arr(cfg),'defaultConfigurationIsVisible':'0','defaultConfigurationName':'Release'})
base={'IPHONEOS_DEPLOYMENT_TARGET':'17.0','SDKROOT':'iphoneos','SWIFT_VERSION':'5.0','CLANG_ENABLE_MODULES':'YES','TARGETED_DEVICE_FAMILY':'"1"','SUPPORTED_PLATFORMS':'"iphoneos iphonesimulator"','ENABLE_USER_SCRIPT_SANDBOXING':'YES'}
project_config=conf('project',base)
common={'CODE_SIGN_STYLE':'Automatic','DEVELOPMENT_TEAM':'""','CURRENT_PROJECT_VERSION':'1','MARKETING_VERSION':'0.1.0','PRODUCT_NAME':'"$(TARGET_NAME)"','SWIFT_VERSION':'5.0'}
app_config=conf('app',common|{'PRODUCT_BUNDLE_IDENTIFIER':'ca.baboo.GitaDailyDarshan','GENERATE_INFOPLIST_FILE':'YES','INFOPLIST_KEY_CFBundleDisplayName':'"Gita Daily Darshan"','INFOPLIST_KEY_UILaunchScreen_Generation':'YES','INFOPLIST_KEY_UIApplicationSceneManifest_Generation':'YES','ASSETCATALOG_COMPILER_APPICON_NAME':'AppIcon','INFOPLIST_KEY_ITSAppUsesNonExemptEncryption':'NO','LD_RUNPATH_SEARCH_PATHS':'"$(inherited) @executable_path/Frameworks"','INFOPLIST_KEY_UISupportedInterfaceOrientations_iPhone':'UIInterfaceOrientationPortrait'})
widget_config=conf('widget',common|{'PRODUCT_BUNDLE_IDENTIFIER':'ca.baboo.GitaDailyDarshan.Widget','GENERATE_INFOPLIST_FILE':'NO','INFOPLIST_FILE':'Resources/WidgetInfo.plist','SKIP_INSTALL':'YES','APPLICATION_EXTENSION_API_ONLY':'YES','LD_RUNPATH_SEARCH_PATHS':'"$(inherited) @executable_path/Frameworks @executable_path/../../Frameworks"'})
project_id=uid('project')
widget_target=put('widget.target','PBXNativeTarget',{'buildConfigurationList':widget_config,'buildPhases':arr([widget_sources,widget_frameworks,widget_resources]),'buildRules':'()','dependencies':'()','name':'GitaWidget','productName':'GitaWidget','productReference':widget_product,'productType':'"com.apple.product-type.app-extension"'})
proxy=put('widget.proxy','PBXContainerItemProxy',{'containerPortal':project_id,'proxyType':'1','remoteGlobalIDString':widget_target,'remoteInfo':'GitaWidget'})
dependency=put('widget.dep','PBXTargetDependency',{'target':widget_target,'targetProxy':proxy})
app_target=put('app.target','PBXNativeTarget',{'buildConfigurationList':app_config,'buildPhases':arr([app_sources,app_frameworks,app_resources,embed]),'buildRules':'()','dependencies':arr([dependency]),'name':'GitaDailyDarshan','productName':'GitaDailyDarshan','productReference':app_product,'productType':'"com.apple.product-type.application"'})
put('project','PBXProject',{'attributes':'{LastSwiftUpdateCheck = 1600; LastUpgradeCheck = 1600; }','buildConfigurationList':project_config,'compatibilityVersion':'"Xcode 14.0"','developmentRegion':'en','hasScannedForEncodings':'0','knownRegions':'(en, Base,)','mainGroup':main_group,'productRefGroup':products,'projectDirPath':'""','projectRoot':'""','targets':arr([app_target,widget_target])})
content=['// !$*UTF8*$!','{','archiveVersion = 1;','classes = {};','objectVersion = 56;','objects = {']
for k,(isa,fields) in sorted(objects.items()):
    content.append(f'{k} = {{ isa = {isa}; '+' '.join(f'{key} = {val};' for key,val in fields.items())+' };')
content+=['};',f'rootObject = {project_id};','}']
(proj/'project.pbxproj').write_text('\n'.join(content)+'\n')
scheme_dir=proj/'xcshareddata/xcschemes';scheme_dir.mkdir(parents=True,exist_ok=True)
(scheme_dir/'GitaDailyDarshan.xcscheme').write_text(f'''<?xml version="1.0" encoding="UTF-8"?>
<Scheme LastUpgradeVersion="1600" version="1.7">
 <BuildAction parallelizeBuildables="YES" buildImplicitDependencies="YES"><BuildActionEntries>
 <BuildActionEntry buildForTesting="YES" buildForRunning="YES" buildForProfiling="YES" buildForArchiving="YES" buildForAnalyzing="YES">
 <BuildableReference BuildableIdentifier="primary" BlueprintIdentifier="{app_target}" BuildableName="GitaDailyDarshan.app" BlueprintName="GitaDailyDarshan" ReferencedContainer="container:GitaDailyDarshan.xcodeproj"/>
 </BuildActionEntry></BuildActionEntries></BuildAction>
 <TestAction buildConfiguration="Debug"/>
 <LaunchAction buildConfiguration="Debug" selectedDebuggerIdentifier="Xcode.DebuggerFoundation.Debugger.LLDB" selectedLauncherIdentifier="Xcode.DebuggerFoundation.Launcher.LLDB" launchStyle="0" useCustomWorkingDirectory="NO" ignoresPersistentStateOnLaunch="NO" debugDocumentVersioning="YES" debugServiceExtension="internal" allowLocationSimulation="YES"><BuildableProductRunnable runnableDebuggingMode="0"><BuildableReference BuildableIdentifier="primary" BlueprintIdentifier="{app_target}" BuildableName="GitaDailyDarshan.app" BlueprintName="GitaDailyDarshan" ReferencedContainer="container:GitaDailyDarshan.xcodeproj"/></BuildableProductRunnable></LaunchAction>
 <ProfileAction buildConfiguration="Release"/><AnalyzeAction buildConfiguration="Debug"/><ArchiveAction buildConfiguration="Release" revealArchiveInOrganizer="YES"/>
</Scheme>''')
print('Generated',proj)
