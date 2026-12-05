package gameMasterDictionary;

class GMProp extends GMItem {
	public var TileTheme:String;

	public var PropType:String;

	public var DefaultLayer:String;

	public var AtlasPath:String;

	public var AssetClassName:String;

	public var ArchwayAlpha:Bool = false;

	public function new(jsonAsset:ASObject = /*undefined*/ null) {
		super(jsonAsset);
		PropType = jsonAsset.PropType;
		AssetClassName = jsonAsset.AssetClassName;
		AtlasPath = jsonAsset.AtlasPath;
		DefaultLayer = jsonAsset.DefaultLayer;
		ArchwayAlpha = ASCompat.toBool(jsonAsset.ArchwayAlpha) == true;
		TileTheme = jsonAsset.TileTheme;
	}
}
