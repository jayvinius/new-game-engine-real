@header package main
@header import sg "sokol/gfx"

@vs vs
layout(binding=0) uniform vs_params {
  mat4 mvp;
};
layout(location=0) in vec2 pos;

void main() {
    gl_Position = mvp * vec4(pos, 0.0, 1.0);
}
@end

@fs fs
layout(binding=1) uniform fs_params {
    vec4 color;
};
out vec4 frag_color;

void main() {
    frag_color = color;
}
@end

@program quad vs fs
