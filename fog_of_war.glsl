#version 330 core
@vs vs
in vec3 position;

out vec4 aPos;

void main() {
	gl_Position = vec4(position, 1.0);
	aPos.xy = position.xy;
}
@end

@fs fs

uniform fs_params {
	vec2 iResolution;
	vec2 pos;
	float radius;
};

in vec4 aPos;

out vec4 FragColor;

void main() {
	vec2 uv = aPos.xy;
	uv.x *= iResolution.x / iResolution.y;

	if (length(uv.xy - pos) <= radius){
		FragColor = vec4(0, 0, 1, 1);
	} else{
		FragColor = vec4(uv.xy/2 + 0.5, 0, 1);
	}
}

@end

@program uniforms vs fs