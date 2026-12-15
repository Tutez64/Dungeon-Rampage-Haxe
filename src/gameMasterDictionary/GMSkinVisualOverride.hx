package gameMasterDictionary;

class GMSkinVisualOverride {
	public static var CHANNEL_EFFECT:String = "EFFECT";

	public static var CHANNEL_BUFF_VFX:String = "BUFF_VFX";

	public static var CHANNEL_PROJECTILE:String = "PROJECTILE";

	public static var CHANNEL_SUMMON:String = "SUMMON";

	public var ToAtlasPath:String;

	public var To:String;

	public var Skin:String;

	public var Id:UInt = 0;

	public var From:String;

	public var Channel:String;

	public function new(jsonAsset:ASObject = /*undefined*/ null) {
		Id = (ASCompat.toInt(jsonAsset.Id) : UInt);
		Skin = jsonAsset.Skin;
		Channel = jsonAsset.Channel;
		From = jsonAsset.From;
		To = jsonAsset.To;
		ToAtlasPath = jsonAsset.ToAtlasPath;
	}

	public static function isChannel(channel:String):Bool {
		if (!(channel == GMSkinVisualOverride.CHANNEL_EFFECT
			|| channel == GMSkinVisualOverride.CHANNEL_BUFF_VFX
			|| channel == GMSkinVisualOverride.CHANNEL_PROJECTILE)) {
			return channel == GMSkinVisualOverride.CHANNEL_SUMMON;
		}
		return true;
	}

	public function hasAtlasPath():Bool {
		if (ToAtlasPath != null) {
			return ToAtlasPath != "";
		}
		return false;
	}
}
