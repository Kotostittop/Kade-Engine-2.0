package;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxSubState;
import flixel.text.FlxText;
import flixel.util.FlxColor;
import lime.app.Application;

class OutdatedSubState extends MusicBeatState
{
	public static var leftState:Bool = false;

	public static var needVer:String = "2.0.1";

	override function create()
	{
		super.create();

		var bg:FlxSprite = new FlxSprite().makeGraphic(FlxG.width, FlxG.height, 0xFF12121A);
		add(bg);

		var txt:FlxText = new FlxText(0, 0, FlxG.width - 80,
			"HEY! A NEW UPDATE IS OUT!\n\n"
			+ "Your Kade Engine UPDATE (" + MainMenuState.kadeEngineVer + ") is outdated!\n"
			+ "Latest version available: " + needVer + "\n\n"
			+ "Press SPACE or ENTER to download the update on GitHub\n"
			+ "or press ESCAPE to continue anyway!",
			28);
		txt.setFormat("VCR OSD Mono", 28, FlxColor.WHITE, CENTER, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
		txt.screenCenter();
		add(txt);
	}

	override function update(elapsed:Float)
	{
		if (controls.ACCEPT)
		{
			FlxG.openURL("https://github.com/Kotostittop/Kade-Engine-2.0");
		}
		if (controls.BACK)
		{
			leftState = true;
			FlxG.switchState(new MainMenuState());
		}
		super.update(elapsed);
	}
}
