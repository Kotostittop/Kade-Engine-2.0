package;

import Controls.KeyboardScheme;
import flixel.FlxG;
import flixel.FlxObject;
import flixel.FlxSprite;
import flixel.effects.FlxFlicker;
import flixel.graphics.frames.FlxAtlasFrames;
import flixel.group.FlxGroup.FlxTypedGroup;
import flixel.text.FlxText;
import flixel.tweens.FlxEase;
import flixel.tweens.FlxTween;
import flixel.util.FlxColor;
import io.newgrounds.NG;
import lime.app.Application;

#if windows
import Discord.DiscordClient;
#end

using StringTools;

class MainMenuState extends MusicBeatState
{
	var curSelected:Int = 0;

	var menuItems:FlxTypedGroup<FlxSprite>;

	#if !switch
	var optionShit:Array<String> = ['story mode', 'freeplay', 'donate', 'options'];
	#else
	var optionShit:Array<String> = ['story mode', 'freeplay'];
	#end

	var newGaming:FlxText;
	var newGaming2:FlxText;
	var newInput:Bool = true;

	public static var nightly:String = "";

	public static var kadeEngineVer:String = "2.0.1" + nightly;
	public static var gameVer:String = "0.2.8";

	var magenta:FlxSprite;
	var camFollow:FlxObject;

	// Editor Menu (Master Editor Menu like Psych Engine)
	var inEditorMenu:Bool = false;
	var editorMenuGroup:FlxTypedGroup<FlxSprite>;
	var editorTexts:FlxTypedGroup<FlxText>;
	var editorOptions:Array<String> = ['Chart Editor', 'Character Editor'];
	var curEditorSelected:Int = 0;

	override function create()
	{
		#if windows
		DiscordClient.changePresence("In the Menus", null);
		#end

		if (!FlxG.sound.music.playing)
		{
			FlxG.sound.playMusic(Paths.music('freakyMenu'));
		}

		persistentUpdate = persistentDraw = true;

		var bg:FlxSprite = new FlxSprite(-80).loadGraphic(Paths.image('menuBG'));
		bg.scrollFactor.x = 0;
		bg.scrollFactor.y = 0.15;
		bg.setGraphicSize(Std.int(bg.width * 1.1));
		bg.updateHitbox();
		bg.screenCenter();
		bg.antialiasing = true;
		add(bg);

		camFollow = new FlxObject(0, 0, 1, 1);
		add(camFollow);

		magenta = new FlxSprite(-80).loadGraphic(Paths.image('menuDesat'));
		magenta.scrollFactor.x = 0;
		magenta.scrollFactor.y = 0.18;
		magenta.setGraphicSize(Std.int(magenta.width * 1.1));
		magenta.updateHitbox();
		magenta.screenCenter();
		magenta.visible = false;
		magenta.antialiasing = true;
		magenta.color = 0xFFfd719b;
		add(magenta);

		menuItems = new FlxTypedGroup<FlxSprite>();
		add(menuItems);

		var tex = Paths.getSparrowAtlas('FNF_main_menu_assets');

		for (i in 0...optionShit.length)
		{
			var menuItem:FlxSprite = new FlxSprite(0, 60 + (i * 160));
			menuItem.frames = tex;
			menuItem.animation.addByPrefix('idle', optionShit[i] + " basic", 24);
			menuItem.animation.addByPrefix('selected', optionShit[i] + " white", 24);
			menuItem.animation.play('idle');
			menuItem.ID = i;
			menuItem.screenCenter(X);
			menuItems.add(menuItem);
			menuItem.scrollFactor.set();
			menuItem.antialiasing = true;
		}

		FlxG.camera.follow(camFollow, null, 0.60 * (60 / FlxG.save.data.fpsCap));

		var versionShit:FlxText = new FlxText(5, FlxG.height - 18, 0, gameVer + (Main.watermarks ? " FNF - " + kadeEngineVer + " Kade Engine" : ""), 12);
		versionShit.scrollFactor.set();
		versionShit.setFormat("VCR OSD Mono", 16, FlxColor.WHITE, LEFT, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
		add(versionShit);
                add(new SnowEffect());

		if (FlxG.save.data.dfjk)
			controls.setKeyboardScheme(KeyboardScheme.Solo, true);
		else
			controls.setKeyboardScheme(KeyboardScheme.Duo(true), true);

		changeItem();

		// Build hidden Editor Menu
		buildEditorMenu();

		super.create();
	}

	function buildEditorMenu():Void
	{
		editorMenuGroup = new FlxTypedGroup<FlxSprite>();
		editorTexts = new FlxTypedGroup<FlxText>();

		var overlay:FlxSprite = new FlxSprite().makeGraphic(FlxG.width, FlxG.height, FlxColor.BLACK);
		overlay.alpha = 0.7;
		overlay.scrollFactor.set();
		editorMenuGroup.add(overlay);

		var box:FlxSprite = new FlxSprite().makeGraphic(460, 260, 0xFF1A1A24);
		box.screenCenter();
		box.scrollFactor.set();
		editorMenuGroup.add(box);

		var titleText:FlxText = new FlxText(0, box.y + 20, 460, "MASTER EDITOR MENU", 24);
		titleText.setFormat("VCR OSD Mono", 24, FlxColor.CYAN, CENTER, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
		titleText.screenCenter(X);
		titleText.scrollFactor.set();
		editorTexts.add(titleText);

		for (i in 0...editorOptions.length)
		{
			var optText:FlxText = new FlxText(0, box.y + 90 + (i * 55), 460, editorOptions[i], 28);
			optText.setFormat("VCR OSD Mono", 28, FlxColor.WHITE, CENTER, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
			optText.screenCenter(X);
			optText.ID = i;
			optText.scrollFactor.set();
			editorTexts.add(optText);
		}

		editorMenuGroup.visible = false;
		editorTexts.visible = false;

		add(editorMenuGroup);
		add(editorTexts);
	}

	function toggleEditorMenu(open:Bool):Void
	{
		inEditorMenu = open;
		editorMenuGroup.visible = open;
		editorTexts.visible = open;
		if (open)
		{
			curEditorSelected = 0;
			changeEditorItem(0);
		}
	}

	function changeEditorItem(huh:Int = 0):Void
	{
		curEditorSelected += huh;
		if (curEditorSelected >= editorOptions.length)
			curEditorSelected = 0;
		if (curEditorSelected < 0)
			curEditorSelected = editorOptions.length - 1;

		editorTexts.forEach(function(txt:FlxText)
		{
			if (txt.text != "MASTER EDITOR MENU")
			{
				if (txt.ID == curEditorSelected)
				{
					txt.color = FlxColor.YELLOW;
					txt.text = "> " + editorOptions[txt.ID] + " <";
				}
				else
				{
					txt.color = FlxColor.WHITE;
					txt.text = editorOptions[txt.ID];
				}
			}
		});
	}

	var selectedSomethin:Bool = false;

	override function update(elapsed:Float)
	{
		if (FlxG.sound.music.volume < 0.8)
		{
			FlxG.sound.music.volume += 0.5 * FlxG.elapsed;
		}

		// Handle Editor Menu controls if opened
		if (inEditorMenu)
		{
			if (controls.UP_P)
			{
				FlxG.sound.play(Paths.sound('scrollMenu'));
				changeEditorItem(-1);
			}
			if (controls.DOWN_P)
			{
				FlxG.sound.play(Paths.sound('scrollMenu'));
				changeEditorItem(1);
			}
			if (controls.BACK)
			{
				FlxG.sound.play(Paths.sound('cancelMenu'));
				toggleEditorMenu(false);
			}
			if (controls.ACCEPT)
			{
				FlxG.sound.play(Paths.sound('confirmMenu'));
				if (curEditorSelected == 0)
				{
					PlayState.SONG = Song.loadFromJson('tutorial-hard', 'tutorial');
					PlayState.isStoryMode = false;
					PlayState.storyDifficulty = 2;
					PlayState.storyWeek = 0;
					Conductor.changeBPM(PlayState.SONG.bpm);
					Conductor.mapBPMChanges(PlayState.SONG);
					FlxG.switchState(new ChartingState());
				}
 			else if (curEditorSelected == 1)
 			{
 				AnimationDebug.fromMainMenu = true;
 				FlxG.switchState(new AnimationDebug('bf'));
			}
                }
		super.update(elapsed);
		return;

	}

		// Open Editor Menu on key 7
		if (FlxG.keys.justPressed.SEVEN && !selectedSomethin)
		{
			FlxG.sound.play(Paths.sound('scrollMenu'));
			toggleEditorMenu(true);
			super.update(elapsed);
			return;
		}

		if (!selectedSomethin)
		{
			if (controls.UP_P)
			{
				FlxG.sound.play(Paths.sound('scrollMenu'));
				changeItem(-1);
			}

			if (controls.DOWN_P)
			{
				FlxG.sound.play(Paths.sound('scrollMenu'));
				changeItem(1);
			}

			if (controls.BACK)
			{
				FlxG.switchState(new TitleState());
			}

			if (controls.ACCEPT)
			{
				if (optionShit[curSelected] == 'donate')
				{
					#if linux
					Sys.command('/usr/bin/xdg-open', ["https://github.com/Kotostittop", "&"]);
					#else
					FlxG.openURL('https://github.com/Kotostittop');
					#end
				}
				else
				{
					selectedSomethin = true;
					FlxG.sound.play(Paths.sound('confirmMenu'));

					FlxFlicker.flicker(magenta, 1.1, 0.15, false);

					menuItems.forEach(function(spr:FlxSprite)
					{
						if (curSelected != spr.ID)
						{
							FlxTween.tween(spr, {alpha: 0}, 1.3, {
								ease: FlxEase.quadOut,
								onComplete: function(twn:FlxTween)
								{
									spr.kill();
								}
							});
						}
						else
						{
							FlxFlicker.flicker(spr, 1, 0.06, false, false, function(flick:FlxFlicker)
							{
								var daChoice:String = optionShit[curSelected];

								switch (daChoice)
								{
									case 'story mode':
										FlxG.switchState(new StoryMenuState());
										trace("Story Menu Selected");
									case 'freeplay':
										FlxG.switchState(new FreeplayState());
										trace("Freeplay Menu Selected");
									case 'options':
										FlxG.switchState(new OptionsMenu());
								}
							});
						}
					});
				}
			}
		}

		super.update(elapsed);

		menuItems.forEach(function(spr:FlxSprite)
		{
			spr.screenCenter(X);
		});
	}

	function changeItem(huh:Int = 0)
	{
		curSelected += huh;

		if (curSelected >= menuItems.length)
			curSelected = 0;
		if (curSelected < 0)
			curSelected = menuItems.length - 1;

		menuItems.forEach(function(spr:FlxSprite)
		{
			spr.animation.play('idle');

			if (spr.ID == curSelected)
			{
				spr.animation.play('selected');
				camFollow.setPosition(spr.getGraphicMidpoint().x, spr.getGraphicMidpoint().y);
			}

			spr.updateHitbox();
		});
	}
}
