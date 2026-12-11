package flixel.addons.display;

import flixel.FlxG;
import flixel.FlxObject;
import flixel.group.FlxGroup.FlxTypedGroup;
import flixel.math.FlxPoint;

class FlxParallaxGroup<T:FlxObject> extends FlxTypedGroup<T>
{
	public var sway(default, null):FlxPoint = FlxPoint.get();
	public var swayTarget(default, null):FlxPoint = FlxPoint.get();
	public var swayStrength:Float = 40;
	public var swaySmoothing:Float = 6;
	public var followMouse:Bool = false;
	public var nearScroll:Float = 1;
	public var farScroll:Float = 0.1;

	var depths:haxe.ds.ObjectMap<T, Float> = new haxe.ds.ObjectMap();
	var basePositions:haxe.ds.ObjectMap<T, FlxPoint> = new haxe.ds.ObjectMap();

	public function new(maxSize:Int = 0)
	{
		super(maxSize);
	}

	public function addLayer(object:T, depth:Float):T
	{
		depth = depth < 0 ? 0 : (depth > 1 ? 1 : depth);
		add(object);
		depths.set(object, depth);
		basePositions.set(object, FlxPoint.get(object.x, object.y));
		applyScroll(object, depth);
		sortLayers();
		return object;
	}

	public function setDepth(object:T, depth:Float):Void
	{
		if (!depths.exists(object))
			return;
		depth = depth < 0 ? 0 : (depth > 1 ? 1 : depth);
		depths.set(object, depth);
		applyScroll(object, depth);
		sortLayers();
	}

	public function getDepth(object:T):Float
	{
		return depths.get(object) ?? 0;
	}

	public function setBasePosition(object:T, x:Float, y:Float):Void
	{
		final base = basePositions.get(object);
		if (base != null)
			base.set(x, y);
	}

	public function removeLayer(object:T, splice:Bool = true):T
	{
		depths.remove(object);
		basePositions.get(object)?.put();
		basePositions.remove(object);
		return remove(object, splice);
	}

	public function setSway(x:Float, y:Float):Void
	{
		swayTarget.set(x < -1 ? -1 : (x > 1 ? 1 : x), y < -1 ? -1 : (y > 1 ? 1 : y));
	}

	public function refreshScroll():Void
	{
		for (object => depth in depths)
			applyScroll(object, depth);
	}

	override public function update(elapsed:Float):Void
	{
		super.update(elapsed);

		#if FLX_MOUSE
		if (followMouse)
			setSway(FlxG.mouse.viewX / FlxG.width * 2 - 1, FlxG.mouse.viewY / FlxG.height * 2 - 1);
		#end

		final t = swaySmoothing <= 0 ? 1 : 1 - Math.exp(-swaySmoothing * elapsed);
		sway.x += (swayTarget.x - sway.x) * t;
		sway.y += (swayTarget.y - sway.y) * t;

		for (object => depth in depths)
		{
			final base = basePositions.get(object);
			if (base == null || !object.exists)
				continue;
			final factor = farScroll + (nearScroll - farScroll) * depth;
			object.x = base.x - sway.x * swayStrength * factor;
			object.y = base.y - sway.y * swayStrength * factor;
		}
	}

	function applyScroll(object:T, depth:Float):Void
	{
		final factor = farScroll + (nearScroll - farScroll) * depth;
		object.scrollFactor.set(factor, factor);
	}

	function sortLayers():Void
	{
		members.sort((a, b) ->
		{
			if (a == null || b == null)
				return a == null ? (b == null ? 0 : 1) : -1;
			final da = depths.get(a) ?? 0;
			final db = depths.get(b) ?? 0;
			return da < db ? -1 : (da > db ? 1 : 0);
		});
	}

	override public function destroy():Void
	{
		for (point in basePositions)
			point.put();
		basePositions.clear();
		depths.clear();
		sway.put();
		swayTarget.put();
		super.destroy();
	}
}
