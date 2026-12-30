package;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.group.FlxGroup.FlxTypedGroup;
import flixel.util.FlxColor;

class SnowEffect extends FlxTypedGroup<FlxSprite>
{
	var speedsY:Array<Float> = [];
	var speedsX:Array<Float> = [];
	var offsets:Array<Float> = [];
	var timer:Float = 0;

	public function new(amount:Int = 55)
	{
		super();

		if (FlxG.save.data.snowEffect == null)
			FlxG.save.data.snowEffect = true;

		for (i in 0...amount)
		{
			var size:Int = FlxG.random.int(3, 7);
			var flake:FlxSprite = new FlxSprite(FlxG.random.float(0, FlxG.width), FlxG.random.float(-FlxG.height, FlxG.height));
			flake.makeGraphic(size, size, FlxColor.WHITE);
			flake.alpha = FlxG.random.float(0.35, 0.85);
			flake.scrollFactor.set();
			add(flake);

			speedsY.push(FlxG.random.float(45, 115));
			speedsX.push(FlxG.random.float(-18, 18));
			offsets.push(FlxG.random.float(0, 6.28));
		}

		visible = FlxG.save.data.snowEffect;
	}

	override public function update(elapsed:Float):Void
	{
		visible = (FlxG.save.data.snowEffect != false);
		if (!visible)
			return;

		timer += elapsed;
		for (i in 0...members.length)
		{
			var flake:FlxSprite = members[i];
			if (flake != null)
			{
				flake.y += speedsY[i] * elapsed;
				flake.x += (speedsX[i] + Math.sin(timer * 2 + offsets[i]) * 22) * elapsed;

				if (flake.y > FlxG.height + 10)
				{
					flake.y = -10;
					flake.x = FlxG.random.float(0, FlxG.width);
				}
				if (flake.x < -10)
					flake.x = FlxG.width + 10;
				else if (flake.x > FlxG.width + 10)
					flake.x = -10;
			}
		}

		super.update(elapsed);
	}
}
