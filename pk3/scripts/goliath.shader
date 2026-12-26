// The Goliath's green glow, drawn over his model like a powerup shell.
// Uses a texture from the game's own pak0.pk3.
goliath/shell
{
	deformVertexes wave 100 sin 2 0 0 0
	{
		map textures/effects/envmapgold2.tga
		blendfunc GL_ONE GL_ONE
		rgbGen const ( 0.15 0.7 0.2 )
		tcGen environment
		tcMod turb 0 0.15 0 0.3
		tcmod rotate 60
		tcmod scroll .3 .3
	}
}
