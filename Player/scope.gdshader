shader_type spatial;

// render_mode unshaded rakha hai taaki scope par andhera na ho
render_mode unshaded, cull_disabled, depth_draw_opaque;

// Yahan hum apna SubViewport texture daalenge
uniform sampler2D viewport_texture : source_color, filter_linear_mipmap;

// Scope ki settings
uniform float scope_radius = 0.5; // Kitna gol hoga
uniform float border_thickness = 0.02; // Black border ki motai
uniform vec4 border_color : source_color = vec4(0.0, 0.0, 0.0, 1.0); // Border ka rang

// Crosshair settings
uniform float crosshair_thickness = 0.005; // Crosshair line ki motai
uniform float crosshair_length = 0.1;      // Crosshair line ki lambaai (0.0 se 0.5 tak)
uniform vec4 crosshair_color : source_color = vec4(1.0, 0.0, 0.0, 1.0); // Crosshair ka rang (Default Red)

void fragment() {
	// UV ke center (0.5, 0.5) se doori (distance) nikalte hain
	float dist = distance(UV, vec2(0.5, 0.5));
	
	// Viewport ka original output lete hain
	vec4 tex_color = texture(viewport_texture, UV);
	
	// Center se offset calculate karo crosshair ke liye
	vec2 center_offset = abs(UV - vec2(0.5, 0.5));
	
	// Check karo ki kya current pixel crosshair ki line par hai
	bool on_crosshair = false;
	
	// Vertical line (X-axis offset kam hona chahiye, Y-axis offset length ke andar)
	if (center_offset.x < crosshair_thickness && center_offset.y < crosshair_length) {
		on_crosshair = true;
	}
	// Horizontal line (Y-axis offset kam hona chahiye, X-axis offset length ke andar)
	else if (center_offset.y < crosshair_thickness && center_offset.x < crosshair_length) {
		on_crosshair = true;
	}
	
	// Render logic
	if (dist > scope_radius) {
		// Agar pixel center se scope_radius se zyada door hai, toh usko transparent kar do (Corners cut)
		ALPHA = 0.0;
	} 
	else if (dist > scope_radius - border_thickness) {
		// Kinaron par black sniper border banao
		ALBEDO = border_color.rgb;
		ALPHA = border_color.a;
	} 
	else if (on_crosshair) {
		// Crosshair draw karo
		ALBEDO = crosshair_color.rgb;
		ALPHA = crosshair_color.a;
	}
	else {
		// Beech mein Subviewport ka actual render dikhao
		ALBEDO = tex_color.rgb;
		ALPHA = tex_color.a;
	}
}
