package funkin.modding;

import funkin.data.dialogue.ConversationRegistry;
import funkin.data.dialogue.DialogueBoxRegistry;
import funkin.data.dialogue.SpeakerRegistry;
import funkin.data.event.SongEventRegistry;
import funkin.data.story.level.LevelRegistry;
import funkin.data.notestyle.NoteStyleRegistry;
import funkin.play.notes.notekind.NoteKindManager;
import funkin.data.song.SongRegistry;
import funkin.data.freeplay.player.PlayerRegistry;
import funkin.data.freeplay.style.FreeplayStyleRegistry;
import funkin.data.stage.StageRegistry;
import funkin.data.stickers.StickerRegistry;
import funkin.data.freeplay.album.AlbumRegistry;
import funkin.modding.module.ModuleHandler;
import funkin.data.character.CharacterData.CharacterDataParser;
import funkin.util.macro.ClassMacro;
import polymod.format.ParseRules.TextFileFormat;
import polymod.Polymod;

/**
 * Handles the built-in HScript environment.
 *
 * External mod loading and management have been removed.
 */
@:nullSafety
class PolymodHandler
{
  /**
   * API version used by the scripting environment.
   */
  public static var API_VERSION(get, never):String;

  static function get_API_VERSION():String
  {
    return Constants.VERSION;
  }

  public static final API_VERSION_RULE:String = '>=0.8.0 <0.9.0';

  /**
   * Core asset directory used when redirecting assets.
   */
  static final CORE_FOLDER:Null<String> =
    #if (REDIRECT_ASSETS_FOLDER && mac)
    '../../../../../../../assets'
    #elseif REDIRECT_ASSETS_FOLDER
    '../../../../assets'
    #else
    null
    #end;

  /**
   * Initialize the built-in scripting environment.
   *
   * No external mod directories are loaded.
   */
  public static function initializeScripting():Void
  {
    trace('Initializing built-in scripting environment...');

    buildImports();

    var loadedModList:Array<ModMetadata> = Polymod.init({
    modRoot: './spark-engine-disabled-mods',
    modIds: [],
    dirs: [],
    framework: OPENFL,
    apiVersionRule: API_VERSION_RULE,
    errorCallback: PolymodErrorHandler.onPolymodError,
    frameworkParams: buildFrameworkParams(),
    ignoredFiles: buildIgnoreList(),
    parseRules: buildParseRules(),
    skipDependencyChecks: true,
    skipDependencyErrors: true,
    useScriptedClasses: true,
    loadScriptsAsync: #if html5 true #else false #end,
  });

    if (loadedModList == null)
    {
      trace('Failed to initialize the built-in scripting environment!');
    }
    else
    {
      trace('Built-in scripting environment initialized.');
    }
  }

  /**
   * Configure imports and security restrictions for HScript.
   */
  static function buildImports():Void
  {
    // Add default imports for common classes.
    static final DEFAULT_IMPORTS:Array<Class<Dynamic>> = [
      funkin.Assets,
      funkin.Paths,
      funkin.Preferences,
      funkin.util.Constants,
      flixel.FlxG
    ];

    for (cls in DEFAULT_IMPORTS)
    {
      Polymod.addDefaultImport(cls);
    }

    // Replace the standard asset imports with our own.
    Polymod.addImportAlias('lime.utils.Assets', funkin.Assets);
    Polymod.addImportAlias('openfl.utils.Assets', funkin.Assets);

    // Backward compatibility for scripted classes.
    Polymod.addImportAlias('funkin.modding.base.ScriptedFunkinSprite', funkin.graphics.ScriptedFunkinSprite);
    Polymod.addImportAlias('funkin.modding.base.ScriptedMusicBeatState', funkin.ui.ScriptedMusicBeatState);
    Polymod.addImportAlias('funkin.modding.base.ScriptedMusicBeatSubState', funkin.ui.ScriptedMusicBeatSubState);

    // Backward compatibility for moved classes.
    Polymod.addImportAlias('funkin.data.dialogue.conversation.ConversationRegistry', funkin.data.dialogue.ConversationRegistry);
    Polymod.addImportAlias('funkin.data.dialogue.dialoguebox.DialogueBoxRegistry', funkin.data.dialogue.DialogueBoxRegistry);
    Polymod.addImportAlias('funkin.data.dialogue.speaker.SpeakerRegistry', funkin.data.dialogue.SpeakerRegistry);
    Polymod.addImportAlias('funkin.play.character.CharacterDataParser', funkin.data.character.CharacterData.CharacterDataParser);
    Polymod.addImportAlias('funkin.play.character.CharacterData.CharacterDataParser', funkin.data.character.CharacterData.CharacterDataParser);

    // FlxAtlasSprite compatibility.
    Polymod.addImportAlias('funkin.graphics.adobeanimate.FlxAtlasSprite', funkin.graphics.FunkinSprite);
    Polymod.addImportAlias('funkin.modding.base.ScriptedFlxAtlasSprite', funkin.graphics.ScriptedFunkinSprite);

    // Restrict filesystem access.
    Polymod.addImportAlias('funkin.util.FileUtil', funkin.util.FileUtil.FileUtilSandboxed);

    #if FEATURE_NEWGROUNDS
    // Read-only Newgrounds access.
    Polymod.addImportAlias('funkin.api.newgrounds.Leaderboards', funkin.api.newgrounds.Leaderboards.LeaderboardsSandboxed);
    Polymod.addImportAlias('funkin.api.newgrounds.Medals', funkin.api.newgrounds.Medals.MedalsSandboxed);
    Polymod.addImportAlias('funkin.api.newgrounds.NewgroundsClient', funkin.api.newgrounds.NewgroundsClient.NewgroundsClientSandboxed);
    #end

    Polymod.addImportAlias('funkin.api.discord.DiscordClient', funkin.api.discord.DiscordClient.DiscordClientSandboxed);

    // Add blacklisting for prohibited classes and packages.

    // Sys
    Polymod.blacklistImport('Sys');

    // Reflect
    Polymod.addImportAlias('Reflect', funkin.util.ReflectUtil);

    // Type
    Polymod.addImportAlias('Type', funkin.util.ReflectUtil);

    // cpp.Lib
    Polymod.blacklistImport('cpp.Lib');

    // haxe.Http
    Polymod.blacklistImport('haxe.Http');

    // haxe.Unserializer
    Polymod.blacklistImport('haxe.Unserializer');

    // lime.utils.AssetLibrary
    Polymod.blacklistImport('lime.utils.AssetLibrary');

    // Disable access to Mobile Utils.
    for (cls in ClassMacro.listClassesInPackage('funkin.mobile.util'))
    {
      if (cls == null) continue;

      var className:String = Type.getClassName(cls);
      Polymod.blacklistImport(className);
    }

    // Disable access to extension classes.
    for (cls in ClassMacro.listClassesInPackage('extension'))
    {
      if (cls == null) continue;

      var className:String = Type.getClassName(cls);
      Polymod.blacklistImport(className);
    }

    // lime.system.CFFI
    Polymod.blacklistImport('lime.system.CFFI');

    // lime.system.JNI
    Polymod.blacklistImport('lime.system.JNI');

    // lime.system.System
    Polymod.blacklistImport('lime.system.System');

    // lime.utils.Assets and OpenFL access.
    Polymod.blacklistImport('lime.utils.Assets');
    Polymod.blacklistImport('openfl.utils.Assets');
    Polymod.blacklistImport('openfl.Lib');
    Polymod.blacklistImport('openfl.system.ApplicationDomain');
    Polymod.blacklistImport('openfl.net.SharedObject');

    // openfl.desktop.NativeProcess
    Polymod.blacklistImport('openfl.desktop.NativeProcess');

    // Prevent unsafe FlxSave access.
    Polymod.blacklistStaticFields(flixel.util.FlxSave, ['resolveFlixelClasses']);

    // Prevent direct manipulation of save data.
    Polymod.blacklistStaticFields(flixel.FlxG, ['save']);

    // Additional Unserializer restrictions.
    Polymod.blacklistStaticFields(haxe.Unserializer, ['run']);
    Polymod.blacklistInstanceFields(haxe.Unserializer, ['unserialize']);

    // Restrict unsafe file and socket operations.
    #if !html5
    Polymod.blacklistInstanceFields(openfl.filesystem.FileStream, ['readObject']);
    #end

    Polymod.blacklistInstanceFields(openfl.net.Socket, ['readObject']);
    Polymod.blacklistInstanceFields(openfl.utils.ByteArray.ByteArrayData, ['readObject']);

    // Restrict API classes.
    for (cls in ClassMacro.listClassesInPackage('funkin.api'))
    {
      if (cls == null) continue;

      var className:String = Type.getClassName(cls);

      if (polymod.hscript._internal.PolymodScriptClass.importOverrides.exists(className)) continue;

      Polymod.blacklistImport(className);
    }

    // Restrict Polymod classes.
    for (cls in ClassMacro.listClassesInPackage('polymod'))
    {
      if (cls == null) continue;

      var className:String = Type.getClassName(cls);
      Polymod.blacklistImport(className);
    }

    // Restrict HScript classes.
    for (cls in ClassMacro.listClassesInPackage('hscript'))
    {
      if (cls == null) continue;

      var className:String = Type.getClassName(cls);
      Polymod.blacklistImport(className);
    }

    // Restrict Newgrounds classes.
    for (cls in ClassMacro.listClassesInPackage('io.newgrounds'))
    {
      if (cls == null) continue;

      var className:String = Type.getClassName(cls);
      Polymod.blacklistImport(className);
    }

    // Restrict system utilities.
    for (cls in ClassMacro.listClassesInPackage('sys'))
    {
      if (cls == null) continue;

      var className:String = Type.getClassName(cls);
      Polymod.blacklistImport(className);
    }

    // Restrict macro utilities.
    for (cls in ClassMacro.listClassesInPackage('funkin.util.macro'))
    {
      if (cls == null) continue;

      var className:String = Type.getClassName(cls);
      Polymod.blacklistImport(className);
    }

    // Restrict Android JNI classes.
    Polymod.blacklistImport('funkin.external.android.CallbackUtil');
    Polymod.blacklistImport('funkin.external.android.DataFolderUtil');
    Polymod.blacklistImport('funkin.external.android.JNIUtil');

    // Prevent scripts from accessing the Polymod interpreter.
    Polymod.blacklistInstanceFields(
      polymod.hscript._internal.PolymodScriptClass.PolymodScriptClass,
      ['_interp']
    );
  }

  /**
   * Build the list of ignored files.
   */
  static function buildIgnoreList():Array<String>
  {
    var result = Polymod.getDefaultIgnoreList();

    result.push('.vscode');
    result.push('.idea');
    result.push('.git');
    result.push('.gitignore');
    result.push('.gitattributes');
    result.push('README.md');

    return result;
  }

  /**
   * Build the parsing rules.
   */
  static function buildParseRules():polymod.format.ParseRules
  {
    var output:polymod.format.ParseRules = polymod.format.ParseRules.getDefault();

    // Ensure TXT files have merge support.
    output.addType('txt', TextFileFormat.LINES);

    return output;
  }

  /**
   * Configure the built-in asset libraries.
   */
  static inline function buildFrameworkParams():polymod.Polymod.FrameworkParams
  {
    return {
      assetLibraryPaths: [
        'default' => 'preload',
        'shared' => 'shared',
        'songs' => 'songs',
        'videos' => 'videos',
        'tutorial' => 'tutorial',
        'week1' => 'week1',
        'week2' => 'week2',
        'week3' => 'week3',
        'week4' => 'week4',
        'week5' => 'week5',
        'week6' => 'week6',
        'week7' => 'week7',
        'weekend1' => 'weekend1',
        'sserafim' => 'sserafim'
      ],
      coreAssetRedirect: CORE_FOLDER,
    }
  }

  /**
   * Clear and reload the built-in data assets.
   */
  public static function forceReloadAssets():Void
  {
    // Clear existing scripted modules.
    ModuleHandler.clearModuleCache();
    Polymod.clearScripts();

    // Reinitialize the built-in scripting environment.
    initializeScripting();

    // Reload registered data.
    SongEventRegistry.loadEventCache();

    SongRegistry.instance.loadEntries();
    LevelRegistry.instance.loadEntries();
    NoteStyleRegistry.instance.loadEntries();
    PlayerRegistry.instance.loadEntries();
    ConversationRegistry.instance.loadEntries();
    DialogueBoxRegistry.instance.loadEntries();
    SpeakerRegistry.instance.loadEntries();
    AlbumRegistry.instance.loadEntries();
    StageRegistry.instance.loadEntries();
    StickerRegistry.instance.loadEntries();
    FreeplayStyleRegistry.instance.loadEntries();

    CharacterDataParser.loadCharacterCache();
    NoteKindManager.initialize();

    // Reload modules.
    ModuleHandler.loadModuleCache();
    ModuleHandler.callOnCreate();
  }
}