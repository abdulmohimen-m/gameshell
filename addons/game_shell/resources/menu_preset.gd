class_name MenuPreset
extends Resource
## Complete audio-visual theme preset consumed by GameShell.

@export var preset_id: StringName = &"casual"
@export var title_translation_key: String = "THEME_CASUAL"
@export var description_translation_key: String = "THEME_CASUAL_DESC"
@export var ui_theme: Theme

@export_group("Palette")
@export var primary_color: Color = Color("#4F8EF7")
@export var secondary_color: Color = Color("#FFB74D")
@export var accent_color: Color = Color("#66BB6A")
@export var surface_color: Color = Color("#182030")
@export var panel_color: Color = Color("#202B3F")
@export var text_color: Color = Color("#F5F7FA")
@export var text_muted_color: Color = Color("#A8B4C8")
@export var danger_color: Color = Color("#EF5350")
@export var border_color: Color = Color("#4F8EF7")
@export var pause_tint_color: Color = Color(0.05, 0.07, 0.12, 0.30)
@export var transition_fill_color: Color = Color(0.08, 0.10, 0.14, 1.0)
@export var transition_accent_color: Color = Color("#4F8EF7")
@export var showcase_ring_accent_color: Color = Color("#38B889")
@export var showcase_stick_ring_color: Color = Color("#4F8EF7")
@export var showcase_stick_sync_preset: bool = true
@export var showcase_default_difficulty_idx: int = 0

@export_group("Backdrop & Transitions")
@export var background_texture: Texture2D
@export var background_video: VideoStream
@export var background_frames: SpriteFrames
@export var background_shader: ShaderMaterial
@export var default_transition: StringName = &"fade"
@export var transition_video_in: VideoStream
@export var transition_video_out: VideoStream
@export var transition_hold_texture: Texture2D
@export var transition_chroma_color: Color = Color(1.0, 0.0, 1.0, 1.0)

@export_group("Audio")
@export var bgm_stream: AudioStream
@export var ambience_stream: AudioStream
@export var sfx_bank: MenuSfxBank

@export_group("Custom Control Textures")
@export var circular_under_texture: Texture2D
@export var circular_progress_texture: Texture2D
@export var joystick_base_texture: Texture2D
@export var joystick_knob_texture: Texture2D
@export var emblem_texture: Texture2D
@export var divider_ornament_texture: Texture2D
@export var divider_ornament_size: Vector2 = Vector2(64, 28)

@export_group("Screen Layout Metrics")
@export var splash_panel_min_size: Vector2 = Vector2(840, 580)
@export var splash_vertical_plaque: bool = false
@export var pause_modal_width: float = 520.0
@export var loading_card_min_size: Vector2 = Vector2(820, 470)
@export var loading_ring_size: float = 180.0
@export var empty_slot_bright_watermark: bool = true
@export var empty_slot_watermark_size: float = 92.0
@export var portrait_title_font_size: int = 44
@export var portrait_subtitle_font_size: int = 23
@export var portrait_desc_font_size: int = 19
