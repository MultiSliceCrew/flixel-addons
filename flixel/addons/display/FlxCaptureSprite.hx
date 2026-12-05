package flixel.addons.display;

import flixel.FlxCamera;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.graphics.FlxGraphic;
import flixel.math.FlxPoint;
import flixel.math.FlxRect;
import flixel.util.FlxDestroyUtil;
import openfl.display.BitmapData;
import openfl.geom.Matrix;

/**
 * A sprite that shows a live copy of another sprite, drawn into its own bitmap every time `capture()` runs.
 * Anything that draws through a camera works, including texture atlas animations, so the copy can be used
 * where a plain bitmap is needed, like shaders on the whole sprite or 3D renderers.
 *
 * The copy stays on the target's world position. The target can stay hidden, it is drawn for the capture anyway.
 */
@:access(flixel.FlxCamera)
@:access(flixel.FlxBasic)
class FlxCaptureSprite extends FlxSprite
{
	/**
	 * The sprite to copy.
	 */
	public var target:Null<FlxSprite>;

	/**
	 * Transparent pixels kept around the copy, so filtering does not cut the edges.
	 */
	public var padding:Int = 2;

	/**
	 * The biggest size of the copy, in pixels.
	 */
	public var maxSize:Int = 4096;

	/**
	 * Whether `update()` captures the target. Turn it off to call `capture()` yourself at a better moment, like right before drawing.
	 */
	public var autoCapture:Bool = true;

	/**
	 * The bounds of the target in the last capture, in world space.
	 */
	public var targetBounds(default, null):FlxRect = FlxRect.get();

	var _captureCamera:FlxCamera;
	var _buffer:Null<BitmapData>;
	var _bounds:FlxRect = FlxRect.get();
	var _scrollFactor:FlxPoint = FlxPoint.get();
	var _captureMatrix:Matrix = new Matrix();

	public function new(?target:FlxSprite)
	{
		super();
		this.target = target;
		_captureCamera = new FlxCamera(0, 0, 1, 1);
		_captureCamera.bgColor = 0x00000000;
		_captureCamera.antialiasing = true;
	}

	override public function update(elapsed:Float):Void
	{
		super.update(elapsed);
		if (autoCapture)
			capture();
	}

	/**
	 * Draws the target into this sprite's bitmap.
	 * @return False when there was nothing to draw.
	 */
	public function capture():Bool
	{
		if (target == null || !target.exists || !FlxG.renderTile)
			return false;

		final wasVisible:Bool = target.visible;
		final oldCameras:Null<Array<FlxCamera>> = target._cameras;
		target.scrollFactor.copyTo(_scrollFactor);
		target.visible = true;
		target.scrollFactor.set(1, 1);
		target._cameras = [_captureCamera];

		_captureCamera.zoom = 1;
		_captureCamera.scroll.set(0, 0);
		target.getScreenBounds(_bounds, _captureCamera);

		var drawn:Bool = false;
		if (_bounds.width >= 1 && _bounds.height >= 1 && Math.isFinite(_bounds.width) && Math.isFinite(_bounds.height))
		{
			final width:Int = Std.int(Math.min(maxSize, Math.ceil(_bounds.width) + padding * 2));
			final height:Int = Std.int(Math.min(maxSize, Math.ceil(_bounds.height) + padding * 2));
			ensureBuffer(width, height);

			if (_captureCamera.width != _buffer.width || _captureCamera.height != _buffer.height)
				_captureCamera.setSize(_buffer.width, _buffer.height);
			_captureCamera.scroll.set(Math.floor(_bounds.x) - padding, Math.floor(_bounds.y) - padding);
			_captureCamera.clearDrawStack();
			_captureCamera.canvas.graphics.clear();

			target.draw();
			_captureCamera.render();

			_buffer.fillRect(_buffer.rect, 0x00000000);
			_captureMatrix.identity();
			_buffer.draw(_captureCamera.canvas, _captureMatrix, null, null, null, antialiasing);
			_captureCamera.clearDrawStack();
			_captureCamera.canvas.graphics.clear();

			x = Math.floor(_bounds.x) - padding;
			y = Math.floor(_bounds.y) - padding;
			targetBounds.copyFrom(_bounds);
			drawn = true;
		}

		target._cameras = oldCameras;
		target.scrollFactor.copyFrom(_scrollFactor);
		target.visible = wasVisible;
		return drawn;
	}

	function ensureBuffer(width:Int, height:Int):Void
	{
		if (_buffer != null && _buffer.width >= width && _buffer.height >= height)
			return;
		final newWidth:Int = Std.int(Math.min(maxSize, Math.max(width, _buffer?.width ?? 0)));
		final newHeight:Int = Std.int(Math.min(maxSize, Math.max(height, _buffer?.height ?? 0)));
		final old:Null<FlxGraphic> = graphic;
		_buffer = new BitmapData(newWidth, newHeight, true, 0x00000000);
		final created:FlxGraphic = FlxGraphic.fromBitmapData(_buffer, false, null, false);
		created.destroyOnNoUse = true;
		loadGraphic(created);
		if (old != null && old != created && old.useCount <= 0)
			FlxG.bitmap.remove(old);
	}

	override public function destroy():Void
	{
		target = null;
		_captureCamera?.destroy();
		_captureCamera = null;
		_buffer = null;
		targetBounds = FlxDestroyUtil.put(targetBounds);
		_bounds = FlxDestroyUtil.put(_bounds);
		_scrollFactor = FlxDestroyUtil.put(_scrollFactor);
		_captureMatrix = null;
		super.destroy();
	}
}
