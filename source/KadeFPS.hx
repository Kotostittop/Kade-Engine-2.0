package;

import openfl.events.Event;
import openfl.system.System;
import openfl.text.TextField;
import openfl.text.TextFormat;
import openfl.Lib;

class KadeFPS extends TextField
{
	public var currentFPS:Int;
	private var cacheCount:Int;
	private var currentTime:Float;
	private var times:Array<Float>;
	private var peakMemory:Float = 0;

	public function new(x:Float = 10, y:Float = 3, color:Int = 0xFFFFFF)
	{
		super();

		this.x = x;
		this.y = y;

		currentFPS = 0;
		selectable = false;
		mouseEnabled = false;
		defaultTextFormat = new TextFormat("_sans", 14, color, true);
		autoSize = LEFT;
		multiline = true;
		text = "FPS: 0";

		cacheCount = 0;
		currentTime = 0;
		times = [];

		addEventListener(Event.ENTER_FRAME, onEnterFrame);
	}

	private function onEnterFrame(e:Event):Void
	{
		var now:Float = Lib.getTimer();
		times.push(now);

		while (times[0] < now - 1000)
		{
			times.shift();
		}

		var currentCount:Int = times.length;
		currentFPS = Math.round((currentCount + cacheCount) / 2);

		if (currentCount != cacheCount)
		{
                        var rawMem:UInt = cast System.totalMemory;
			var mem:Float = Math.round((rawMem / 1024 / 1024) * 10) / 10;
			if (mem > peakMemory)
				peakMemory = mem;

			text = "FPS: " + currentFPS
				+ "\nRAM: " + mem + " MB (Peak: " + peakMemory + " MB)"
				+ "\nKade Engine UPDATE";

			// Red warning color if FPS drops below 30
			if (currentFPS < 30)
				textColor = 0xFFFF3333;
			else
				textColor = 0xFFFFFFFF;
		}

		cacheCount = currentCount;
	}
}
