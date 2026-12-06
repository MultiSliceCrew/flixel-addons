package flixel.addons.display;

using StringTools;

class FlxShaderSource
{
	static final VERSION_LINE = ~/^[ \t]*#version[^\n]*\n?/gm;
	static final PRECISION_LINE = ~/^[ \t]*precision\s+(lowp|mediump|highp)\s+float\s*;[ \t]*\n?/gm;
	static final OUT_COLOR = ~/^[ \t]*(layout\s*\([^)]*\)\s*)?out\s+(lowp\s+|mediump\s+|highp\s+)?vec4\s+([A-Za-z_][A-Za-z0-9_]*)\s*;[ \t]*\n?/m;
	static final TEXTURE_CALL = ~/(^|[^A-Za-z0-9_.])texture\s*\(/g;
	static final FLOAT_INT = ~/(\bfloat\s+[A-Za-z_][A-Za-z0-9_]*\s*=\s*-?)(\d+)(\s*[;,)])/g;
	static final MAIN_IMAGE = ~/void\s+mainImage\s*\(/;
	static final MAIN = ~/void\s+main\s*\(\s*(void)?\s*\)/;

	public static var lastFixes(default, null):Array<String> = [];

	public static function fix(source:String):String
	{
		lastFixes = [];
		if (source == null)
			return source;
		var result:String = source.replace('\r\n', '\n');

		if (VERSION_LINE.match(result))
		{
			result = VERSION_LINE.replace(result, '');
			lastFixes.push('removed #version');
		}

		if (PRECISION_LINE.match(result))
		{
			result = PRECISION_LINE.replace(result, '');
			lastFixes.push('removed precision line');
		}

		if (OUT_COLOR.match(result))
		{
			var name:String = OUT_COLOR.matched(3);
			result = OUT_COLOR.replace(result, '');
			if (name != 'gl_FragColor')
				result = '#define $name gl_FragColor\n' + result;
			lastFixes.push('out $name to gl_FragColor');
		}

		var shadertoy:Bool = isShadertoy(result);
		if (shadertoy)
		{
			result = shadertoyHeader(result) + result + shadertoyMain();
			lastFixes.push('Shadertoy mainImage wrapper');
		}

		if (TEXTURE_CALL.match(result))
		{
			result = TEXTURE_CALL.map(result, reg -> reg.matched(1) + 'flixel_texture2D(');
			lastFixes.push('texture() to flixel_texture2D()');
		}

		var floats:Int = 0;
		result = FLOAT_INT.map(result, reg -> {
			floats++;
			return reg.matched(1) + reg.matched(2) + '.0' + reg.matched(3);
		});
		if (floats > 0)
			lastFixes.push('$floats integer literals given to floats');

		if (result.indexOf('#pragma header') < 0 && result.indexOf('openfl_TextureCoordv') < 0 && result.indexOf('flixel_texture2D') >= 0)
		{
			result = '#pragma header\n' + result;
			lastFixes.push('added #pragma header');
		}

		return result;
	}

	public static function isShadertoy(source:String):Bool
	{
		return source != null && MAIN_IMAGE.match(source) && !MAIN.match(source);
	}

	public static function uniforms(source:String):Array<String>
	{
		var result:Array<String> = [];
		var declaration = ~/uniform\s+(lowp\s+|mediump\s+|highp\s+)?[A-Za-z0-9_]+\s+([A-Za-z_][A-Za-z0-9_]*)/g;
		var rest:String = source;
		while (declaration.match(rest))
		{
			result.push(declaration.matched(2));
			rest = declaration.matchedRight();
		}
		return result;
	}

	static function shadertoyHeader(source:String):String
	{
		var declared:Array<String> = uniforms(source);
		var lines:Array<String> = ['#pragma header'];
		if (!declared.contains('iTime'))
			lines.push('uniform float iTime;');
		if (!declared.contains('iTimeDelta'))
			lines.push('uniform float iTimeDelta;');
		if (!declared.contains('iFrame'))
			lines.push('uniform int iFrame;');
		if (!declared.contains('iMouse'))
			lines.push('uniform vec4 iMouse;');
		if (!declared.contains('iResolution'))
			lines.push('#define iResolution vec3(openfl_TextureSize, 0.0)');
		if (!declared.contains('iChannel0'))
			lines.push('#define iChannel0 bitmap');
		return lines.join('\n') + '\n';
	}

	static function shadertoyMain():String
	{
		return '\nvoid main()\n{\n\tvec4 color = vec4(0.0);\n\tmainImage(color, openfl_TextureCoordv * openfl_TextureSize);\n\tgl_FragColor = color * openfl_Alphav;\n}\n';
	}
}
