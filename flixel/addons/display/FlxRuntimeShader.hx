package flixel.addons.display;

#if (nme || flash)
#if (FLX_NO_COVERAGE_TEST && !(doc_gen))
#error "FlxRuntimeShader isn't available with nme or flash."
#end
#else
import flixel.graphics.tile.FlxGraphicsShader;
import flixel.util.FlxStringUtil;
#if lime
import lime.utils.Float32Array;
#end
import openfl.display.BitmapData;
import openfl.display.ShaderInput;
import openfl.display.ShaderParameter;
import openfl.display.ShaderParameterType;

using StringTools;

/**
 * An wrapper for Flixel/OpenFL's shaders, which takes fragment and vertex source
 * in the constructor instead of using macros so it can be provided at runtime.
 * 
 * @author MasterEric
 * @author Mihai Alexandru (M.A. Jigsaw)
 * 
 * @see https://github.com/openfl/openfl/blob/develop/src/openfl/utils/_internal/ShaderMacro.hx
 * @see https://dixonary.co.uk/blog/shadertoy
 */
class FlxRuntimeShader extends FlxGraphicsShader
{
	/**
	 * Creates a `FlxRuntimeShader` with specified shader sources.
	 * If none is provided, it will use the default shader sources.
	 *
	 * @param fragmentSource The fragment shader source.
	 * @param vertexSource The vertex shader source.
	 * @param glslVersion The glsl version to use.
	 */
	public function new(?fragmentSource:String, ?vertexSource:String, ?glslVersion:String):Void
	{
		if (glslVersion != null)
			glVersion = glslVersion;
			
		glFragmentSource = fragmentSource != null && fragmentSource.length > 0 ? fragmentSource : glFragmentSourceRaw;
		
		glVertexSource = vertexSource != null && vertexSource.length > 0 ? vertexSource : glVertexSourceRaw;
		
		super();
	}

	/**
	 * Modify a float parameter of the shader.
	 *
	 * @param name The name of the parameter to modify.
	 * @param value The new value to use.
	 */
	public function setFloat(name:String, value:Float):Void
	{
		final shaderParameter:ShaderParameter<Float> = Reflect.field(data, name);

		if (shaderParameter == null)
		{
			warn('Shader float parameter "$name" not found.');
			return;
		}

		shaderParameter.value = [value];
	}

	/**
	 * Retrieve a float parameter of the shader.
	 *
	 * @param name The name of the parameter to retrieve.
	 */
	public function getFloat(name:String):Null<Float>
	{
		final shaderParameter:ShaderParameter<Float> = Reflect.field(data, name);

		if (shaderParameter == null)
		{
			warn('Shader float parameter "$name" not found.');
			return null;
		}

		return shaderParameter.value[0];
	}

	/**
	 * Modify a float array parameter of the shader.
	 *
	 * @param name The name of the parameter to modify.
	 * @param value The new value to use.
	 */
	public function setFloatArray(name:String, value:Array<Float>):Void
	{
		final shaderParameter:ShaderParameter<Float> = Reflect.field(data, name);

		if (shaderParameter == null)
		{
			warn('Shader float[] parameter "$name" not found.');
			return;
		}

		shaderParameter.value = value;
	}

	/**
	 * Retrieve a float array parameter of the shader.
	 *
	 * @param name The name of the parameter to retrieve.
	 */
	public function getFloatArray(name:String):Null<Array<Float>>
	{
		final shaderParameter:ShaderParameter<Float> = Reflect.field(data, name);

		if (shaderParameter == null)
		{
			warn('Shader float[] parameter "$name" not found.');
			return null;
		}

		return shaderParameter.value;
	}

	/**
	 * Modify an integer parameter of the shader.
	 *
	 * @param name The name of the parameter to modify.
	 * @param value The new value to use.
	 */
	public function setInt(name:String, value:Int):Void
	{
		final shaderParameter:ShaderParameter<Int> = Reflect.field(data, name);

		if (shaderParameter == null)
		{
			warn('Shader int parameter "$name" not found.');
			return;
		}

		shaderParameter.value = [value];
	}

	/**
	 * Retrieve an integer parameter of the shader.
	 *
	 * @param name The name of the parameter to retrieve.
	 */
	public function getInt(name:String):Null<Int>
	{
		final shaderParameter:ShaderParameter<Int> = Reflect.field(data, name);

		if (shaderParameter == null)
		{
			warn('Shader int parameter "$name" not found.');
			return null;
		}

		return shaderParameter.value[0];
	}

	/**
	 * Modify an integer array parameter of the shader.
	 *
	 * @param name The name of the parameter to modify.
	 * @param value The new value to use.
	 */
	public function setIntArray(name:String, value:Array<Int>):Void
	{
		final shaderParameter:ShaderParameter<Int> = Reflect.field(data, name);

		if (shaderParameter == null)
		{
			warn('Shader int[] parameter "$name" not found.');
			return;
		}

		shaderParameter.value = value;
	}

	/**
	 * Retrieve an integer array parameter of the shader.
	 *
	 * @param name The name of the parameter to retrieve.
	 */
	public function getIntArray(name:String):Null<Array<Int>>
	{
		final shaderParameter:ShaderParameter<Int> = Reflect.field(data, name);

		if (shaderParameter == null)
		{
			warn('Shader int[] parameter "$name" not found.');
			return null;
		}

		return shaderParameter.value;
	}

	/**
	 * Modify a bool parameter of the shader.
	 *
	 * @param name The name of the parameter to modify.
	 * @param value The new value to use.
	 */
	public function setBool(name:String, value:Bool):Void
	{
		final shaderParameter:ShaderParameter<Bool> = Reflect.field(data, name);

		if (shaderParameter == null)
		{
			warn('Shader bool parameter "$name" not found.');
			return;
		}

		shaderParameter.value = [value];
	}

	/**
	 * Retrieve a bool parameter of the shader.
	 *
	 * @param name The name of the parameter to retrieve.
	 */
	public function getBool(name:String):Null<Bool>
	{
		final shaderParameter:ShaderParameter<Bool> = Reflect.field(data, name);

		if (shaderParameter == null)
		{
			warn('Shader bool parameter "$name" not found.');
			return null;
		}

		return shaderParameter.value[0];
	}

	/**
	 * Modify a bool array parameter of the shader.
	 *
	 * @param name The name of the parameter to modify.
	 * @param value The new value to use.
	 */
	public function setBoolArray(name:String, value:Array<Bool>):Void
	{
		final shaderParameter:ShaderParameter<Bool> = Reflect.field(data, name);

		if (shaderParameter == null)
		{
			warn('Shader bool[] parameter "$name" not found.');
			return;
		}

		shaderParameter.value = value;
	}

	/**
	 * Retrieve a bool array parameter of the shader.
	 *
	 * @param name The name of the parameter to retrieve.
	 */
	public function getBoolArray(name:String):Null<Array<Bool>>
	{
		final shaderParameter:ShaderParameter<Bool> = Reflect.field(data, name);

		if (shaderParameter == null)
		{
			warn('Shader bool[] parameter "$name" not found.');
			return null;
		}

		return shaderParameter.value;
	}

	/**
	 * Modify a bitmap data input of the shader.
	 *
	 * @param name The name of the parameter to modify.
	 * @param value The new value to use.
	 */
	public function setBitmapData(name:String, value:BitmapData):Void
	{
		final shaderInput:ShaderInput<BitmapData> = Reflect.field(data, name);

		if (shaderInput == null)
		{
			warn('Shader sampler2D input "$name" not found.');
			return;
		}

		shaderInput.input = value;
	}

	/**
	 * Retrieve a bitmap data input of the shader.
	 *
	 * @param name The name of the parameter to retrieve.
	 * @return The value of the parameter.
	 */
	public function getBitmapData(name:String):Null<BitmapData>
	{
		final shaderInput:ShaderInput<BitmapData> = Reflect.field(data, name);

		if (shaderInput == null)
		{
			warn('Shader sampler2D input "$name" not found.');
			return null;
		}

		return shaderInput.input;
	}

	/**
	 * Convert the shader to a readable string name. Useful for debugging.
	 */
	public static var warnings:Bool = true;

	public var shaderTime(default, null):Float = 0;

	public function hasParameter(name:String):Bool
	{
		return name != null && Reflect.field(data, name) != null;
	}

	public function parameterType(name:String):Null<ShaderParameterType>
	{
		final field:Dynamic = name == null ? null : Reflect.field(data, name);
		if (field == null || Std.isOfType(field, ShaderInput))
			return null;
		return (field : ShaderParameter<Dynamic>).type;
	}

	public function isSampler(name:String):Bool
	{
		return name != null && Std.isOfType(Reflect.field(data, name), ShaderInput);
	}

	public function parameterNames():Array<String>
	{
		final names:Array<String> = [];
		for (field in Reflect.fields(data))
		{
			final value:Dynamic = Reflect.field(data, field);
			if (Std.isOfType(value, ShaderParameter) || Std.isOfType(value, ShaderInput))
				names.push(field);
		}
		names.sort((a, b) -> a < b ? -1 : (a > b ? 1 : 0));
		return names;
	}

	public function setValue(name:String, value:Dynamic):Bool
	{
		final field:Dynamic = name == null ? null : Reflect.field(data, name);
		if (field == null)
		{
			warn('Shader parameter "$name" not found.');
			return false;
		}
		if (Std.isOfType(field, ShaderInput))
		{
			if (value != null && !Std.isOfType(value, BitmapData))
				return false;
			(field : ShaderInput<BitmapData>).input = value;
			return true;
		}
		final parameter:ShaderParameter<Dynamic> = field;
		final values:Array<Dynamic> = Std.isOfType(value, Array) ? value : [value];
		switch (parameter.type)
		{
			case BOOL | BOOL2 | BOOL3 | BOOL4:
				parameter.value = [for (item in values) toBool(item)];
			case INT | INT2 | INT3 | INT4:
				parameter.value = [for (item in values) Std.int(toFloat(item))];
			default:
				parameter.value = [for (item in values) toFloat(item)];
		}
		return true;
	}

	public function getValue(name:String):Dynamic
	{
		final field:Dynamic = name == null ? null : Reflect.field(data, name);
		if (field == null)
			return null;
		if (Std.isOfType(field, ShaderInput))
			return (field : ShaderInput<BitmapData>).input;
		final values:Null<Array<Dynamic>> = (field : ShaderParameter<Dynamic>).value;
		if (values == null)
			return null;
		return values.length == 1 ? values[0] : values;
	}

	public function setColor(name:String, color:flixel.util.FlxColor):Bool
	{
		final type:Null<ShaderParameterType> = parameterType(name);
		if (type == null)
			return false;
		final rgba:Array<Float> = [color.redFloat, color.greenFloat, color.blueFloat, color.alphaFloat];
		return setValue(name, type == FLOAT3 ? rgba.slice(0, 3) : rgba);
	}

	public function setVector(name:String, x:Float, y:Float, ?z:Float, ?w:Float):Bool
	{
		final values:Array<Float> = [x, y];
		if (z != null)
			values.push(z);
		if (w != null)
			values.push(w);
		return setValue(name, values);
	}

	public function setValues(values:Dynamic):Void
	{
		if (values == null)
			return;
		for (field in Reflect.fields(values))
			setValue(field, Reflect.field(values, field));
	}

	public function advanceTime(elapsed:Float, name:String = 'iTime'):Float
	{
		shaderTime += elapsed;
		if (hasParameter(name))
			setValue(name, shaderTime);
		return shaderTime;
	}

	public function resetTime(name:String = 'iTime'):Void
	{
		shaderTime = 0;
		if (hasParameter(name))
			setValue(name, 0.0);
	}

	public function copy():FlxRuntimeShader
	{
		final shader:FlxRuntimeShader = new FlxRuntimeShader(__glFragmentSource, __glVertexSource);
		for (name in parameterNames())
		{
			final value:Dynamic = getValue(name);
			if (value != null && shader.hasParameter(name))
				shader.setValue(name, value);
		}
		return shader;
	}

	static function toFloat(value:Dynamic):Float
	{
		if (value == null)
			return 0;
		if (Std.isOfType(value, Bool))
			return value ? 1 : 0;
		if (Std.isOfType(value, String))
		{
			final parsed:Float = Std.parseFloat(value);
			return Math.isNaN(parsed) ? 0 : parsed;
		}
		return value;
	}

	static function toBool(value:Dynamic):Bool
	{
		if (value == null)
			return false;
		if (Std.isOfType(value, Bool))
			return value;
		if (Std.isOfType(value, String))
			return value == 'true' || value == '1';
		return toFloat(value) != 0;
	}

	static inline function warn(message:String):Void
	{
		if (warnings)
			trace('[WARN] $message');
	}

	public static var lastError(default, null):Null<String> = null;

	@:access(openfl.display.Shader)
	@:access(openfl.display3D.Context3D)
	public function check():Null<String>
	{
		var context = flixel.FlxG.stage != null ? flixel.FlxG.stage.context3D : null;
		if (context == null && __context == null)
			return null;
		var error:Null<String> = null;
		var previous = openfl.display.Shader.onCompileError;
		openfl.display.Shader.onCompileError = (shader, type, message) -> {
			if (shader == this)
			{
				error = message;
				return true;
			}
			return previous != null && previous(shader, type, message);
		};
		try
		{
			if (__context == null)
				__context = context;
			__glSourceDirty = true;
			program = null;
			__init();
		}
		catch (e:Dynamic)
		{
			if (error == null)
				error = Std.string(e);
		}
		openfl.display.Shader.onCompileError = previous;
		return error;
	}

	public static function create(?fragmentSource:String, ?vertexSource:String, fixSource:Bool = true):Null<FlxRuntimeShader>
	{
		lastError = null;
		var shader:Null<FlxRuntimeShader> = null;
		try
		{
			shader = new FlxRuntimeShader(fragmentSource, vertexSource);
			lastError = shader.check();
		}
		catch (e:Dynamic)
		{
			lastError = Std.string(e);
		}
		if (lastError == null && shader != null)
			return shader;
		if (!fixSource || fragmentSource == null)
			return null;
		var fixed:String = FlxShaderSource.fix(fragmentSource);
		if (fixed == fragmentSource)
			return null;
		var firstError:Null<String> = lastError;
		try
		{
			shader = new FlxRuntimeShader(fixed, vertexSource);
			lastError = shader.check();
		}
		catch (e:Dynamic)
		{
			lastError = Std.string(e);
		}
		if (lastError == null)
			return shader;
		lastError = firstError + '\n' + lastError;
		return null;
	}

	public function toString():String
	{
		return 'FlxRuntimeShader';
	}

	static final MUL_CALL:EReg = ~/(^|[^A-Za-z0-9_.])mul\s*\(/;
	static final MUL_DECLARED:EReg = ~/(^|[^A-Za-z0-9_])(void|float|int|bool|[bi]?vec[234]|mat[234](x[234])?)\s+mul\s*\(|#define\s+mul\b/;
	static inline final MUL_DEFINE:String = "#define mul(a, b) ((a) * (b))";

	public static function addCompatDefines(source:String):String
	{
		if (source == null || !MUL_CALL.match(source) || MUL_DECLARED.match(source))
			return source;
		if (source.indexOf("#pragma header") != -1)
			return source.replace("#pragma header", "#pragma header\n" + MUL_DEFINE);
		final lines:Array<String> = source.split("\n");
		var insertAt:Int = 0;
		for (i in 0...lines.length)
		{
			final line:String = lines[i].trim();
			if (line.startsWith("#version") || line.startsWith("#extension"))
				insertAt = i + 1;
		}
		lines.insert(insertAt, MUL_DEFINE);
		return lines.join("\n");
	}

	@:noCompletion
	private override function set_glFragmentSource(value:String):String
	{
		if (value != null)
			value = addCompatDefines(value).replace("#pragma header", glFragmentHeaderRaw).replace("#pragma body", glFragmentBodyRaw);
			
		if (value != __glFragmentSource)
			__glSourceDirty = true;

		return __glFragmentSource = value;
	}

	@:noCompletion
	private override function set_glVertexSource(value:String):String
	{
		if (value != null)
			value = value.replace("#pragma header", glVertexHeaderRaw).replace("#pragma body", glVertexBodyRaw);
			
		if (value != __glVertexSource)
			__glSourceDirty = true;

		return __glVertexSource = value;
	}
}
#end
