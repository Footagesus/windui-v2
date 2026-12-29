--

--

export type ConfigPropertiesType = {
	AutoSave: boolean?,
	AutoLoad: boolean?,
	Path: string,
}
export type ConfigType = ConfigPropertiesType & {
	Save: (self: ConfigType, Path: string?) -> ConfigType,
	Load: (self: ConfigType, Path: string?) -> ConfigType,
	SaveChanges: (self: ConfigType, Element: any) -> ConfigType,
	SetPath: (self: ConfigType, Path: string) -> ConfigType,
}

export type FlagsType = { [string]: any }

export type WindowPropertiesType = {
	Icon: IconProp?,
	Title: TitleProp?,
	Author: string?,
	Size: Vector2?,
	MaxSize: Vector2?,
	MinSize: Vector2?,

	IconColor: string?,
	IconSize: number?,

	IsRefraction: boolean?,

	--IsSearchBar: boolean?,
	--IsSidebarToggle: boolean?,

	IsFlat: boolean?,

	AccentColor: string?,
	AccentForegroundColor: string?,

	Radius: number?,
	SidebarWidth: number?,
	SidebarOnlyIcon: boolean?,
	DragWidth: number?,

	User: { Anonymous: boolean?, Enabled: boolean, OnClick: (() -> any)? }?,

	--TopbarStyle: ("Default" | "Mac")?,

	Config: ConfigPropertiesType?,
}

export type WindowType = {
	Index: string,

	Icon: IconProp?,
	Title: TitleProp,
	Author: string?,
	Size: Vector2,
	MinSize: Vector2,
	MaxSize: Vector2,

	IconColor: string,
	IconSize: number,

	IsRefraction: boolean,

	Radius: number,
	SidebarWidth: number,
	SidebarOnlyIcon: boolean,
	DragWidth: number,

	ElementRadius: number,

	User: {
		Anonymous: boolean?,
		Enabled: boolean,
		OnClick: (() -> any)?,
		OnValueChange: SignalNewType,
		OnValueChangeFuncs: {},
	},

	--TopbarStyle: "Default" | "Mac",

	--IsSearchBar: boolean,
	--IsSidebarToggle: boolean,

	IsFlat: boolean,

	AccentColor: string,
	AccentForegroundColor: string,

	Holder: Frame,

	Padding: number,

	Opened: boolean,
	ShowingSomething: boolean,

	ShowSomething: (self: WindowType) -> WindowType,
	HideSomething: (self: WindowType) -> WindowType,

	Open: (self: WindowType) -> WindowType,
	Close: (self: WindowType, IsDestroy: boolean?) -> WindowType,
	Destroy: (self: WindowType) -> WindowType,

	SetTitle: (self: WindowType, Title: string) -> WindowType,

	Tab: (self: WindowType, Properties: TabPropertiesType) -> TabType,
	Tag: (self: WindowType, Properties: TagPropertiesType) -> TagType,
	Dialog: (self: WindowType, Properties: DialogPropertiesType) -> DialogType,
	AdvancedDialog: (self: WindowType, Properties: AdvancedDialogPropertiesType) -> AdvancedDialogType,
	BottomButton: (self: WindowType, Properties: BottomButtonPropertiesType) -> BottomButtonType,

	DarkeningFrame: ImageLabel,

	ActiveDialogs: {
		[string]: DialogType,
	},

	Config: ConfigType,
	Flags: FlagsType,
	AllElementsWithFlag: { [string]: any },
	AllElements: { any },

	OnValueChange: SignalNewType,
	OnValueChangeFuncs: {},

	--FileSystemModule: FileSystemType,
}

export type WindowFunc = (self: LibraryType, Properties: WindowPropertiesType) -> WindowType
export type KeySystemFunc = (self: LibraryType, Properties: KeySystemPropertiesType) -> KeySystemType
export type NotificationFunc = (
	self: LibraryType,
	Properties: NotificationComponentPropertiesType
) -> NotificationComponentType
export type LibraryInitFunc = (self: LibraryType, Parent: Instance) -> LibraryType

export type LibraryType = {
	Windows: { WindowType },

	Window: WindowFunc,
	KeySystem: KeySystemFunc,
	Notification: NotificationFunc,
	Init: LibraryInitFunc,

	ScreenGui: ScreenGui,
	HUI: Instance,

	Island: IslandType,

	Creator: CreatorType,

	AddLanguage: (self: LibraryType, Language: string, Values: { [string]: string }) -> LibraryType,
	SetLanguage: (self: LibraryType, Language: string) -> LibraryType,

	LoadAsset: LoadAssetFunc<LibraryType>,
}

export type ChildrenType = { Instance? }?
export type PropertiesType = { [string]: any }
export type NewFunc = (
	self: any,
	Name: string,
	Properties: PropertiesType?,
	Children: ChildrenType
) -> GuiObject & { _Instance: GuiObject }

export type FontWeight =
	"Thin"
	| "ExtraLight"
	| "Light"
	| "Regular"
	| "Medium"
	| "SemiBold"
	| "Bold"
	| "ExtraBold"
	| "Heavy"

export type SetFontFunc = (self: CreatorType, Weight: FontWeight?, Style: "Normal" | "Italic"?) -> Enum.Font

export type CloneRefFunc = <T>(self: CreatorType, Instance: T) -> T
export type SetColorFunc = (self: CreatorType, Color: Color3 | any, Transparency: number) -> any
export type SetGradientFunc = (
	self: CreatorType,
	ColorSeq: { [number]: { Color: Color3 | any } },
	TransparencySeq: { [number]: number }
) -> any

export type AddSignalFunc = (self: CreatorType, Signal: any, Function: (...any) -> any) -> any
export type SignalType = { any }

export type LoadAssetFunc<Self> = (self: Self, Url: string) -> string

export type CreatorType = {
	CurrentFont: string,
	UIScale: number,
	UIScaleObject: UIScale,

	--Fonts: { [string]: string },
	DefaultProperties: { [string]: { [string]: any } },

	FontObjects: { Instance },

	SetUIScale: (self: CreatorType, Scale: number) -> CreatorType,
	GenerateGUID: (self: CreatorType) -> string,

	EditableSupported: boolean,

	IsLoaded: boolean,

	New: NewFunc,
	SetFont: SetFontFunc,
	CloneRef: CloneRefFunc,
	AddSignal: AddSignalFunc,
	SetColor: SetColorFunc,
	SetGradient: SetGradientFunc,

	UpdateFont: (self: CreatorType, Font: string) -> CreatorType,

	IsExploit: (self: CreatorType) -> boolean,

	GetCursor: (self: CreatorType, Input: InputObject) -> Vector2,

	GetOverflow: (self: CreatorType, Pos: number) -> number,
	GetOverflowMultiplier: (self: CreatorType, Overflow: number) -> number,
	GetStretch: (self: CreatorType, Pos: number, Width: number) -> number,

	HashString: (self: CreatorType, String: string) -> string,
	LoadAsset: LoadAssetFunc<CreatorType>,

	ThemeModule: ThemeModuleType,
	LanguageModule: LanguageModuleType,
	TweenModule: TweenModuleType,
	IconsModule: IconsModuleType,
	DragModule: DragModuleType,
	ColorModule: ColorModuleType,
	FileSystemModule: FileSystemType,
	SignalModule: SignalModuleType,
	TextModule: TextModuleType,

	DynamicShape: DynamicShapeNewFuncType<CreatorType>,

	Services: ServicesType,

	Signals: SignalType,

	GlobalScale: number,

	CurrentInput: string?,
	CurrentMouseInput: string?,
	CurrentInputs: { [InputObject]: { ID: string } },

	IsInputExist: (self: CreatorType, Input: InputObject) -> boolean,
	AddInput: (self: CreatorType, Input: InputObject) -> InputObject,
	RemoveInput: (self: CreatorType, Input: InputObject) -> nil,

	IsInputClick: (self: CreatorType, Input: InputObject) -> boolean,
	IsInputMove: (self: CreatorType, Input: InputObject) -> boolean,

	CompareInputs: (self: CreatorType, Input1: InputObject, Input2: InputObject) -> boolean,

	IsPointInFrame: (self: CreatorType, Position: Vector2, Frame: GuiObject) -> boolean,

	ScreenRadius: number,
	GetPaddingByScreenRadius: (self: CreatorType, Radius: number, Offset: number?) -> number,

	LookAt: (
		self: CreatorType,
		P1: Vector2,
		P2: Vector2
	) -> {
		Rotation: number,
		Length: number,
		Position: Vector2,
	},

	Init: (self: CreatorType, Library: LibraryType) -> CreatorType,
}

export type ServicesType = {
	UserInputService: UserInputService,
	Players: Players,
	RunService: RunService,
	ReplicatedStorage: ReplicatedStorage,
	Workspace: Workspace,
	TweenService: TweenService,
	Debris: Debris,
	HttpService: HttpService,
	GuiService: GuiService,
	ContextActionService: ContextActionService,
	StarterGui: StarterGui,
	Lighting: Lighting,
	SoundService: SoundService,
	CollectionService: CollectionService,
	MarketplaceService: MarketplaceService,
	TeleportService: TeleportService,
	UserService: UserService,
	AssetService: AssetService,
	LocalizationService: LocalizationService,
}

-- * Theme.luau * --
export type AddObjectType = (self: ThemeModuleType, Object: Instance, Properties: PropertiesType) -> Instance
export type GetPropertyType = (self: ThemeModuleType, Property: string) -> ThemePropertyValueType
export type SetThemeType = (self: ThemeModuleType, Name: string) -> ThemeModuleType
export type UpdateThemeType = (self: ThemeModuleType, TargetObject: Instance?) -> ThemeModuleType
export type SetThemeTagType = (
	self: ThemeModuleType,
	Object: Instance,
	Property: string,
	Value: string
) -> ThemePropertyValueType?
export type NormalizeThemeValueType = (self: ThemeModuleType, Value: Color3 | any) -> any
export type ResolveThemePropertyType = (
	self: ThemeModuleType,
	ThemeValues: ThemeValueType,
	Property: string,
	Seen: any?
) -> any
export type ResolveGradientValueType = (
	self: ThemeModuleType,
	ThemeValues: ThemeValueType,
	FallbackValues: ThemeValueType,
	GradientValue: any,
	Seen: any?
) -> any

export type ThemePropertyValueType = {
	_Type: string,
	Color: Color3,
	Transparency: number,
	ColorSeq: any?,
	TransparencySeq: any?,
	RefSeq: any?,
}
export type ThemeValueType = { [string]: any }

export type ThemeModuleType = {
	CurrentTheme: string?,
	DefaultTheme: string,
	AllThemes: { [string]: Color3 | string | any },
	CurrentThemeAllKeys: { [string]: Color3 | string | any },
	AllFallbacks: { [string]: Color3 | string | any },
	AddObject: AddObjectType,
	RemoveObject: (self: ThemeModuleType, Object: Instance) -> ThemeModuleType,
	Objects: { Instance: { Object: Instance, Properties: PropertiesType }? },
	GetProperty: GetPropertyType,
	SetTheme: SetThemeType,
	UpdateTheme: UpdateThemeType,
	SetThemeTag: SetThemeTagType,
	NormalizeThemeValue: NormalizeThemeValueType,
	ResolveThemeProperty: ResolveThemePropertyType,
	ResolveGradientValue: ResolveGradientValueType,
	RebuildThemeKeys: (self: ThemeModuleType) -> ThemeValueType,
	OnThemeChange: SignalNewType,
	OnThemeChangeFuncs: {},
	Init: (self: ThemeModuleType, Creator: CreatorType, Library: LibraryType) -> ThemeModuleType,
}

-- * Language.luau * --

export type LocalizationTableType = { [string]: string }

export type LanguageModuleType = {
	CurrentLanguage: string,
	Localizations: { [string]: LocalizationTableType },
	RegisteredObjects: { [Instance]: string },

	SetLanguage: (self: LanguageModuleType, Language: string) -> LanguageModuleType,
	GetText: (self: LanguageModuleType, Key: string, Default: string?) -> string,
	RegisterTextObject: (self: LanguageModuleType, TextObject: Instance, LocalizationKey: string) -> LanguageModuleType,
	UnregisterTextObject: (self: LanguageModuleType, TextObject: Instance) -> LanguageModuleType,
	UpdateAllObjects: (self: LanguageModuleType) -> LanguageModuleType,
	UpdateObject: (self: LanguageModuleType, TextObject: Instance) -> LanguageModuleType,
	GetAvailableLanguages: (self: LanguageModuleType) -> { string },
	Init: (self: LanguageModuleType, Creator: CreatorType) -> LanguageModuleType,
}

export type TweenStyles = {
	[string]: { any },
}

export type ActiveTweenEntry = { [string]: RBXScriptConnection }
export type ActiveTweensType = { [Instance]: ActiveTweenEntry }

export type TweenFunc = (
	self: TweenModuleType,
	Object: Instance,
	Time: number,
	Properties: PropertiesType,
	...any
) -> Tween

export type CustomTweenFunc = (
	self: TweenModuleType,
	Object: Instance,
	Time: number,
	Properties: PropertiesType,
	Style: string?,
	Intensity: number?
) -> ()

export type StopTweenFunc = (self: TweenModuleType, Object: Instance, Property: string) -> ()

export type RegisterTweenFunc = (
	self: TweenModuleType,
	Object: Instance,
	Property: string,
	Connection: RBXScriptConnection
) -> ()

export type TweenModuleType = {
	Init: (self: TweenModuleType, Creator: CreatorType) -> TweenModuleType,
	Tween: TweenFunc,
	CustomTween: CustomTweenFunc,
	StopTween: StopTweenFunc,
	RegisterTween: RegisterTweenFunc,
	ActiveTweens: ActiveTweensType,
	Styles: TweenStyles,
}

-- signal

export type SignalConnectType = {
	Disconnect: (self: SignalNewType, Function: () -> any) -> nil,
}

export type SignalNewType = {
	Connect: (self: SignalNewType, Function: () -> any) -> SignalConnectType,
}

export type SignalModuleType = {
	Init: (self: SignalModuleType, Creator: CreatorType) -> SignalModuleType,
	New: (self: SignalModuleType, Storage: {}, CustomIndex: string?) -> SignalNewType,
}

-- text

export type TextPropertiesType = {
	Text: string,
	TextSize: number?,
	FullWidth: boolean?,
	IsCode: boolean?,

	Parent: Instance,
}

export type TextType = {
	Text: string,
	TextSize: number,
	FullWidth: boolean,
	IsCode: boolean,

	Set: (self: TextType, Text: string) -> TextType,
}

export type TextModuleType = {
	Init: (self: TextModuleType, Creator: CreatorType) -> TextModuleType,
	New: (self: TextModuleType, Properties: TextPropertiesType) -> TextModuleType,
}

-- * Drag.luau * --
export type DragType = {
	Enable: (self: DragType) -> DragType,
	Disable: (self: DragType) -> DragType,

	CurrentMoving: Instance?,

	Allowed: boolean,
}

export type DragModuleType = {
	Init: (self: DragModuleType, Creator: CreatorType) -> DragModuleType,
	New: (
		self: DragModuleType,
		FrameToMove: Instance,
		FramesThatMove: { Instance },
		OnHold: (Frame: Instance) -> any,
		OnRelease: (Frame: Instance) -> any,
		OnMove: (Frame: Instance) -> any,
		IsSmooth: boolean?
	) -> DragType,
}

-- * DynamicShape.luau * --
export type DynamicShapes =
	"Squircle" -- <-
	| "Squircle-TR-BR"
	| "Squircle-TL-BL"
	| "SquircleH-TL-BL"
	| "SquircleH-BorderBlack"
	| "SquircleH-BorderWhite"
	| "SquircleH-TL-BL"
	| "SquircleH-TR-BR"
	| "SquircleSubtract"
	| "Circle"
	| "SquircleGlass"
	| "CircleGlass"
	| "SquircleOutline"
	| "SquircleStroke32"
	| "SquircleStroke42"
	| "SquircleStroke56"

export type DynamicShapeNewFuncType<Self> = (
	self: Self,
	Radius: number,
	Type: string,
	Properties: PropertiesType,
	Children: ChildrenType,
	IsButton: boolean?,
	IsSlice: boolean?,
	CustomScale: UIScale?,
	CustomSize: Vector2?,
	IsChange: boolean?
) -> (Instance, { [string]: any })

export type PrewarmOptions = {
	Parent: GuiObject?,
	Radii: { number }?,
	Budget: number?, -- 6
}

export type DynamicShapeModuleType = {
	New: DynamicShapeNewFuncType<DynamicShapeModuleType>,
	Shapes: { [string]: { Image: string, Rect: Rect, Radius: number, ImageSize: number? } },
	Init: (self: DynamicShapeModuleType, Creator: CreatorType) -> DynamicShapeNewFuncType<DynamicShapeModuleType>,
	--Supported: boolean,
	--Prewarm: (self: DynamicShapeModuleType, Types: { string }, Options: PrewarmOptions?) -> (number, number),
}

export type WrapperType = {
	Radius: number,
	Type: string,
	GetRadius: (self: WrapperType) -> number,
	GetType: (self: WrapperType) -> string,
	SetRadius: (self: WrapperType, Radius: number) -> WrapperType,
	SetType: (self: WrapperType, Type: string) -> WrapperType,
}

--[[
export type DynamicShapeType = (
	self: CreatorType,
	Radius: number,
	Shape: DynamicShapes,
	Properties: PropertiesType?,
	Children: ChildrenType?,
	IsButton: boolean?,
	IsSlice: boolean?,
	CustomScale: UIScale?
) -> (Instance, { [string]: any })
 ]]

-- Dialog
export type DialogPropertiesType = {
	Icon: IconProp?,
	Title: TitleProp,
	Content: ContentProp?,
	Width: number?,

	IconColor: string?,

	Actions: { ActionPropertiesType },
	ActionsDirection: Enum.FillDirection?,
}
export type DialogType = {
	Index: string,

	Icon: IconProp?,
	Title: TitleProp,
	Content: ContentProp?,
	Width: number,

	Actions: { ActionPropertiesType },
	ActionsDirection: "Horizontal" | "Vertical",

	IconColor: string,

	Opened: boolean,
	Padding: number,

	Close: (self: DialogType) -> DialogType,
	Open: (self: DialogType) -> DialogType,

	--DialogFrame: Frame,
	--HolderFrame: Frame,
}

-- AdvancedDialog
export type AdvancedDialogPropertiesType = {
	Icon: IconProp?,
	IconColor: string?,

	Title: TitleProp?,

	--Content: ContentProp?,
	--Width: number?,

	Size: Vector2?,

	BackgroundColor: string?,

	CanClose: boolean?,

	Actions: { ActionPropertiesType }?,
	ActionsDirection: Enum.FillDirection?,
	ActionsSeparated: boolean?,
}
export type AdvancedDialogType =
	AllElementsTypes<AdvancedDialogType>
	& AllElementsType2Group<AdvancedDialogType>
	& AllElementsType3HStack<AdvancedDialogType>
	& AllElementsType4VStack<AdvancedDialogType>
	& AllElementsType5Accordion<AdvancedDialogType>
	& {
		Index: string,

		Icon: IconProp?,
		IconColor: string,

		Title: TitleProp?,

		--Content: ContentProp?,
		--Width: number,

		Size: Vector2,

		CanClose: boolean,

		OnOpen: SignalNewType,
		OnOpenFuncs: {},

		Actions: { ActionPropertiesType },
		ActionsDirection: "Horizontal" | "Vertical",
		ActionsSeparated: boolean,

		Opened: boolean,
		Padding: number,

		BackgroundColor: string,

		Open: (self: AdvancedDialogType) -> AdvancedDialogType,
		Close: (self: AdvancedDialogType) -> AdvancedDialogType,

		Elements: {},

		ContentFrame: Frame,
	}

--

export type ParagraphFunc<Self> = (self: Self, Properties: ParagraphPropertiesType) -> ParagraphType
export type SwitchFunc<Self> = (self: Self, Properties: SwitchPropertiesType) -> SwitchType
export type CheckboxFunc<Self> = (self: Self, Properties: CheckboxPropertiesType) -> CheckboxType
export type ButtonGroupFunc<Self> = (self: Self, Properties: ButtonGroupPropertiesType) -> ButtonGroupType
export type ButtonFunc<Self> = (self: Self, Properties: ButtonPropertiesType) -> ButtonType
export type SliderFunc<Self> = (self: Self, Properties: SliderPropertiesType) -> SliderType
export type ColorpickerFunc<Self> = (self: Self, Properties: ColorpickerPropertiesType) -> ColorpickerType
export type InputFunc<Self> = (self: Self, Properties: InputPropertiesType) -> InputType
export type TagFunc<Self> = (self: Self, Properties: TagPropertiesType) -> TagType
export type GroupFunc<Self> = (self: Self, Properties: GroupProperties?) -> GroupType
export type HStackFunc<Self> = (self: Self, Properties: HStackProperties?) -> HStackType
export type VStackFunc<Self> = (self: Self, Properties: VStackProperties?) -> VStackType
export type ProgressFunc<Self> = (self: Self, Properties: ProgressPropertiesType) -> ProgressType
export type CodeFunc<Self> = (self: Self, Properties: CodePropertiesType) -> CodeType
export type DropdownFunc<Self> = (self: Self, Properties: DropdownPropertiesType) -> DropdownType
export type ImageFunc<Self> = (self: Self, Properties: ImagePropertiesType) -> ImageType
export type AccordionFunc<Self> = (self: Self, Properties: AccordionPropertiesType) -> AccordionType
export type ViewportFunc<Self> = (self: Self, Properties: ViewportPropertiesType) -> ViewportType
export type LabelFunc<Self> = (self: Self, Properties: LabelPropertiesType) -> LabelType
export type SpaceFunc<Self> = (self: Self, Properties: { Height: number? }?) -> { Height: number }?
export type KeybindFunc<Self> = (self: Self, Properties: KeybindPropertiesType) -> KeybindType
export type DividerFunc<Self> = (
	self: Self,
	Properties: { Height: number?, IsPadding: boolean? }?
) -> { Height: number, IsPadding: boolean }?

export type AllElementsTypes<Self> = {
	Paragraph: ParagraphFunc<Self>,
	Switch: SwitchFunc<Self>,
	Checkbox: CheckboxFunc<Self>,
	ButtonGroup: ButtonGroupFunc<Self>,
	Button: ButtonFunc<Self>,
	Slider: SliderFunc<Self>,
	Colorpicker: ColorpickerFunc<Self>,
	Input: InputFunc<Self>,
	--Tag: TagFunc<Self>,
	Progress: ProgressFunc<Self>,
	Code: CodeFunc<Self>,
	Dropdown: DropdownFunc<Self>,
	Image: ImageFunc<Self>,
	Viewport: ViewportFunc<Self>,
	Label: LabelFunc<Self>,
	Space: SpaceFunc<Self>,
	Divider: DividerFunc<Self>,
	Keybind: KeybindFunc<Self>,
}
export type AllElementsType2Group<Self> = {
	Group: GroupFunc<Self>,
}
export type AllElementsType3HStack<Self> = {
	HStack: HStackFunc<Self>,
}
export type AllElementsType4VStack<Self> = {
	VStack: VStackFunc<Self>,
}
export type AllElementsType5Accordion<Self> = {
	Accordion: AccordionFunc<Self>,
}

-- Tab.luau
export type TabPropertiesType = {
	Title: string,
	Icon: string?,
	IconSize: number?,
	Selected: boolean?,

	IsTopbar: boolean?,

	SelectedAccentColor: string?,
	SelectedTitleColor: string?,
	SelectedIconColor: string?,
	AccentColor: string?,
	TitleColor: string?,
	IconColor: string?,
}

export type TabType =
	AllElementsTypes<TabType>
	& AllElementsType2Group<TabType>
	& AllElementsType3HStack<TabType>
	& AllElementsType4VStack<TabType>
	& AllElementsType5Accordion<TabType>
	& {
		Title: string,
		Icon: string?,
		IconSize: number?,
		Index: string,
		Selected: boolean?,

		IsTopbar: boolean?,

		SelectedAccentColor: string,
		SelectedTitleColor: string,
		SelectedIconColor: string,
		AccentColor: string,
		TitleColor: string,
		IconColor: string,

		HolderFrame: Frame,
		IconFrame: ImageLabel,
		TitleFrame: TextLabel,
		TabFrame: ImageLabel,
		ContentFrame: Frame,

		SetIcon: (self: TabType, Icon: string?) -> TabType,
		SetTitle: (self: TabType, Title: string) -> TabType,

		TopbarHeight: number,
		Radius: number,

		Tag: TagFunc<TabType>,

		OnSelect: SignalNewType,
	}

-- * Icons.luau * --

export type GetIconConfigType = {
	Icon: string,
}

export type GetImageConfigType = {
	Icon: string,
	Type: string?,
	IconThemed: boolean?,
	IconTheme: string?,
	IconSize: number?,
	LayoutOrder: number?,
	Radius: number?,
	Name: string?,
}

export type IconsModuleType = {
	Icons: { [string]: { [string]: string } },
	IconsType: string,
	Blacklist: { string },
	Init: (self: IconsModuleType, Creator: CreatorType) -> IconsModuleType,
	GetIcon: (self: IconsModuleType, Config: GetIconConfigType) -> string,
	GetImage: (self: IconsModuleType, Config: GetImageConfigType) -> Instance,
	ParseIconString: (self: IconsModuleType, IconString: string) -> (string?, string),
}

-- Color.luau
export type ColorModuleType = {
	Luminance: (self: ColorModuleType, Color3: Color3) -> number,
	Contrast: (self: ColorModuleType, A: Color3, B: Color3) -> number,
	GetPerceivedBrightness: (self: ColorModuleType, Color: Color3) -> number,
	GetContrastColor: (
		self: ColorModuleType,
		Background: Color3,
		Threshold: number?,
		LightB: number?,
		DarkB: number?
	) -> Color3,
}

-- modal
export type ModalPropertiesType = {
	Size: Vector2?,
	Window: WindowType | KeySystemType,
	Parent: Instance,
	DefaultScale: number?,
	BackgroundColor: string?,
	Radius: number?,
}

export type ModalType = {
	Index: string,

	Size: Vector2,
	DefaultScale: number,

	HolderFrame: Frame,
	ModalFrame: Frame,

	Radius: number,

	BackgroundColor: string,

	Closed: boolean,

	Open: (self: ModalType) -> ModalType,
	Close: (self: ModalType) -> ModalType,
}

-- key system
export type KeySystemPropertiesType = {
	Icon: IconProp?,
	Title: TitleProp,
	Author: string?,
	Body: BodyProp?,
	GetKey: string?,
	Size: Vector2?,
	IsFlat: boolean?,
	OnKey: (Key: string) -> boolean,
	Thumbnail: {
		Enabled: boolean,
		Image: string,
		Width: number?,
		Side: "Left" | "Right"?,
	}?,

	IconSize: number?,

	ButtonAccentColor: string?,
	ButtonTitleColor: string?,
	IconColor: string?,

	Radius: number?,
}

export type KeySystemType = {
	Icon: IconProp?,
	Title: TitleProp,
	Author: string?,
	Body: BodyProp?,
	GetKey: string?,
	Size: Vector2,
	IsFlat: boolean?,
	OnKey: (Key: string) -> boolean,
	Thumbnail: {
		Enabled: boolean,
		Image: string,
		Width: number,
		Side: "Left" | "Right",
	}?,

	ButtonAccentColor: string,
	ButtonTitleColor: string,
	IconColor: string,

	IconSize: number,

	Radius: number,
	Padding: number,

	Closed: boolean,
}

-- *ELEMENts
-- search with #ELEMENT#2

export type TypeProp = string
export type IconProp = string
export type TitleProp = string
export type ContentProp = string?
export type BodyProp = string?
export type FlagProp = string

-- tag
export type TagPropertiesType = {
	Title: TitleProp,
	Icon: IconProp?,

	IconSize: number?,

	Radius: number?,

	AccentColor: string?,
	TitleColor: string?,
	IconColor: string?,
}
export type TagType = {
	Title: TitleProp,
	Icon: IconProp?,

	IconSize: number,

	Radius: number,
	Height: number,

	AccentColor: string,
	TitleColor: string,
	IconColor: string,

	SetTitle: (self: TagType, Title: string) -> TagType,
	SetIcon: (self: TagType, Icon: string) -> TagType,

	SetAccentColor: (self: TagType, Color: string) -> TagType,
	SetTitleColor: (self: TagType, Color: string) -> TagType,
	SetIconColor: (self: TagType, Color: string) -> TagType,

	Hide: (self: TagType) -> TagType,
	Show: (self: TagType) -> TagType,

	TagFrame: ImageLabel,
	IconFrame: ImageLabel,
	TitleFrame: TextLabel,
}

export type ElementDefaultPropertiesType = {
	Icon: IconProp?,
	Title: TitleProp,
	Content: ContentProp?,

	IconColor: string?,
	IconSize: number?,

	TitleColor: string?,
	ContentColor: string?,

	IsClick: boolean?,
	IsHover: boolean?,
	BackgroundColor: string?,
	HoverBackgroundColor: string?,
}

export type ElementDefaultType = {
	Icon: IconProp?,
	Title: TitleProp,
	Content: ContentProp?,

	IsClick: boolean,
	IsHover: boolean,

	BackgroundColor: string,
	--HoverBackgroundColor: string,

	IconColor: string,
	IconSize: number,

	TitleColor: string,
	ContentColor: string,

	IsTextFullWidth: boolean,

	Radius: number,

	Holder: Frame,
	Frame: ImageLabel | ImageButton,
	TitleFrame: TextLabel,
	ContentFrame: TextLabel,
	HighlightFrame: ImageLabel,

	Destroyed: boolean,

	SetShape: (self: ElementDefaultType, Shape: string) -> ElementDefaultType,
	SetIcon: (self: ElementDefaultType, Icon: string?, IconSize: number?) -> ElementDefaultType,
	SetTitle: (self: ElementDefaultType, Title: string?) -> ElementDefaultType,
	Destroy: (self: ElementDefaultType, IsForce: boolean?) -> ElementDefaultType,
	SetContent: (self: ElementDefaultType, Content: string?) -> ElementDefaultType,
}

-- paragraph
export type ParagraphPropertiesType = ElementDefaultPropertiesType & {}

export type ParagraphType = ElementDefaultType & {}

-- switch
export type SwitchComponentColorCustomizationsPropertiesType = {
	EnabledAccentColor: string?,
	DisabledAccentColor: string?,
	EnabledBarColor: string?,
	DisabledBarColor: string?,
	EnabledLabelColor: string?,
	DisabledLabelColor: string?,
}
export type SwitchComponentCustomizationsPropertiesType = SwitchComponentColorCustomizationsPropertiesType & {
	IsLabel: boolean?,
}

export type SwitchComponentPropertiesType = SwitchComponentCustomizationsPropertiesType & {
	Value: boolean?,
	OnSwitch: ((Value: boolean) -> any)?,
}

export type SwitchComponentType = {
	Value: boolean,
	OnSwitch: ((Value: boolean) -> any)?,

	IsLabel: boolean,

	EnabledAccentColor: string,
	DisabledAccentColor: string,
	EnabledBarColor: string,
	DisabledBarColor: string,
	EnabledLabelColor: string,
	DisabledLabelColor: string,

	Set: (self: SwitchComponentType, Value: boolean, IsOnlyColor: boolean?) -> SwitchComponentType,
}

export type SwitchPropertiesType = ElementDefaultPropertiesType & SwitchComponentCustomizationsPropertiesType & {
	Flag: FlagProp?,

	--Parent: Instance,
	Value: boolean?,
	OnSwitch: ((Value: boolean) -> any)?,
}

export type SwitchType = ElementDefaultType & {
	Value: boolean,
	OnSwitch: ((Value: boolean) -> any)?,

	IsLabel: boolean,

	-- colors
	EnabledAccentColor: string,
	DisabledAccentColor: string,
	EnabledBarColor: string,
	DisabledBarColor: string,
	EnabledLabelColor: string,
	DisabledLabelColor: string,

	Set: (self: SwitchType, Value: boolean, IsOnlyColor: boolean?) -> SwitchType,
}

-- checkbox
export type CheckboxComponentColorCustomizationsPropertiesType = {
	EnabledAccentColor: string?,
	DisabledAccentColor: string?,
	EnabledIconColor: string?,
	DisabledIconColor: string?,
}
export type CheckboxComponentPropertiesType = CheckboxComponentColorCustomizationsPropertiesType & {
	Value: boolean?,
	OnToggle: (Value: boolean) -> any,

	CheckboxIcon: string?,
}
export type CheckboxComponentType = {
	Value: boolean?,
	OnToggle: (Value: boolean) -> any,

	CheckboxIcon: string,

	EnabledAccentColor: string,
	DisabledAccentColor: string,
	EnabledIconColor: string,
	DisabledIconColor: string,

	Set: (self: CheckboxComponentType, Value: boolean, IgnoreCallback: boolean?) -> CheckboxComponentType,
}

export type CheckboxPropertiesType = ElementDefaultPropertiesType & {
	Value: boolean?,
	OnToggle: (Value: boolean) -> any,

	CheckboxIcon: string?,

	EnabledAccentColor: string?,
	DisabledAccentColor: string?,
	EnabledIconColor: string?,
	DisabledIconColor: string?,
}
export type CheckboxType = ElementDefaultType & {
	Value: boolean,
	OnToggle: (Value: boolean) -> any,

	CheckboxIcon: string,

	EnabledAccentColor: string,
	DisabledAccentColor: string,
	EnabledIconColor: string,
	DisabledIconColor: string,

	Set: (self: CheckboxComponentType, Value: boolean, IgnoreCallback: boolean?) -> CheckboxComponentType,
}

-- button
export type ActionPropertiesType = { -- btn type
	Icon: IconProp?,
	Title: TitleProp?,

	AccentColor: string?,
	StrokeColor: string?,
	PlaceholderColor: string?,
	TitleColor: string?,
	IconColor: string?,

	IconSize: number?,

	IsCustomColors: boolean?,

	FlatMode: boolean?,

	IsBlur: boolean?,

	Radius: number?,

	IsTitleBold: boolean?,
	IsTextBox: boolean?,
	IsMultiLine: boolean?,
	Placeholder: string?,

	FullWidth: boolean?,
	FullHeight: boolean?,
	AutoTitleSize: boolean?,
	MaxWidth: number?,

	ScaleAndHighlightOnHover: boolean?,
	--Parent: Instance,
	--Window: WindowType | KeySystemType,
	PaddingX: number?,

	OnClick: (() -> nil)?,
}

export type ActionType = {
	Icon: IconProp?,
	Title: TitleProp,

	AccentColor: string,
	StrokeColor: string,
	TitleColor: string,
	IconColor: string,
	PlaceholderColor: string,

	IconSize: number,

	IsCustomColors: boolean,

	Radius: number,

	FlatMode: boolean,

	IsBlur: boolean,

	IsTitleBold: boolean,
	IsTextBox: boolean,
	IsMultiLine: boolean?,
	Placeholder: string?,

	FullWidth: boolean,
	FullHeight: boolean,
	AutoTitleSize: boolean,
	MaxWidth: number?,

	ScaleAndHighlightOnHover: boolean,
	--Parent: Instance,
	--Window: WindowType | KeySystemType,
	PaddingX: number,

	IconFrame: ImageLabel?,
	TitleFrame: TextLabel,
	ButtonFrame: ImageLabel,
	HighlightFrame: ImageLabel,
	HolderFrame: Frame,

	OnClick: ((Button: ActionType) -> nil)?,
	ShowStroke: (self: ActionType, Color: string?) -> ActionType,
	HideStroke: (self: ActionType) -> ActionType,

	SetIcon: (self: ActionType, Icon: string?) -> ActionType,
	SetTitle: (self: ActionType, Title: string) -> ActionType,
	SetCustomColor: (
		self: ActionType,
		Color: Color3,
		Transparency: number?,
		IconColor: Color3?,
		TextColor: Color3?
	) -> ActionType,
}

export type ButtonPropertiesType = ElementDefaultPropertiesType & {
	TextXAlignment: ("Left" | "Center" | "Right")?,
	OnClick: () -> any,
}

export type ButtonType = ElementDefaultType & {
	TextXAlignment: "Left" | "Center" | "Right",
	OnClick: () -> any,
}

export type ButtonGroupPropertiesType = ElementDefaultPropertiesType & {
	Actions: { ActionPropertiesType },
}

export type ButtonGroupType = ElementDefaultType & {
	Actions: { ActionPropertiesType },
}

-- stretch button
export type StretchButtonPropertiesType = {
	Icon: IconProp,
	IconSize: number?,
	Size: number,
	AccentColor: string?,
	IconColor: string?,

	IsBlur: boolean?,

	IsRefraction: boolean?,
	RefractionLayers: { Instance }?,

	OnClick: (() -> nil)?,
}

export type StretchButtonType = {
	Icon: IconProp,
	IconSize: number,
	Size: number,
	AccentColor: string,
	IconColor: string,

	IsRefraction: boolean,
	RefractionLayers: { Instance },

	IsBlur: boolean,

	IconFrame: ImageLabel,
	ButtonFrame: ImageButton,
	HolderFrame: ImageLabel,

	OnClick: () -> nil,

	SetIcon: (self: StretchButtonType, Icon: string, IconSize: number?) -> StretchButtonType,
}

-- slider
export type SliderTypes = "Bar" | "Number"

export type SliderPropertiesType = ElementDefaultPropertiesType & {
	Flag: FlagProp?,

	Value: number,
	Min: number,
	Max: number,
	Step: number?,

	Thickness: number?,

	Width: UDim?,
	FullWidth: boolean?,
	IsLabel: boolean?,
	IsLabelOnBar: boolean?,
	IsTooltip: boolean?,
	IsTooltipOnBottom: boolean?,

	AutoSensitivity: boolean?,

	AccentColor: string?,
	SecondaryColor: string?,
	BarColor: string?,
	LabelColor: string?,
	LabelOnBarColor: string?,
	TooltipAccentColor: string?,
	TooltipTitleColor: string?,

	OnChange: ((Value: number) -> any)?,
}

export type SliderType = ElementDefaultType & {
	Value: number,
	Min: number,
	Max: number,
	Step: number,

	Thickness: number?,

	Width: UDim?,
	FullWidth: boolean?,
	IsLabel: boolean?,
	IsLabelOnBar: boolean,
	IsTooltip: boolean,
	IsTooltipOnBottom: boolean,

	AutoSensitivity: boolean,

	AccentColor: string,
	SecondaryColor: string,
	BarColor: string,
	LabelColor: string,
	LabelOnBarColor: string,
	TooltipAccentColor: string,
	TooltipTitleColor: string,

	Set: (self: SliderType, Value: number) -> SliderType,
	SetMin: (self: SliderType, MinValue: number) -> SliderType,
	SetMax: (self: SliderType, MaxValue: number) -> SliderType,

	OnChange: ((Value: number) -> any)?,
}

export type SliderComponentPropertiesType = {
	Value: number,
	Min: number,
	Max: number,
	Step: number?,

	IsNoAnim: boolean?,

	Width: UDim?,
	IsLabel: boolean?,
	IsLabelOnBar: boolean?,
	IsTooltip: boolean?,
	IsTooltipOnBottom: boolean?,

	AutoSensitivity: boolean?,

	RefractionLayers: { Instance }?,

	IsBar: boolean?,

	AccentColor: string?,
	SecondaryColor: string?,
	BarColor: string?,
	LabelColor: string?,
	LabelOnBarColor: string?,
	TooltipAccentColor: string?,
	TooltipTitleColor: string?,

	BarSize: Vector2?,

	Thickness: number?,

	OnChange: ((Value: number) -> any)?,

	--Parent: Instance,
	--Window: WindowType,
}

export type SliderComponentType = {
	Value: number,
	Min: number,
	Max: number,
	Step: number,

	IsNoAnim: boolean,

	Width: UDim,
	IsLabel: boolean,
	IsLabelOnBar: boolean,
	IsTooltip: boolean,
	IsTooltipOnBottom: boolean,

	AutoSensitivity: boolean,

	IsBar: boolean,

	AccentColor: string,
	SecondaryColor: string,
	BarColor: string,
	LabelColor: string,
	LabelOnBarColor: string,
	TooltipAccentColor: string,
	TooltipTitleColor: string,

	BarSize: Vector2,

	Thickness: number,

	OnChange: ((Value: number) -> any)?,

	Set: (self: SliderComponentType, Value: number, IsNoAnim: boolean?) -> SliderComponentType,
	SetMin: (self: SliderComponentType, MinValue: number) -> SliderComponentType,
	SetMax: (self: SliderComponentType, MaxValue: number) -> SliderComponentType,

	HolderFrame: ImageLabel,
	BarFrame: ImageLabel,
	LineFrame: ImageLabel,
}

-- progress

export type ProgressPropertiesType = ElementDefaultPropertiesType & {
	Value: number,
	Min: number,
	Max: number,
	--Step: number?,

	Thickness: number?,

	Width: UDim?,
	IsLabel: boolean?,

	AccentColor: string?,
	SecondaryColor: string?,
}

export type ProgressType = ElementDefaultType & {
	Value: number,
	Min: number,
	Max: number,
	--Step: number,

	Thickness: number,

	Width: UDim,
	IsLabel: boolean,

	AccentColor: string,
	SecondaryColor: string,

	Set: (self: ProgressType, Value: number) -> ProgressType,
	SetMin: (self: ProgressType, MinValue: number) -> ProgressType,
	SetMax: (self: ProgressType, MaxValue: number) -> ProgressType,
}

-- input
export type InputComponentPropertiesType = {
	Placeholder: string,
	Value: string?,
	InputIcon: IconProp?,

	Window: WindowType | KeySystemType,

	AccentColor: string?,
	StrokeColor: string?,
	PlaceholderColor: string?,
	TitleColor: string?,
	IconColor: string?,

	IsBlur: boolean?,

	FullWidth: boolean?,

	OnChange: ((Value: string, EnterPressed: boolean) -> any)?,
}

export type InputComponentType = {
	Placeholder: string,
	Value: string,
	InputIcon: IconProp?,

	AccentColor: string,
	StrokeColor: string,
	PlaceholderColor: string,
	TitleColor: string,
	IconColor: string,

	FullWidth: boolean,

	InputFrame: ImageLabel,
	HolderFrame: Frame,

	IsBlur: boolean,

	OnChange: ((Value: string, EnterPressed: boolean) -> any)?,

	ShowStroke: (self: InputComponentType, Color: string?) -> InputComponentType,
	HideStroke: (self: InputComponentType) -> InputComponentType,

	Set: (self: InputComponentType, Value: string, IsNoTextBox: boolean?, EnterPressed: boolean?) -> InputComponentType,
}

export type InputPropertiesType = ElementDefaultPropertiesType & {
	Flag: FlagProp?,

	Placeholder: string?,
	Value: string?,
	InputIcon: IconProp?,

	AccentColor: string?,
	StrokeColor: string?,
	PlaceholderColor: string?,
	TitleColor: string?,
	IconColor: string?,

	OnChange: ((Value: string, EnterPressed: boolean) -> any)?,
}

export type InputType = ElementDefaultType & {
	Placeholder: string,
	Value: string?,
	InputIcon: IconProp?,

	AccentColor: string?,
	StrokeColor: string?,
	PlaceholderColor: string?,
	TitleColor: string?,
	IconColor: string?,

	OnChange: ((Value: string, EnterPressed: boolean) -> any)?,

	--ShowStroke: (self: InputType, Color: string?) -> InputType,
	--HideStroke: (self: InputType) -> InputType,

	Set: (self: InputType, Value: string) -> InputType,
}

-- colorpicker
export type ColorpickerComponentPropertiesType = {
	Color: Color3?,
	Transparency: number?,
	IsTransparent: boolean?,

	HSB: { H: number, S: number, B: number },

	OnChange: ((Color: Color3, Transparency: number?) -> any)?,
}

export type ColorpickerComponentType = {
	Color: Color3,
	Transparency: number,
	IsTransparent: boolean,

	Width: number,
	Padding: number,

	OnChange: ((Color: Color3, Transparency: number?) -> any)?,

	Set: (
		self: ColorpickerComponentType,
		Color: Color3,
		Transparency: number?,
		IsNoAnim: boolean?
	) -> ColorpickerComponentType,
}

export type ColorpickerPropertiesType = ElementDefaultPropertiesType & {
	Flag: FlagProp?,

	Color: Color3,
	Transparency: number?,
	IsTransparent: boolean?,

	OnChange: ((Color: Color3, Transparency: number?) -> any)?,
}

export type ColorpickerType = ElementDefaultType & {
	Color: Color3,
	Transparency: number,
	IsTransparent: boolean,

	Width: number,
	Padding: number,

	OnChange: ((Color: Color3, Transparency: number?) -> any)?,
	Set: (self: ColorpickerType, Color: Color3, Transparency: number?, IsNoAnim: boolean?) -> ColorpickerType,
}

-- select

export type SelectComponentOptionType = { Title: TitleProp, Icon: IconProp } | string

export type SelectComponentPropertiesType = {
	Options: { SelectComponentOptionType },
	Selected: string,

	TitleColor: string?,
	IconColor: string?,
	BackgroundColor: string?,
	SelectedIconColor: string?,
	SelectedTitleColor: string?,
	BarColor: string?,

	OnChange: ((Value: SelectComponentOptionType) -> any)?,

	Window: WindowType,
	Parent: Instance,
}

export type SelectComponentType = {
	Options: { SelectComponentOptionType },
	Selected: string,

	TitleColor: string,
	IconColor: string,
	BackgroundColor: string,
	SelectedIconColor: string,
	SelectedTitleColor: string,
	BarColor: string,

	OnChange: ((Value: SelectComponentOptionType) -> any)?,

	Update: (self: SelectComponentType, Options: { SelectComponentOptionType }) -> SelectComponentType,
	Select: (self: SelectComponentType, Option: string, NoAnim: boolean?, TweenTime: number?) -> SelectComponentType,
	GetOption: (self: SelectComponentType, Index: number) -> string,

	HolderFrame: ImageLabel,
}

-- code

export type CodeComponentPropertiesType = {
	Title: TitleProp?,
	Code: string,
	CodeSize: number?,
	CanCopy: boolean?,

	MaxHeight: number?,
}

export type CodeComponentType = {
	Index: string,

	Title: TitleProp?,
	Code: string,
	CodeSize: number?,
	CanCopy: boolean,

	MaxHeight: number?,

	SetCode: (self: CodeComponentType, Code: string) -> CodeComponentType,
	SetTitle: (self: CodeComponentType, Title: string) -> CodeComponentType,
	Destroy: (self: CodeComponentType, IsForce: boolean?) -> CodeComponentType,

	Holder: ImageLabel,
}

export type CodePropertiesType = {
	Title: TitleProp?,
	Code: string,
	CodeSize: number?,
	CanCopy: boolean?,

	MaxHeight: number?,
}

export type CodeType = {
	Title: TitleProp?,
	Code: string,
	CodeSize: number?,
	CanCopy: boolean,

	MaxHeight: number?,

	Set: (self: CodeComponentType, Code: string) -> CodeComponentType,
}

-- group

export type GroupProperties = { Direction: ("Horizontal" | "Vertical")? }
export type GroupType = AllElementsTypes<GroupType> & AllElementsType5Accordion<GroupType> & {
	Direction: ("Horizontal" | "Vertical")?,
	Elements: {},
	Radius: number,
	Destroy: (self: GroupType, IsForce: boolean?) -> GroupType,
}

-- hstack

export type HStackProperties = {}
export type HStackType =
	AllElementsTypes<HStackType>
	& AllElementsType2Group<HStackType>
	& AllElementsType5Accordion<HStackType>
	& { Destroy: (self: HStackType, IsForce: boolean?) -> HStackType }

-- vstack

export type VStackProperties = {}
export type VStackType =
	AllElementsTypes<VStackType>
	& AllElementsType2Group<VStackType>
	& AllElementsType5Accordion<VStackType>
	& { Destroy: (self: VStackType, IsForce: boolean?) -> VStackType }

-- image
export type ScaleType = "Crop" | "Stretch"
export type ImagePropertiesType = {
	Image: string,
	AspectRatio: number?,
	Height: number?,
	ScaleType: ScaleType,
	Radius: number?,
	IsStroke: boolean?,
}
export type ImageType = {
	Image: string,
	AspectRatio: number?,
	Height: number?,
	ScaleType: ScaleType,
	Radius: number,
	IsStroke: boolean,

	Set: (self: ImageType, Image: string) -> ImageType,
	SetAspectRatio: (self: ImageType, AspectRatio: number) -> ImageType,
	SetHeight: (self: ImageType, Height: number) -> ImageType,
	Destroy: (self: ImageType, IsForce: boolean?) -> ImageType,

	ImageFrame: ImageLabel,
	Holder: ImageLabel, -- same
}

-- keybind

export type KeybindPropertiesType = ElementDefaultPropertiesType & CheckboxComponentColorCustomizationsPropertiesType & {
	Flag: FlagProp?,
	KeyCode: Enum.KeyCode | Enum.UserInputType,
	IgnoreKeyCodes: { Enum.KeyCode | Enum.UserInputType }?,
	Enabled: boolean?,
	CanToggled: boolean?,

	OnKeyCode: ((KeyCode: Enum.KeyCode | Enum.UserInputType) -> any)?,
}
export type KeybindType = ElementDefaultPropertiesType & CheckboxComponentColorCustomizationsPropertiesType & {
	KeyCode: Enum.KeyCode | Enum.UserInputType,
	IgnoreKeyCodes: { Enum.KeyCode | Enum.UserInputType }?,
	Enabled: boolean,
	CanToggled: boolean,

	Set: (self: KeybindType, KeyCode: Enum.KeyCode) -> KeybindType,
	OnKeyCode: ((KeyCode: Enum.KeyCode | Enum.UserInputType) -> any)?,
}

-- dropdown
export type OptionType = string | { Title: TitleProp, Icon: IconProp?, Content: ContentProp?, OnClick: () -> any }

export type DropdownComponentPropertiesType = {
	Options: { OptionType },
	Selected: string? | { string },

	Advanced: boolean?,

	IsSearchBar: boolean?,

	IsMulti: boolean?,
	AllowNone: boolean?,

	Width: number?,

	HoldFrame: Frame,
	Library: LibraryType,

	MenuColor: string?,
	IsTween: string?,

	OnChange: (Value: OptionType) -> any,
}

export type DropdownComponentType = {
	Index: string,

	Options: { OptionType },
	Selected: string? | { [string]: string },

	Advanced: boolean,

	IsSearchBar: boolean,

	IsMulti: boolean,
	AllowNone: boolean,

	Width: number,
	Padding: number,

	Radius: number,

	Open: (self: DropdownComponentType) -> DropdownComponentType,
	Close: (self: DropdownComponentType) -> DropdownComponentType,

	MenuColor: string,
	IsTween: string,

	Set: (
		self: DropdownComponentType,
		Option: string | { [string]: string },
		IgnoreCallback: boolean?
	) -> DropdownComponentType,
	SetOptions: (self: DropdownComponentType, Options: { OptionType }) -> DropdownComponentType,
	Select: (
		self: DropdownComponentType,
		Option: string | { [string]: string },
		IgnoreCallback: boolean?
	) -> DropdownComponentType, -- same
	Refresh: (self: DropdownComponentType, Options: { OptionType }) -> DropdownComponentType, -- same
}

export type DropdownPropertiesType = ElementDefaultPropertiesType & {
	Options: { OptionType },
	Selected: string? | { string },

	Advanced: boolean?,
	IsSearchBar: boolean?,

	IsMulti: boolean?,
	AllowNone: boolean?,

	MaxButtonWidth: number?,
	ButtonTitle: string?,

	MenuColor: string?,
	IsTween: string?,

	Width: number?,

	OnChange: (Value: OptionType) -> any,
}

export type DropdownType = ElementDefaultType & {
	Index: string,

	Options: { OptionType },
	Selected: string? | { string },

	Advanced: boolean,

	IsSearchBar: boolean,

	IsMulti: boolean,
	AllowNone: boolean,

	MaxButtonWidth: number,
	ButtonTitle: string?,

	MenuColor: string,
	IsTween: string,

	Width: number,
	Padding: number,

	Open: (self: DropdownComponentType) -> DropdownComponentType,
	Close: (self: DropdownComponentType) -> DropdownComponentType,

	--Set: (self: DropdownComponentType, Option: string | { string }) -> DropdownComponentType,
	--SetOptions: (self: DropdownComponentType, Options: { OptionType }) -> DropdownComponentType,
	Select: (self: DropdownComponentType, Option: string | { string }) -> DropdownComponentType, -- same
	Refresh: (self: DropdownComponentType, Options: { OptionType }) -> DropdownComponentType, -- same
}

-- accordion

export type AccordionPropertiesType = ElementDefaultPropertiesType & {
	Opened: boolean?,

	IsPadding: boolean?,
}

export type AccordionType = ElementDefaultType & AllElementsTypes<AccordionType> & {
	Index: string,
	Opened: boolean,

	IsPadding: boolean,

	Elements: { any },

	Open: (self: AccordionType) -> AccordionType,
	Close: (self: AccordionType) -> AccordionType,
}

-- viewport
export type ViewportPropertiesType = {
	Object: Instance,
	Camera: Camera?,

	Interactive: boolean?,
	Height: number?,
	Focused: boolean?,
}

export type ViewportType = {
	Object: Instance,
	Camera: Camera,

	Interactive: boolean,
	Height: number,
	Focused: boolean,

	ViewportFrame: ViewportFrame,

	Focus: (self: ViewportType, Force: boolean?) -> ViewportType,
	Destroy: (self: ViewportType, IsForce: boolean?) -> ViewportType,
}

-- label
export type LabelPropertiesType = {
	Text: string,
	TextSize: number?,
	TextColor: string?,
	TextXAlignment: "Left" | "Center" | "Right"?,
	Weight: FontWeight?,
	IsPadding: boolean?,
}
export type LabelType = {
	Text: string,
	TextSize: number?,
	TextColor: string?,
	TextXAlignment: "Left" | "Center" | "Right"?,
	Weight: FontWeight?,
	IsPadding: boolean,

	LabelFrame: TextLabel?,

	Set: (self: LabelType, Text: string) -> LabelType,
	Destroy: (self: LabelType, IsForce: boolean?) -> LabelType,
}

--

export type TooltipPropertiesType = {
	Title: string,
	Height: number?,
	Radius: number?,

	IsCartouche: boolean?,

	Scale: number?,

	MinWidth: number?,

	AccentColor: string?,
	TitleColor: string?,
}

export type TooltipType = {
	Title: string,
	Height: number,
	Radius: number,

	IsCartouche: boolean,
	Scale: number,
	MinWidth: number,

	AccentColor: string,
	TitleColor: string,

	Padding: number,

	TooltipFrame: ImageLabel,
	HolderFrame: Frame,

	Show: (self: TooltipType) -> TooltipType,
	Hide: (self: TooltipType) -> TooltipType,
}

--[[
-- radial
export type RadialComponentPropertiesType = {
	Min: number,
	Max: number,
	Value: number,
}

]]

---

---

--notification

export type NotificationComponentPropertiesType = {
	Icon: IconProp?,
	Title: TitleProp,
	Content: ContentProp,

	Actions: { ActionPropertiesType }?,
	Duration: number?,

	Radius: number?,
	IsFlat: boolean?,

	CanClose: boolean?,

	BackgroundColor: string?,
	DurationColor: string?,
	IconColor: string?,
	TitleColor: string?,
	ContentColor: string?,
}

export type NotificationComponentType = {
	ID: number,
	Icon: IconProp?,
	Title: TitleProp,
	Content: ContentProp,

	Actions: { ActionPropertiesType },
	Duration: number?,

	Radius: number,
	IsFlat: boolean,

	CanClose: boolean,

	BackgroundColor: string,
	DurationColor: string,
	IconColor: string,
	TitleColor: string,
	ContentColor: string,

	Show: (self: NotificationComponentType) -> NotificationComponentType,
	Hide: (self: NotificationComponentType) -> NotificationComponentType,
}

-- filesystem
export type FileSystemType = {
	Path: string?,
	CurrentFilename: string?,

	Init: (
		self: FileSystemType,
		Library: LibraryType,
		Creator: CreatorType,
		SelectedFilename: string?
	) -> FileSystemType,
	--SetConfig: (self: FileSystemType, UserId: number) -> (),
	--SetAlways: (self: FileSystemType, UserId: number) -> (),
	--ReadConfig: (self: FileSystemType) -> CurrentFileSystemType,
	--MergeConfig: (self: FileSystemType, Target: { [string]: any }, Source: { [string]: any }) -> (),
	--Write: (self: FileSystemType, Values: { [string]: any }) -> (),
	--GetAllConfigs: (self: FileSystemType) -> { string },
	--GetAlwaysConfig: (self: FileSystemType) -> number?,
	--RefreshUsers: (self: FileSystemType) -> (),

	IsFolder: (self: FileSystemType, Path: string) -> boolean,
	MakeFolder: (self: FileSystemType, Path: string) -> nil,
	IsFile: (self: FileSystemType, Path: string) -> boolean,
	ReadFile: (self: FileSystemType, Path: string) -> string?,
	WriteFile: (self: FileSystemType, Path: string, Data: string) -> StringValue?,
	DeleteFile: (self: FileSystemType, Path: string) -> boolean?,
	DeleteFolder: (self: FileSystemType, Path: string) -> boolean?,
	ListFiles: (self: FileSystemType, Path: string) -> { string }?,

	FixFilename: (self: FileSystemType, Text: string, Separator: string?) -> string,

	MaxLength: number,
	ReservedNames: { [string]: boolean },
}

----- #island

-- templates
export type IslandTemplateTitleFunc<Self> = (
	self: Self,
	Properties: {
		Title: TitleProp?,
		Content: ContentProp?,
		Icon: IconProp?,
		SubIcon: IconProp?,

		TitleColor: string?,
		ContentColor: string?,
		IconColor: string?,
		SubIconColor: string?,

		TitleSize: number?,
		ContentSize: number?,
		IconSize: number?,
		SubIconSize: number?,

		TitleWeight: string?,
		ContentWeight: string?,

		TitleDirection: "Horizontal" | "Vertical"?,

		VerticalAlignment: "Top" | "Center" | "Bottom"?,
		HorizontalAlignment: "Left" | "Center" | "Right"?,

		TextAlign: ("Left" | "Right")?,
		IconAlign: ("Left" | "Right")?,

		TitlePaddingX: number?,
		--PaddingX: number?,

		OnFrame: ((Frame: Frame) -> any)?,
	}
) -> Instance

export type IslandTemplateButtonsFunc<Self> = (
	self: Self,
	Properties: {
		Actions: { ActionPropertiesType },
		Filled: boolean?,
		Alignment: "Left" | "Center" | "Right"?,

		OnFrame: ((Frame: Frame) -> any)?,
	}
) -> Instance

-- ↓
export type IslandTemplates = {
	Title: IslandTemplateTitleFunc<IslandTemplates>,
	Buttons: IslandTemplateButtonsFunc<IslandTemplates>,
}

-- main island module

export type IslandModuleType = {
	New: (self: IslandModuleType, Properties: IslandPropertiesType) -> IslandType,
}

export type IslandPropertiesType = {
	Position: UDim2?,
	SafeSize: Vector2?,
	Draggable: boolean?,

	Parent: Instance,
}

export type IslandType = {
	Position: UDim2,
	SafeSize: Vector2,
	Draggable: boolean,

	Activity: (self: IslandType, Activity: ActivityPropertiesType) -> ActivityType,
	RefreshActivities: (self: IslandType) -> IslandType,

	OpenHoldDuration: number,

	Opened: string?,
	Closed: string?,
	Refreshing: string?,

	BigOpened: boolean,

	Padding: number,

	Activities: { [string]: ActivityType },
	CurrentActivity: ActivityType?,
	BigCurrentActivity: ActivityType?,

	Templates: IslandTemplates,
}

export type ActivityPropertiesType = {
	ID: string?,

	SmallIcon: string?,
	SmallTitle: string?,
	SmallIconSize: number?,
	SmallLeftTitle: string?,
	SmallLeftIcon: string?,
	SmallLeftIconSize: number?,
	SmallRightTitle: string?,
	SmallRightIcon: string?,
	SmallRightIconSize: number?,

	SmallIconColor: string?,
	SmallTitleColor: string?,
	SmallLeftTitleColor: string?,
	SmallLeftIconColor: string?,
	SmallRightTitleColor: string?,
	SmallRightIconColor: string?,

	BigLeft: { ChildrenType }?,
	BigRight: { ChildrenType }?,
	BigFooter: { ChildrenType }?,
	BigSize: Vector2?,

	StrokeColor: string?,

	Hidden: boolean?,

	OpenBigOnHold: boolean?,

	OnClick: ((Activity: ActivityType) -> any)?,
}

export type ActivityType = {
	ID: string,
	TimeStamp: number,

	SmallIcon: string?,
	SmallTitle: string?,
	SmallIconSize: number?,
	SmallLeftTitle: string?,
	SmallLeftIcon: string?,
	SmallLeftIconSize: number?,
	SmallRightTitle: string?,
	SmallRightIcon: string?,
	SmallRightIconSize: number?,

	SmallTitleObject: Frame?,
	SmallIconObject: Frame?,
	SmallLeftIconObject: Frame?,
	SmallLeftTitleObject: TextLabel?,
	SmallRightIconObject: Frame?,
	SmallRightTitleObject: TextLabel?,

	SmallIconColor: string,
	SmallTitleColor: string,
	SmallLeftTitleColor: string,
	SmallLeftIconColor: string,
	SmallRightTitleColor: string,
	SmallRightIconColor: string,

	BigLeft: { ChildrenType }?,
	BigRight: { ChildrenType }?,
	BigFooter: { ChildrenType }?,
	BigSize: Vector2?,

	OpenBigOnHold: boolean,

	StrokeColor: string,

	OnClick: ((Activity: ActivityType) -> any)?,

	Hidden: boolean,

	Show: (self: ActivityType) -> ActivityType,
	ShowAsBig: (self: ActivityType) -> ActivityType,
	HideBig: (self: ActivityType) -> ActivityType,
	Hide: (self: ActivityType, IsDestroy: boolean?) -> ActivityType,
}

-- searchbar

export type SearchBarPropertiesType = {
	Width: number?,
	MaxHeight: number?,

	OnClose: () -> any,
}
export type SearchBarType = {
	Width: number,
	Height: number,

	Padding: number,
	MaxHeight: number,

	Refresh: (self: SearchBarType, Query: string) -> SearchBarType,
	Close: (self: SearchBarType) -> SearchBarType,
}

---

-- bottom button
export type BottomButtonPropertiesType = {
	Title: string,
	Icon: string,
	IconSize: number?,

	OnClick: (() -> any)?,
}

export type BottomButtonType = {
	Index: string,

	Title: string,
	Icon: string,
	IconSize: number?,

	Frame: Frame,
	IconFrame: ImageLabel,
	TitleFrame: TextLabel,

	OnClick: (() -> any)?,
}

-- ~fallback  darklua~
return {}
