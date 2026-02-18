shader_type canvas_item;
uniform float is_enabled = 0.0;

void fragment() {
	COLOR = texture(TEXTURE, UV);
	if ( is_enabled == 1.0)
	{
	COLOR.y = 1.0;
	COLOR.s = 1.0;
	COLOR.b = 1.0;}
	else
	{COLOR = texture(TEXTURE, UV);}
	}