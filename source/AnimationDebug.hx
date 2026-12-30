package;

using StringTools;
import flixel.FlxCamera;
import flixel.FlxG;
import flixel.FlxObject;
import flixel.FlxSprite;
import flixel.FlxState;
import flixel.addons.display.FlxGridOverlay;
import flixel.addons.ui.FlxUI;
import flixel.addons.ui.FlxUICheckBox;
import flixel.addons.ui.FlxUIDropDownMenu;
import flixel.addons.ui.FlxUINumericStepper;
import flixel.addons.ui.FlxUITabMenu;
import flixel.group.FlxGroup.FlxTypedGroup;
import flixel.text.FlxText;
import flixel.ui.FlxButton;
import flixel.util.FlxColor;
import haxe.Json;
#if sys
import sys.io.File;
import sys.FileSystem;
#end

class AnimationDebug extends FlxState
{
        public static var fromMainMenu:Bool = false;
	var bf:Boyfriend;
	var dad:Character;
	var char:Character;
	var ghostChar:Character;
	var healthIcon:HealthIcon;

	var textAnim:FlxText;
	var helpText:FlxText;
	var dumbTexts:FlxTypedGroup<FlxText>;
	var animList:Array<String> = [];
	var curAnim:Int = 0;
	var isDad:Bool = true;
	var daAnim:String = 'spooky';
	var camFollow:FlxObject;

	var camGame:FlxCamera;
	var camHUD:FlxCamera;
	var UI_box:FlxUITabMenu;

	var check_flipX:FlxUICheckBox;
	var check_isPlayer:FlxUICheckBox;
	var check_ghost:FlxUICheckBox;

	var stepperR:FlxUINumericStepper;
	var stepperG:FlxUINumericStepper;
	var stepperB:FlxUINumericStepper;
	var barColorPreview:FlxSprite;

	public function new(daAnim:String = 'spooky')
	{
		super();
		this.daAnim = daAnim;
	}

	override function create()
	{
		FlxG.sound.music.stop();
		FlxG.mouse.visible = true;

		camGame = new FlxCamera();
		camHUD = new FlxCamera();
		camHUD.bgColor.alpha = 0;

		FlxG.cameras.reset(camGame);
		FlxG.cameras.add(camHUD);
		FlxCamera.defaultCameras = [camGame];

		var gridBG:FlxSprite = FlxGridOverlay.create(20, 20, 2000, 2000);
		gridBG.scrollFactor.set(0.5, 0.5);
		gridBG.screenCenter();
		add(gridBG);

		if (daAnim.startsWith('bf'))
			isDad = false;

		spawnCharacter(daAnim);

		dumbTexts = new FlxTypedGroup<FlxText>();
		dumbTexts.cameras = [camHUD];
		add(dumbTexts);

		textAnim = new FlxText(10, 10, 0, "", 24);
		textAnim.setBorderStyle(OUTLINE, FlxColor.BLACK, 2);
		textAnim.scrollFactor.set();
		textAnim.cameras = [camHUD];
		add(textAnim);

		helpText = new FlxText(10, FlxG.height - 65, 0,
			"W/S: Change Anim | SPACE: Replay | ARROWS (+SHIFT): Offset\nI/J/K/L: Move Cam | Q/E: Zoom | ESC: Exit", 14);
		helpText.setBorderStyle(OUTLINE, FlxColor.BLACK, 1.5);
		helpText.scrollFactor.set();
		helpText.cameras = [camHUD];
		add(helpText);

		genBoyOffsets();

		camFollow = new FlxObject(0, 0, 2, 2);
		camFollow.screenCenter();
		add(camFollow);

		FlxG.camera.follow(camFollow);

		buildUI();
		syncColorUI();

		super.create();
	}

	function spawnCharacter(charName:String):Void
	{
		daAnim = charName;
		curAnim = 0;
		animList = [];

		if (ghostChar != null)
		{
			remove(ghostChar);
			ghostChar.destroy();
			ghostChar = null;
		}
		if (char != null)
		{
			remove(char);
			char.destroy();
			char = null;
		}

		try
		{
			if (isDad)
			{
				ghostChar = new Character(0, 0, daAnim);
				dad = new Character(0, 0, daAnim);
				char = dad;
			}
			else
			{
				ghostChar = new Boyfriend(0, 0, daAnim);
				bf = new Boyfriend(0, 0, daAnim);
				char = bf;
			}

			ghostChar.screenCenter();
			ghostChar.debugMode = true;
			ghostChar.alpha = 0.35;
			ghostChar.color = FlxColor.CYAN;
			add(ghostChar);

			char.screenCenter();
			char.debugMode = true;
			add(char);

			if (ghostChar.animOffsets.exists('idle'))
				ghostChar.playAnim('idle');
			else if (ghostChar.animOffsets.exists('danceRight'))
				ghostChar.playAnim('danceRight');

			if (check_flipX != null)
			{
				char.flipX = check_flipX.checked;
				ghostChar.flipX = check_flipX.checked;
			}
			if (check_ghost != null)
				ghostChar.visible = check_ghost.checked;

			updateHealthIcon();
			syncColorUI();
		}
		catch (e:Dynamic)
		{
			trace("Failed to load character: " + charName + " | Error: " + e);
			if (charName != 'bf')
			{
				isDad = false;
				spawnCharacter('bf');
			}
		}
	}

	function syncColorUI():Void
	{
		if (char == null || stepperR == null)
			return;

		stepperR.value = char.healthColor.red;
		stepperG.value = char.healthColor.green;
		stepperB.value = char.healthColor.blue;
		updateBarColorPreview();
	}

	function updateBarColorPreview():Void
	{
		if (char == null || stepperR == null)
			return;

		var r:Int = Std.int(stepperR.value);
		var g:Int = Std.int(stepperG.value);
		var b:Int = Std.int(stepperB.value);
		char.healthColor = FlxColor.fromRGB(r, g, b);

		if (barColorPreview != null)
			barColorPreview.color = char.healthColor;
	}

	function updateHealthIcon():Void
	{
		if (healthIcon != null)
		{
			remove(healthIcon);
			healthIcon.destroy();
		}
		healthIcon = new HealthIcon(daAnim, !isDad);
		healthIcon.setPosition(FlxG.width - 170, 440);
		healthIcon.cameras = [camHUD];
		add(healthIcon);
	}

	function buildUI():Void
	{
		var tabs = [
			{name: "Character", label: 'Character'}
		];

		UI_box = new FlxUITabMenu(null, tabs, true);
		UI_box.resize(290, 400);
		UI_box.x = FlxG.width - 310;
		UI_box.y = 20;
		UI_box.cameras = [camHUD];
		add(UI_box);

		var tab_group = new FlxUI(null, UI_box);
		tab_group.name = "Character";

		var characters:Array<String> = CoolUtil.coolTextFile(Paths.txt('characterList'));

		#if sys
		if (FileSystem.exists('mods/characters'))
		{
			for (file in FileSystem.readDirectory('mods/characters'))
			{
				if (file.endsWith('.json'))
				{
					var charName = file.substr(0, file.length - 5);
					if (!characters.contains(charName))
						characters.push(charName);
				}
			}
		}
		if (FileSystem.exists('mods'))
		{
			for (folder in FileSystem.readDirectory('mods'))
			{
				var subCharDir = 'mods/' + folder + '/characters';
				if (FileSystem.isDirectory('mods/' + folder) && FileSystem.exists(subCharDir))
				{
					for (file in FileSystem.readDirectory(subCharDir))
					{
						if (file.endsWith('.json'))
						{
							var charName = file.substr(0, file.length - 5);
							if (!characters.contains(charName))
								characters.push(charName);
						}
					}
				}
			}
		}
		#end

		var charDropDown = new FlxUIDropDownMenu(10, 20, FlxUIDropDownMenu.makeStrIdLabelArray(characters, true), function(selected:String)
		{
			var nextChar = characters[Std.parseInt(selected)];
			isDad = !nextChar.startsWith('bf');
			if (check_isPlayer != null)
				check_isPlayer.checked = !isDad;
			spawnCharacter(nextChar);
			updateTexts();
			genBoyOffsets(true);
		});
		charDropDown.selectedLabel = daAnim;

		check_isPlayer = new FlxUICheckBox(10, 60, null, null, "Playable (Boyfriend)", 120);
		check_isPlayer.checked = !isDad;
		check_isPlayer.callback = function()
		{
			isDad = !check_isPlayer.checked;
			spawnCharacter(daAnim);
			updateTexts();
			genBoyOffsets(true);
		};

		check_flipX = new FlxUICheckBox(10, 90, null, null, "Flip X", 100);
		check_flipX.checked = char.flipX;
		check_flipX.callback = function()
		{
			char.flipX = check_flipX.checked;
			ghostChar.flipX = check_flipX.checked;
		};

		check_ghost = new FlxUICheckBox(10, 120, null, null, "Show Idle Ghost", 120);
		check_ghost.checked = true;
		check_ghost.callback = function()
		{
			ghostChar.visible = check_ghost.checked;
		};

		var colorLabel = new FlxText(10, 152, 0, "Health Bar Color (R / G / B):", 10);
		stepperR = new FlxUINumericStepper(10, 170, 5, char.healthColor.red, 0, 255, 0);
		stepperG = new FlxUINumericStepper(80, 170, 5, char.healthColor.green, 0, 255, 0);
		stepperB = new FlxUINumericStepper(150, 170, 5, char.healthColor.blue, 0, 255, 0);

		barColorPreview = new FlxSprite(225, 168).makeGraphic(48, 22, FlxColor.WHITE);
		barColorPreview.color = char.healthColor;

		var toggleIconBtn:FlxButton = new FlxButton(10, 210, "Toggle Icon", function()
		{
			if (healthIcon != null && healthIcon.animation.curAnim != null)
			{
				healthIcon.animation.curAnim.curFrame = (healthIcon.animation.curAnim.curFrame == 0) ? 1 : 0;
			}
		});

		var reloadCharsBtn:FlxButton = new FlxButton(140, 210, "Reload Char", function()
		{
			spawnCharacter(daAnim);
			updateTexts();
			genBoyOffsets(true);
		});

		var saveJsonBtn:FlxButton = new FlxButton(10, 255, "Save Char JSON", function()
		{
			saveCharacterJSON();
		});

		var saveBtn:FlxButton = new FlxButton(140, 255, "Save TXT", function()
		{
			saveOffsets();
		});

		tab_group.add(check_isPlayer);
		tab_group.add(check_flipX);
		tab_group.add(check_ghost);
		tab_group.add(colorLabel);
		tab_group.add(stepperR);
		tab_group.add(stepperG);
		tab_group.add(stepperB);
		tab_group.add(barColorPreview);
		tab_group.add(toggleIconBtn);
		tab_group.add(reloadCharsBtn);
		tab_group.add(saveJsonBtn);
		tab_group.add(saveBtn);
		tab_group.add(charDropDown);

		UI_box.addGroup(tab_group);
	}

	function saveCharacterJSON():Void
	{
		#if sys
		if (!FileSystem.exists('mods'))
			FileSystem.createDirectory('mods');
		if (!FileSystem.exists('mods/characters'))
			FileSystem.createDirectory('mods/characters');

		var savePath:String = Paths.mods('characters/' + daAnim + '.json');
		if (savePath == null)
			savePath = 'mods/characters/' + daAnim + '.json';

		var charObj:Dynamic = {
			image: (char.imageFile != '' ? char.imageFile : 'characters/' + daAnim),
			flip_x: char.flipX,
			antialiasing: char.antialiasing,
			scale: 1,
			healthbar_colors: [Std.int(stepperR.value), Std.int(stepperG.value), Std.int(stepperB.value)],
			animations: []
		};

		if (FileSystem.exists(savePath))
		{
			try
			{
				var existing:Dynamic = Json.parse(File.getContent(savePath));
				if (existing.image != null)
					charObj.image = existing.image;
				if (existing.scale != null)
					charObj.scale = existing.scale;
				if (existing.antialiasing != null)
					charObj.antialiasing = existing.antialiasing;
				if (existing.animations != null)
					charObj.animations = existing.animations;
			}
			catch (e:Dynamic) {}
		}

		var existingAnims:Array<Dynamic> = charObj.animations;
		var updatedAnims:Array<Dynamic> = [];

		for (anim in animList)
		{
			var off = char.animOffsets.get(anim);
			var foundEntry:Dynamic = null;
			for (ea in existingAnims)
			{
				if (ea.anim == anim)
				{
					foundEntry = ea;
					break;
				}
			}

			if (foundEntry != null)
			{
				foundEntry.offsets = [off[0], off[1]];
				updatedAnims.push(foundEntry);
			}
			else
			{
				updatedAnims.push({
					anim: anim,
					name: anim,
					fps: 24,
					loop: false,
					indices: [],
					offsets: [off[0], off[1]]
				});
			}
		}

		charObj.animations = updatedAnims;

		var formattedJson:String = Json.stringify(charObj, null, "\t");
		File.saveContent(savePath, formattedJson);
		textAnim.text = "SAVED JSON: " + savePath;
		#end
	}

	function saveOffsets():Void
	{
		#if sys
		var output:String = "// Offsets for " + daAnim + "\n";
		for (anim in animList)
		{
			var off = char.animOffsets.get(anim);
			output += 'addOffset("' + anim + '", ' + off[0] + ', ' + off[1] + ');\n';
		}
		File.saveContent(daAnim + "_offsets.txt", output);
		textAnim.text = "SAVED: " + daAnim + "_offsets.txt";
		#end
	}

	function genBoyOffsets(pushList:Bool = true):Void
	{
		if (pushList)
		{
			animList = [];
			curAnim = 0;
		}

		var daLoop:Int = 0;

		for (anim => offsets in char.animOffsets)
		{
			var text:FlxText = new FlxText(10, 50 + (20 * daLoop), 0, anim + ": " + offsets, 16);
			text.setBorderStyle(OUTLINE, FlxColor.BLACK, 1.5);
			text.scrollFactor.set();
			text.color = (daLoop == curAnim) ? FlxColor.YELLOW : FlxColor.WHITE;
			text.cameras = [camHUD];
			dumbTexts.add(text);

			if (pushList)
				animList.push(anim);

			daLoop++;
		}
	}

	function updateTexts():Void
	{
		dumbTexts.forEach(function(text:FlxText)
		{
			text.kill();
			dumbTexts.remove(text, true);
		});
		dumbTexts.clear();
	}

	override function update(elapsed:Float)
	{
		updateBarColorPreview();

		if (char.animation.curAnim != null && !textAnim.text.startsWith("SAVED"))
			textAnim.text = daAnim + " | Anim: " + char.animation.curAnim.name;

 		if (FlxG.keys.justPressed.ESCAPE)
		{
			FlxG.mouse.visible = false;
			if (fromMainMenu)
			{
				fromMainMenu = false;
				FlxG.switchState(new MainMenuState());
			}
			else if (PlayState.SONG != null)
			{
				FlxG.switchState(new PlayState());
			}
			else
			{
				FlxG.switchState(new MainMenuState());
			}
		} // BROOOOO

		if (FlxG.keys.justPressed.E)
			camGame.zoom += 0.15;
		if (FlxG.keys.justPressed.Q && camGame.zoom > 0.2)
			camGame.zoom -= 0.15;

		if (FlxG.keys.pressed.I || FlxG.keys.pressed.J || FlxG.keys.pressed.K || FlxG.keys.pressed.L)
		{
			if (FlxG.keys.pressed.I)
				camFollow.velocity.y = -180;
			else if (FlxG.keys.pressed.K)
				camFollow.velocity.y = 180;
			else
				camFollow.velocity.y = 0;

			if (FlxG.keys.pressed.J)
				camFollow.velocity.x = -180;
			else if (FlxG.keys.pressed.L)
				camFollow.velocity.x = 180;
			else
				camFollow.velocity.x = 0;
		}
		else
		{
			camFollow.velocity.set();
		}

		if (animList.length > 0)
		{
			if (FlxG.keys.justPressed.W)
				curAnim -= 1;
			if (FlxG.keys.justPressed.S)
				curAnim += 1;

			if (curAnim < 0)
				curAnim = animList.length - 1;
			if (curAnim >= animList.length)
				curAnim = 0;

			if (FlxG.keys.justPressed.S || FlxG.keys.justPressed.W || FlxG.keys.justPressed.SPACE)
			{
				char.playAnim(animList[curAnim], true);
				updateTexts();
				genBoyOffsets(false);
			}

			var upP = FlxG.keys.anyJustPressed([UP]);
			var rightP = FlxG.keys.anyJustPressed([RIGHT]);
			var downP = FlxG.keys.anyJustPressed([DOWN]);
			var leftP = FlxG.keys.anyJustPressed([LEFT]);

			var holdShift = FlxG.keys.pressed.SHIFT;
			var multiplier = holdShift ? 10 : 1;

			if (upP || rightP || downP || leftP)
			{
				if (upP)
					char.animOffsets.get(animList[curAnim])[1] += 1 * multiplier;
				if (downP)
					char.animOffsets.get(animList[curAnim])[1] -= 1 * multiplier;
				if (leftP)
					char.animOffsets.get(animList[curAnim])[0] += 1 * multiplier;
				if (rightP)
					char.animOffsets.get(animList[curAnim])[0] -= 1 * multiplier;

				updateTexts();
				genBoyOffsets(false);
				char.playAnim(animList[curAnim], true);
			}
		}

		super.update(elapsed);
	}
}
