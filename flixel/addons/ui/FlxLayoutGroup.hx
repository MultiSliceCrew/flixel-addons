package flixel.addons.ui;

import flixel.FlxObject;
import flixel.group.FlxGroup.FlxTypedGroup;
import flixel.tweens.FlxEase.EaseFunction;
import flixel.tweens.FlxTween;

enum FlxLayoutDirection
{
	HORIZONTAL;
	VERTICAL;
	GRID(columns:Int);
}

enum FlxLayoutAlign
{
	START;
	CENTER;
	END;
}

class FlxLayoutGroup<T:FlxObject> extends FlxTypedGroup<T>
{
	public var x(default, set):Float;
	public var y(default, set):Float;
	public var direction(default, set):FlxLayoutDirection;
	public var spacing(default, set):Float;
	public var lineSpacing(default, set):Float;
	public var align(default, set):FlxLayoutAlign = START;
	public var crossAlign(default, set):FlxLayoutAlign = START;
	public var includeHidden(default, set):Bool = false;
	public var autoLayout:Bool = true;
	public var contentWidth(default, null):Float = 0;
	public var contentHeight(default, null):Float = 0;
	public var wrapSize(default, set):Float = 0;

	var tweens:Array<FlxTween> = [];

	public function new(x:Float = 0, y:Float = 0, ?direction:FlxLayoutDirection, spacing:Float = 8, lineSpacing:Float = 8)
	{
		super();
		this.x = x;
		this.y = y;
		this.direction = direction ?? VERTICAL;
		this.spacing = spacing;
		this.lineSpacing = lineSpacing;
	}

	override public function add(object:T):T
	{
		final result = super.add(object);
		relayout();
		return result;
	}

	override public function insert(position:Int, object:T):T
	{
		final result = super.insert(position, object);
		relayout();
		return result;
	}

	override public function remove(object:T, splice:Bool = false):T
	{
		final result = super.remove(object, true);
		relayout();
		return result;
	}

	public function layout():Void
	{
		applyLayout(null, null);
	}

	public function animateLayout(duration:Float = 0.25, ?ease:EaseFunction):Void
	{
		applyLayout(duration, ease);
	}

	function visibleItems():Array<T>
	{
		return [for (m in members) if (m != null && m.exists && (includeHidden || m.visible)) m];
	}

	function applyLayout(duration:Null<Float>, ease:Null<EaseFunction>):Void
	{
		for (tween in tweens)
			tween.cancel();
		tweens.resize(0);

		final items = visibleItems();
		final positions:Array<Array<Float>> = [];
		contentWidth = 0;
		contentHeight = 0;

		switch (direction)
		{
			case GRID(columns):
				final cols = columns < 1 ? 1 : columns;
				final colWidths:Array<Float> = [for (_ in 0...cols) 0];
				final rowHeights:Array<Float> = [];
				for (i in 0...items.length)
				{
					final c = i % cols;
					final r = Std.int(i / cols);
					if (items[i].width > colWidths[c])
						colWidths[c] = items[i].width;
					if (rowHeights.length <= r)
						rowHeights.push(0);
					if (items[i].height > rowHeights[r])
						rowHeights[r] = items[i].height;
				}
				for (i in 0...items.length)
				{
					final c = i % cols;
					final r = Std.int(i / cols);
					var px = 0.0;
					for (k in 0...c)
						px += colWidths[k] + spacing;
					var py = 0.0;
					for (k in 0...r)
						py += rowHeights[k] + lineSpacing;
					px += alignOffset(colWidths[c], items[i].width, align);
					py += alignOffset(rowHeights[r], items[i].height, crossAlign);
					positions.push([px, py]);
				}
				for (k in 0...colWidths.length)
					contentWidth += colWidths[k] + (k > 0 ? spacing : 0);
				for (k in 0...rowHeights.length)
					contentHeight += rowHeights[k] + (k > 0 ? lineSpacing : 0);

			case HORIZONTAL | VERTICAL:
				final horizontal = direction.match(HORIZONTAL);
				final lines:Array<Array<Int>> = [[]];
				final lineMain:Array<Float> = [0];
				final lineCross:Array<Float> = [0];
				for (i in 0...items.length)
				{
					final main = horizontal ? items[i].width : items[i].height;
					final cross = horizontal ? items[i].height : items[i].width;
					var l = lines.length - 1;
					final needed = lineMain[l] + (lines[l].length > 0 ? spacing : 0) + main;
					if (wrapSize > 0 && lines[l].length > 0 && needed > wrapSize)
					{
						lines.push([]);
						lineMain.push(0);
						lineCross.push(0);
						l++;
					}
					lineMain[l] += (lines[l].length > 0 ? spacing : 0) + main;
					if (cross > lineCross[l])
						lineCross[l] = cross;
					lines[l].push(i);
				}
				var widest = 0.0;
				for (m in lineMain)
					if (m > widest)
						widest = m;
				for (i in 0...items.length)
					positions.push([0, 0]);
				var crossPos = 0.0;
				for (l in 0...lines.length)
				{
					var mainPos = alignOffset(widest, lineMain[l], align);
					for (i in lines[l])
					{
						final item = items[i];
						final main = horizontal ? item.width : item.height;
						final cross = horizontal ? item.height : item.width;
						final c = crossPos + alignOffset(lineCross[l], cross, crossAlign);
						positions[i] = horizontal ? [mainPos, c] : [c, mainPos];
						mainPos += main + spacing;
					}
					crossPos += lineCross[l] + (l < lines.length - 1 ? lineSpacing : 0);
				}
				contentWidth = horizontal ? widest : crossPos;
				contentHeight = horizontal ? crossPos : widest;
		}

		for (i in 0...items.length)
		{
			final item = items[i];
			final tx = x + positions[i][0];
			final ty = y + positions[i][1];
			if (duration != null && duration > 0)
				tweens.push(FlxTween.tween(item, {x: tx, y: ty}, duration, {ease: ease}));
			else
				item.setPosition(tx, ty);
		}
	}

	static inline function alignOffset(space:Float, size:Float, align:FlxLayoutAlign):Float
	{
		return switch (align)
		{
			case START: 0;
			case CENTER: (space - size) / 2;
			case END: space - size;
		}
	}

	function relayout():Void
	{
		if (autoLayout && members != null && direction != null)
			layout();
	}

	function set_x(v:Float):Float
	{
		x = v;
		relayout();
		return v;
	}

	function set_y(v:Float):Float
	{
		y = v;
		relayout();
		return v;
	}

	function set_direction(v:FlxLayoutDirection):FlxLayoutDirection
	{
		direction = v;
		relayout();
		return v;
	}

	function set_spacing(v:Float):Float
	{
		spacing = v;
		relayout();
		return v;
	}

	function set_lineSpacing(v:Float):Float
	{
		lineSpacing = v;
		relayout();
		return v;
	}

	function set_align(v:FlxLayoutAlign):FlxLayoutAlign
	{
		align = v;
		relayout();
		return v;
	}

	function set_crossAlign(v:FlxLayoutAlign):FlxLayoutAlign
	{
		crossAlign = v;
		relayout();
		return v;
	}

	function set_includeHidden(v:Bool):Bool
	{
		includeHidden = v;
		relayout();
		return v;
	}

	function set_wrapSize(v:Float):Float
	{
		wrapSize = v;
		relayout();
		return v;
	}

	override public function destroy():Void
	{
		for (tween in tweens)
			tween.cancel();
		tweens = null;
		super.destroy();
	}
}
