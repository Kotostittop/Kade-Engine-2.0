package;

using StringTools;

import flixel.FlxG;
import llua.Lua;
import llua.LuaL;
import llua.State;
import openfl.Lib;
#if sys
import sys.FileSystem;
#end

class ModchartState
{
	public static function init(lua:State, playState:PlayState):Void
	{
		if (lua == null)
			return;

		Lua_helper.add_callback(lua, "setWindowPos", function(x:Int, y:Int)
		{
			Lib.application.window.move(x, y);
		});
		Lua_helper.add_callback(lua, "getWindowX", function():Int
		{
			return Lib.application.window.x;
		});
		Lua_helper.add_callback(lua, "getWindowY", function():Int
		{
			return Lib.application.window.y;
		});

		Lua_helper.add_callback(lua, "shakeCamera", function(intensity:Float, duration:Float)
		{
			FlxG.camera.shake(intensity, duration);
		});
		Lua_helper.add_callback(lua, "shakeHUD", function(intensity:Float, duration:Float)
		{
			@:privateAccess
			playState.camHUD.shake(intensity, duration);
		});

		Lua_helper.add_callback(lua, "setHealth", function(val:Float)
		{
			@:privateAccess
			playState.health = val;
		});
		Lua_helper.add_callback(lua, "addHealth", function(val:Float)
		{
			@:privateAccess
			playState.health += val;
		});
		Lua_helper.add_callback(lua, "getHealth", function():Float
		{
			@:privateAccess
			return playState.health;
		});
		Lua_helper.add_callback(lua, "playSound", function(name:String, volume:Float = 1.0)
		{
			FlxG.sound.play(Paths.sound(name), volume);
		});
	}

	public static function loadExtraScripts(lua:State, songName:String):Void
	{
		#if sys
		if (lua == null)
			return;

		var folders:Array<String> = ['mods/scripts/', 'mods/data/' + songName.toLowerCase() + '/'];
		for (folder in folders)
		{
			if (FileSystem.exists(folder) && FileSystem.isDirectory(folder))
			{
				for (file in FileSystem.readDirectory(folder))
				{
					if (file.endsWith('.lua') && file != 'modchart.lua')
					{
						LuaL.dofile(lua, folder + file);
					}
				}
			}
		}
		#end
	}
}
