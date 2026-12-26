shader_type canvas_item;

uniform float fill = 1.0;
uniform float rainfall = 1.0;
uniform float seed = 0.0;
uniform vec2 extent = vec2(1.0);
uniform vec2 step_at = vec2(0.0);
uniform float step_age = 2.0;

float ring(vec2 p, float t, float r) {
	float d = length(p * vec2(1., 2.)) - r*t;
	return (1.0-smoothstep(0.4,1.5,abs(d))) * (1.0-t);
}

void fragment() {
	vec2 xy = floor(UV*extent)+0.5;
	vec2 p = (xy/extent-0.5)*2.0;
	float phase = seed*7.0;
	float edge = length(p) + 0.114*sin(p.x*7.0+phase)*cos(4.0*p.y)
		+0.075*sin(p.x*12.0+p.y*5.0+phase)+0.037*cos(p.y*13.0+phase);
	float h = 0.86*sqrt(fill)-edge;
	if(h < 0.0) { discard; }
	float flow = TIME*0.95+phase;
	float band = sin(xy.y*1.75 + sin(xy.x*0.15+flow)*0.65+flow);
	float cloud = smoothstep(0.05,0.7,sin(p.x*5.0+p.y*3.0+phase+0.14*TIME)+0.19*band);
	vec3 water = mix(vec3(0.29,0.44,0.56),vec3(0.64,0.78,0.83),0.33+0.33*p.y+0.3*cloud);
	water += 0.053*band;
	float shine = smoothstep(0.83,1.0,band) * smoothstep(0.28,0.88,sin(xy.x*0.28+phase+flow));
	for (int i=0;i<3;i++) {
		float n = float(i)+phase;
		float age = TIME*(0.85+0.24*float(i))+n;
		vec2 hit = vec2(sin(floor(age)*23.0+n),cos(floor(age)*9.0-n))*extent*0.21;
		shine += rainfall*ring(xy-extent*0.5-hit,fract(age),7.5);
	}
	shine += 1.4*ring(xy-step_at,clamp(step_age*2.,0.,1.),15.);
	water = mix(water, vec3(0.93,0.99,1.),clamp(shine,0.,1.));
	if(h<0.09) { water = p.y>0.1 ? vec3(0.78,0.88,0.91) : vec3(0.30,0.31,0.31); }
	COLOR = vec4(water,0.77*smoothstep(0.,0.24,fill));
}
