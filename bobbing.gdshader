shader_type canvas_item;

uniform float bobbing_length = 1; // Ratio of the bobbing height to the original vertex position.
uniform float bobbing_speed = 1.5; // Time in seconds for one full bobbing cycle.

void vertex() {
	// Called for every vertex of the mesh.

	// Calculate the bobbing offset using a sine wave based on time
	float offset = sin(TIME * (2.0 * PI / bobbing_speed)) * bobbing_length;
	// Apply the offset to the vertex position
	VERTEX.y += offset;
}

// void fragment() {
// 	// Called for every pixel the material is visible on.
// }

//void light() {
//	// Called for every pixel for every light affecting the material.
//	// Uncomment to replace the default light processing function with this one.
//}
