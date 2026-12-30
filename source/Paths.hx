package;

import flixel.FlxG;
import flixel.graphics.FlxGraphic;
import flixel.graphics.frames.FlxAtlasFrames;
import openfl.display.BitmapData;
import openfl.media.Sound;
import openfl.utils.AssetType;
import openfl.utils.Assets as OpenFlAssets;
#if sys
import sys.FileSystem;
import sys.io.File;
#end

class Paths
{
	inline public static var SOUND_EXT = #if web "mp3" #else "ogg" #end;

	static var currentLevel:String;

	public static var customImagesLoaded:Map<String, FlxGraphic> = new Map<String, FlxGraphic>();
	public static var customSoundsLoaded:Map<String, Sound> = new Map<String, Sound>();

	static public function setCurrentLevel(name:String)
	{
		currentLevel = name.toLowerCase();
	}
        
        // logic folder "mods"
	public static function mods(key:String = ''):String
	{
		#if sys
		var modPath = 'mods/' + key;
		if (FileSystem.exists(modPath))
			return modPath;

		if (FileSystem.exists('mods'))
		{
			var ignoredFolders:Array<String> = ['characters', 'data', 'images', 'songs', 'sounds', 'music', 'fonts', 'scripts', 'weeks'];
			for (folder in FileSystem.readDirectory('mods'))
			{
				if (!ignoredFolders.contains(folder.toLowerCase()) && FileSystem.isDirectory('mods/' + folder))
				{
					var subModPath = 'mods/' + folder + '/' + key;
					if (FileSystem.exists(subModPath))
						return subModPath;
				}
			}
		}
		#end
		return null;
	}

	static function getPath(file:String, type:AssetType, library:Null<String>)
	{
		#if sys
		var modFile = mods(file);
		if (modFile != null)
			return modFile;

		if (library != null)
		{
			var modLibFile = mods('$library/$file');
			if (modLibFile != null)
				return modLibFile;
		}
		#end

		if (library != null)
			return getLibraryPath(file, library);

		if (currentLevel != null)
		{
			var levelPath = getLibraryPathForce(file, currentLevel);
			if (OpenFlAssets.exists(levelPath, type))
				return levelPath;

			levelPath = getLibraryPathForce(file, "shared");
			if (OpenFlAssets.exists(levelPath, type))
				return levelPath;
		}

		return getPreloadPath(file);
	}

	static public function getLibraryPath(file:String, library = "preload")
	{
		return if (library == "preload" || library == "default") getPreloadPath(file); else getLibraryPathForce(file, library);
	}

	inline static function getLibraryPathForce(file:String, library:String)
	{
		return '$library:assets/$library/$file';
	}

	inline static function getPreloadPath(file:String)
	{
		return 'assets/$file';
	}

	inline static public function file(file:String, type:AssetType = TEXT, ?library:String)
	{
		return getPath(file, type, library);
	}

	inline static public function lua(key:String, ?library:String)
	{
		return getPath('data/$key.lua', TEXT, library);
	}

	inline static public function luaImage(key:String, ?library:String)
	{
		return image('../data/$key', library);
	}

	inline static public function txt(key:String, ?library:String)
	{
		return getPath('data/$key.txt', TEXT, library);
	}

	inline static public function xml(key:String, ?library:String)
	{
		return getPath('data/$key.xml', TEXT, library);
	}

	inline static public function json(key:String, ?library:String)
	{
		return getPath('data/$key.json', TEXT, library);
	}

	static public function sound(key:String, ?library:String):Dynamic
	{
		#if sys
		var modSound = mods('sounds/$key.$SOUND_EXT');
		if (modSound == null && library != null)
			modSound = mods('$library/sounds/$key.$SOUND_EXT');

		if (modSound != null)
		{
			if (!customSoundsLoaded.exists(modSound))
				customSoundsLoaded.set(modSound, Sound.fromFile(modSound));
			return customSoundsLoaded.get(modSound);
		}
		#end
		return getPath('sounds/$key.$SOUND_EXT', SOUND, library);
	}

	inline static public function soundRandom(key:String, min:Int, max:Int, ?library:String)
	{
		return sound(key + FlxG.random.int(min, max), library);
	}

	inline static public function music(key:String, ?library:String):Dynamic
	{
		#if sys
		var modMusic = mods('music/$key.$SOUND_EXT');
		if (modMusic == null && library != null)
			modMusic = mods('$library/music/$key.$SOUND_EXT');

		if (modMusic != null)
		{
			if (!customSoundsLoaded.exists(modMusic))
				customSoundsLoaded.set(modMusic, Sound.fromFile(modMusic));
			return customSoundsLoaded.get(modMusic);
		}
		#end
		return getPath('music/$key.$SOUND_EXT', MUSIC, library);
	}

	inline static public function voices(song:String):Dynamic
	{
		#if sys
		var modVoices = mods('songs/${song.toLowerCase()}/Voices.$SOUND_EXT');
		if (modVoices != null)
		{
			if (!customSoundsLoaded.exists(modVoices))
				customSoundsLoaded.set(modVoices, Sound.fromFile(modVoices));
			return customSoundsLoaded.get(modVoices);
		}
		#end
		return 'songs:assets/songs/${song.toLowerCase()}/Voices.$SOUND_EXT';
	}

	inline static public function inst(song:String):Dynamic
	{
		#if sys
		var modInst = mods('songs/${song.toLowerCase()}/Inst.$SOUND_EXT');
		if (modInst != null)
		{
			if (!customSoundsLoaded.exists(modInst))
				customSoundsLoaded.set(modInst, Sound.fromFile(modInst));
			return customSoundsLoaded.get(modInst);
		}
		#end
		return 'songs:assets/songs/${song.toLowerCase()}/Inst.$SOUND_EXT';
	}

	inline static public function image(key:String, ?library:String):Dynamic
	{
		#if sys
		var modImg = mods('images/$key.png');
		if (modImg == null && library != null)
			modImg = mods('$library/images/$key.png');

		if (modImg != null)
		{
			if (!customImagesLoaded.exists(modImg))
			{
				var newBitmap:BitmapData = BitmapData.fromFile(modImg);
				var newGraphic:FlxGraphic = FlxGraphic.fromBitmapData(newBitmap, false, modImg);
				newGraphic.persist = true;
				customImagesLoaded.set(modImg, newGraphic);
			}
			return customImagesLoaded.get(modImg);
		}
		#end
		return getPath('images/$key.png', IMAGE, library);
	}

	inline static public function font(key:String)
	{
		#if sys
		var modFont = mods('fonts/$key');
		if (modFont != null)
			return modFont;
		#end
		return 'assets/fonts/$key';
	}

	static public function getSparrowAtlas(key:String, ?library:String)
	{
		#if sys
		var modXml = mods('images/$key.xml');
		if (modXml == null && library != null)
			modXml = mods('$library/images/$key.xml');

		if (modXml != null)
			return FlxAtlasFrames.fromSparrow(image(key, library), File.getContent(modXml));
		#end

		if (library == null)
		{
			var libs:Array<String> = ['shared', 'week2', 'week3', 'week4', 'week5', 'week6'];
			for (lib in libs)
			{
				if (openfl.utils.Assets.exists(getPath('images/$key.png', IMAGE, lib)))
				{
					return FlxAtlasFrames.fromSparrow(image(key, lib), file('images/$key.xml', lib));
				}
			}
		}

		return FlxAtlasFrames.fromSparrow(image(key, library), file('images/$key.xml', library));
	}

	static public function getPackerAtlas(key:String, ?library:String)
	{
		#if sys
		var modTxt = mods('images/$key.txt');
		if (modTxt == null && library != null)
			modTxt = mods('$library/images/$key.txt');

		if (modTxt != null)
			return FlxAtlasFrames.fromSpriteSheetPacker(image(key, library), File.getContent(modTxt));
		#end

		if (library == null)
		{
			var libs:Array<String> = ['shared', 'week2', 'week3', 'week4', 'week5', 'week6'];
			for (lib in libs)
			{
				if (openfl.utils.Assets.exists(getPath('images/$key.png', IMAGE, lib)))
				{
					return FlxAtlasFrames.fromSpriteSheetPacker(image(key, lib), file('images/$key.txt', lib));
				}
			}
		}

		return FlxAtlasFrames.fromSpriteSheetPacker(image(key, library), file('images/$key.txt', library));
	}
}
