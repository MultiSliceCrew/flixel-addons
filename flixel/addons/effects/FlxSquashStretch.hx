package flixel.addons.effects;

import flixel.FlxBasic;
import flixel.FlxSprite;

class FlxSquashStretch extends FlxBasic
{
	public var target(default, null):FlxSprite;
	public var baseScaleX:Float;
	public var baseScaleY:Float;
	public var stiffness:Float = 320;
	public var damping:Float = 14;
	public var preserveVolume:Bool = true;
	public var tiltAmount:Float = 0;
	public var maxStretch:Float = 0.6;

	var offset:Float = 0;
	var velocity:Float = 0;
	var tilt:Float = 0;
	var tiltVelocity:Float = 0;
	var baseAngle:Float;

	public function new(target:FlxSprite)
	{
		super();
		this.target = target;
		baseScaleX = target.scale.x;
		baseScaleY = target.scale.y;
		baseAngle = target.angle;
	}

	public function squash(amount:Float = 0.3):FlxSquashStretch
	{
		offset = -Math.abs(amount);
		velocity = 0;
		return this;
	}

	public function stretch(amount:Float = 0.3):FlxSquashStretch
	{
		offset = Math.abs(amount);
		velocity = 0;
		return this;
	}

	public function punch(impulse:Float = 6):FlxSquashStretch
	{
		velocity += impulse;
		return this;
	}

	public function wobble(degrees:Float = 12):FlxSquashStretch
	{
		tiltVelocity += degrees * 10;
		return this;
	}

	public function fromVelocity(vx:Float, vy:Float, sensitivity:Float = 0.0006):FlxSquashStretch
	{
		final speed = Math.sqrt(vx * vx + vy * vy);
		offset = Math.min(maxStretch, speed * sensitivity) * (Math.abs(vy) >= Math.abs(vx) ? 1 : -1);
		if (tiltAmount != 0)
			tilt = Math.max(-45, Math.min(45, vx * tiltAmount));
		return this;
	}

	public function rebase():FlxSquashStretch
	{
		baseScaleX = target.scale.x;
		baseScaleY = target.scale.y;
		baseAngle = target.angle;
		offset = velocity = tilt = tiltVelocity = 0;
		return this;
	}

	public function settle():FlxSquashStretch
	{
		offset = velocity = tilt = tiltVelocity = 0;
		apply();
		return this;
	}

	override public function update(elapsed:Float):Void
	{
		super.update(elapsed);
		if (target == null || !target.exists)
			return;

		final steps = Math.ceil(elapsed / (1 / 120));
		final dt = steps > 0 ? elapsed / steps : 0;
		for (_ in 0...steps)
		{
			velocity += (-stiffness * offset - damping * velocity) * dt;
			offset += velocity * dt;
			tiltVelocity += (-stiffness * tilt - damping * tiltVelocity) * dt;
			tilt += tiltVelocity * dt;
		}
		if (offset > maxStretch)
			offset = maxStretch;
		else if (offset < -maxStretch)
			offset = -maxStretch;
		apply();
	}

	function apply():Void
	{
		final sy = 1 + offset;
		final sx = preserveVolume ? 1 / Math.max(0.05, sy) : 1 - offset;
		target.scale.set(baseScaleX * sx, baseScaleY * sy);
		target.angle = baseAngle + tilt;
	}

	override public function destroy():Void
	{
		if (target != null && target.scale != null)
			target.scale.set(baseScaleX, baseScaleY);
		target = null;
		super.destroy();
	}
}
