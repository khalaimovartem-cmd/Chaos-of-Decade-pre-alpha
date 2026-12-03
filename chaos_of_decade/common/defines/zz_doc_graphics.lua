-- Chaos of Decade: Vremya map theme.
-- Keep the campaign flag atlas limits.
NDefines.NGraphics.COUNTRY_FLAG_TEX_MAX_SIZE = 2048
NDefines.NGraphics.COUNTRY_FLAG_MEDIUM_TEX_MAX_SIZE = 2048
NDefines.NGraphics.COUNTRY_FLAG_SMALL_TEX_MAX_SIZE = 512

-- Political color, borders, and the native country/state selection.
NDefines.NGraphics.GRADIENT_BORDERS_THICKNESS_COUNTRY_LOW = 4.3
NDefines.NGraphics.GRADIENT_BORDERS_THICKNESS_COUNTRY_HIGH = 14.0
NDefines.NGraphics.GRADIENT_BORDERS_COUNTRY_CENTER_THICKNESS = 2.0
NDefines.NGraphics.GRADIENT_BORDERS_THICKNESS_STATE = 3.5
NDefines.NGraphics.COUNTRY_COLOR_SATURATION_MODIFIER = 0.71
NDefines.NGraphics.COUNTRY_COLOR_BRIGHTNESS_MODIFIER = 0.86
NDefines.NGraphics.SUN_DIFFUSE_COLOR = { 0.14, 0.035, 0.98 }
NDefines.NGraphics.AMBIENT_LIGHT_POS_Z = { 0.56, 0.14, 0.89 }
NDefines.NGraphics.SUN_SPECULAR_INTENSITY = 0.23
NDefines.NGraphics.BLOOM_WIDTH = 1.35
NDefines.NGraphics.BLOOM_SCALE = 0.82
NDefines.NGraphics.EMISSIVE_BLOOM_STRENGTH = 1.0
NDefines.NGraphics.BORDER_COLOR_SELECTION_STATE_R = 0.27
NDefines.NGraphics.BORDER_COLOR_SELECTION_STATE_G = 0.85
NDefines.NGraphics.BORDER_COLOR_SELECTION_STATE_B = 0.89
NDefines.NMapMode.SELECTED_COUNTRY_HIGHLIGHT_THICKNESS_MULT = 1.5

-- Paper-map style (shader side: DOC_* constants in gfx/FX/constants.fxh).
-- Countries keep a solid fill at every zoom level, as on a printed map (vanilla 0.0 = fill only when zoomed out).
NDefines.NGraphics.GRADIENT_BORDERS_CAMERA_DISTANCE_OVERRIDE_COUNTRY = 0.01
-- No 3D trees on top of the flat fill (vanilla 250 / 350).
NDefines.NGraphics.TREE_FADE_NEAR = 0.0
NDefines.NGraphics.TREE_FADE_FAR = 1.0
